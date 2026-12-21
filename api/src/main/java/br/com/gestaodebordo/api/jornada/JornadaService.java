package br.com.gestaodebordo.api.jornada;

import br.com.gestaodebordo.api.compartilhado.armazenamento.ArmazenamentoDeFotos;
import br.com.gestaodebordo.api.compartilhado.erro.RecursoNaoEncontradoException;
import br.com.gestaodebordo.api.compartilhado.erro.RegraDeNegocioException;
import br.com.gestaodebordo.api.jornada.dto.DevolucaoRequest;
import br.com.gestaodebordo.api.jornada.dto.JornadaResponse;
import br.com.gestaodebordo.api.jornada.dto.RegistroRequest;
import br.com.gestaodebordo.api.jornada.dto.RetiradaRequest;
import br.com.gestaodebordo.api.usuario.Usuario;
import br.com.gestaodebordo.api.usuario.UsuarioRepository;
import br.com.gestaodebordo.api.veiculo.Veiculo;
import br.com.gestaodebordo.api.veiculo.VeiculoRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import br.com.gestaodebordo.api.compartilhado.erro.AcessoNegadoException;
import br.com.gestaodebordo.api.jornada.dto.JornadaResumoResponse;
import br.com.gestaodebordo.api.usuario.PerfilUsuario;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

@Service
public class JornadaService {

    private final JornadaRepository jornadaRepository;
    private final UsuarioRepository usuarioRepository;
    private final VeiculoRepository veiculoRepository;
    private final ArmazenamentoDeFotos armazenamentoDeFotos;

    public JornadaService(JornadaRepository jornadaRepository,
                          UsuarioRepository usuarioRepository,
                          VeiculoRepository veiculoRepository,
                          ArmazenamentoDeFotos armazenamentoDeFotos) {
        this.jornadaRepository = jornadaRepository;
        this.usuarioRepository = usuarioRepository;
        this.veiculoRepository = veiculoRepository;
        this.armazenamentoDeFotos = armazenamentoDeFotos;
    }

    @Transactional
    public JornadaResponse retirar(Long usuarioId, RetiradaRequest request) {
        Usuario usuario = buscarUsuario(usuarioId);
        Veiculo veiculo = buscarVeiculo(request.veiculoId());

        if (jornadaRepository.existsByUsuarioIdAndStatus(usuarioId, StatusJornada.ABERTA)) {
            throw new RegraDeNegocioException("Você já tem uma jornada aberta");
        }

        if (!veiculo.estaDisponivel()) {
            throw new RegraDeNegocioException("O veículo " + veiculo.getPlaca() + " não está disponível");
        }

        validarKm(veiculo, request.km());

        Jornada jornada = new Jornada(usuario, veiculo, request.objetivo());
        jornada.registrar(TipoRegistro.RETIRADA, request.km(), null, null, null);
        veiculo.iniciarUso(request.km());

        return responder(jornadaRepository.save(jornada));
    }

    @Transactional
    public JornadaResponse registrar(Long usuarioId, RegistroRequest request) {
        Jornada jornada = buscarJornadaAberta(usuarioId);
        TipoRegistro tipo = request.tipo();

        if (tipo == TipoRegistro.DEVOLUCAO) {
            throw new RegraDeNegocioException("A devolução tem um endpoint próprio: POST /jornadas/atual/devolucao");
        }

        validarSequencia(jornada, tipo);
        validarKm(jornada.getVeiculo(), request.km());

        if (tipo.exigeLocalizacao() && !request.temLocalizacao()) {
            throw new RegraDeNegocioException("A localização é obrigatória no registro " + tipo);
        }

        if (tipo.exigeFoto() && !request.temFoto()) {
            throw new RegraDeNegocioException("A foto do hodômetro é obrigatória no registro " + tipo);
        }

        String fotoChave = request.temFoto()
                ? armazenamentoDeFotos.enviar("jornada-" + jornada.getId(), request.foto())
                : null;

        jornada.registrar(tipo, request.km(), request.latitude(), request.longitude(), fotoChave);
        jornada.getVeiculo().registrarKm(request.km());

        return responder(jornada);
    }

    @Transactional
    public JornadaResponse devolver(Long usuarioId, DevolucaoRequest request) {
        Jornada jornada = buscarJornadaAberta(usuarioId);

        validarSequencia(jornada, TipoRegistro.DEVOLUCAO);
        validarKm(jornada.getVeiculo(), request.km());

        jornada.registrar(TipoRegistro.DEVOLUCAO, request.km(), null, null, null);
        jornada.encerrar(request.ocorrencia());
        jornada.getVeiculo().liberar(request.km());

        return responder(jornada);
    }

    @Transactional(readOnly = true)
    public JornadaResponse buscarAtual(Long usuarioId) {
        return responder(buscarJornadaAberta(usuarioId));
    }

    @Transactional(readOnly = true)
    public Page<JornadaResumoResponse> listar(Long usuarioId, PerfilUsuario perfil, boolean todas, Pageable pagina) {
        if (todas && perfil != PerfilUsuario.GESTOR) {
            throw new AcessoNegadoException("Apenas gestores podem ver as jornadas de todos");
        }

        Page<Jornada> jornadas = todas
                ? jornadaRepository.findAll(pagina)
                : jornadaRepository.findByUsuarioId(usuarioId, pagina);

        return jornadas.map(JornadaResumoResponse::de);
    }

    private JornadaResponse responder(Jornada jornada) {
        return JornadaResponse.de(jornada, armazenamentoDeFotos::gerarLinkTemporario);
    }

    private void validarSequencia(Jornada jornada, TipoRegistro proximo) {
        TipoRegistro ultimo = jornada.ultimoRegistro().getTipo();

        if (!ultimo.permiteEmSeguida(proximo)) {
            throw new RegraDeNegocioException("Não é possível registrar " + proximo + " depois de " + ultimo);
        }
    }

    private void validarKm(Veiculo veiculo, Integer km) {
        if (km < veiculo.getKmAtual()) {
            throw new RegraDeNegocioException(
                    "O km informado (" + km + ") é menor que o km atual do veículo (" + veiculo.getKmAtual() + ")");
        }
    }

    private Jornada buscarJornadaAberta(Long usuarioId) {
        return jornadaRepository.findByUsuarioIdAndStatus(usuarioId, StatusJornada.ABERTA)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Nenhuma jornada aberta"));
    }

    private Usuario buscarUsuario(Long id) {
        return usuarioRepository.findById(id)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Usuário " + id + " não encontrado"));
    }

    private Veiculo buscarVeiculo(Long id) {
        return veiculoRepository.findById(id)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Veículo " + id + " não encontrado"));
    }
}
