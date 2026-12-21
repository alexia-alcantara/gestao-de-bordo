package br.com.gestaodebordo.api.jornada;

import br.com.gestaodebordo.api.compartilhado.armazenamento.ArmazenamentoDeFotos;
import br.com.gestaodebordo.api.compartilhado.erro.RegraDeNegocioException;
import br.com.gestaodebordo.api.jornada.dto.DevolucaoRequest;
import br.com.gestaodebordo.api.jornada.dto.JornadaResponse;
import br.com.gestaodebordo.api.jornada.dto.RegistroRequest;
import br.com.gestaodebordo.api.jornada.dto.RetiradaRequest;
import br.com.gestaodebordo.api.usuario.PerfilUsuario;
import br.com.gestaodebordo.api.usuario.Usuario;
import br.com.gestaodebordo.api.usuario.UsuarioRepository;
import br.com.gestaodebordo.api.veiculo.StatusVeiculo;
import br.com.gestaodebordo.api.veiculo.Veiculo;
import br.com.gestaodebordo.api.veiculo.VeiculoRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.mock.web.MockMultipartFile;

import br.com.gestaodebordo.api.compartilhado.erro.AcessoNegadoException;
import br.com.gestaodebordo.api.jornada.dto.JornadaResumoResponse;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.util.List;

import java.math.BigDecimal;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class JornadaServiceTest {

    private static final Long ID_TECNICO = 1L;
    private static final Long ID_COROLLA = 1L;

    private static final Long ID_GESTOR = 2L;
    private static final Pageable PRIMEIRA_PAGINA = PageRequest.of(0, 10);

    @Mock
    private JornadaRepository jornadaRepository;

    @Mock
    private UsuarioRepository usuarioRepository;

    @Mock
    private VeiculoRepository veiculoRepository;

    @Mock
    private ArmazenamentoDeFotos armazenamentoDeFotos;

    @InjectMocks
    private JornadaService jornadaService;

    private final Usuario tecnico = new Usuario("Marcos Lima", "marcos.lima@empresa.com", PerfilUsuario.TECNICO, "hash");
    private final Veiculo corolla = new Veiculo("SPF7H23", "Corolla Flex", 48820);
    private final BigDecimal latitude = new BigDecimal("-19.916681");
    private final BigDecimal longitude = new BigDecimal("-43.934493");
    private final MockMultipartFile fotoDoPainel =
            new MockMultipartFile("foto", "painel.jpg", "image/jpeg", new byte[]{1, 2, 3});

    @Test
    void deveRetirarVeiculoDisponivel() {
        prepararRetirada();
        when(jornadaRepository.save(any(Jornada.class))).thenAnswer(chamada -> chamada.getArgument(0));

        JornadaResponse jornada = jornadaService.retirar(ID_TECNICO, retiradaComKm(48850));

        assertThat(jornada.status()).isEqualTo(StatusJornada.ABERTA);
        assertThat(jornada.registros()).hasSize(1);
        assertThat(jornada.registros().getFirst().tipo()).isEqualTo(TipoRegistro.RETIRADA);
        assertThat(corolla.getStatus()).isEqualTo(StatusVeiculo.EM_USO);
        assertThat(corolla.getKmAtual()).isEqualTo(48850);
    }

    @Test
    void naoDeveRetirarQuandoTecnicoJaTemJornadaAberta() {
        prepararRetirada();
        when(jornadaRepository.existsByUsuarioIdAndStatus(ID_TECNICO, StatusJornada.ABERTA)).thenReturn(true);

        assertThatThrownBy(() -> jornadaService.retirar(ID_TECNICO, retiradaComKm(48850)))
                .isInstanceOf(RegraDeNegocioException.class)
                .hasMessage("Você já tem uma jornada aberta");

        verify(jornadaRepository, never()).save(any());
    }

    @Test
    void naoDeveRetirarVeiculoQueJaEstaEmUso() {
        prepararRetirada();
        corolla.iniciarUso(48820);

        assertThatThrownBy(() -> jornadaService.retirar(ID_TECNICO, retiradaComKm(48850)))
                .isInstanceOf(RegraDeNegocioException.class)
                .hasMessage("O veículo SPF7H23 não está disponível");
    }

    @Test
    void naoDeveRetirarComKmMenorQueOAtual() {
        prepararRetirada();

        assertThatThrownBy(() -> jornadaService.retirar(ID_TECNICO, retiradaComKm(100)))
                .isInstanceOf(RegraDeNegocioException.class)
                .hasMessageContaining("menor que o km atual");

        assertThat(corolla.getStatus()).isEqualTo(StatusVeiculo.DISPONIVEL);
    }

    @Test
    void deveExigirLocalizacaoNaChegadaEmCasa() {
        prepararJornadaAberta();
        RegistroRequest semLocalizacao = new RegistroRequest(TipoRegistro.CHEGADA_CASA, 48870, null, null, fotoDoPainel);

        assertThatThrownBy(() -> jornadaService.registrar(ID_TECNICO, semLocalizacao))
                .isInstanceOf(RegraDeNegocioException.class)
                .hasMessage("A localização é obrigatória no registro CHEGADA_CASA");
    }

    @Test
    void deveExigirFotoNaChegadaEmCasa() {
        prepararJornadaAberta();
        RegistroRequest chegadaEmCasa = new RegistroRequest(TipoRegistro.CHEGADA_CASA, 48870, latitude, longitude, null);

        assertThatThrownBy(() -> jornadaService.registrar(ID_TECNICO, chegadaEmCasa))
                .isInstanceOf(RegraDeNegocioException.class)
                .hasMessage("A foto do hodômetro é obrigatória no registro CHEGADA_CASA");

        verify(armazenamentoDeFotos, never()).enviar(any(), any());
    }

    @Test
    void deveEnviarFotoDaChegadaEmCasaEDevolverOLink() {
        prepararJornadaAberta();
        when(armazenamentoDeFotos.enviar(any(), any())).thenReturn("jornada-1/painel.jpg");
        when(armazenamentoDeFotos.gerarLinkTemporario("jornada-1/painel.jpg")).thenReturn("http://localhost:9000/link-temporario");
        RegistroRequest chegadaEmCasa = new RegistroRequest(TipoRegistro.CHEGADA_CASA, 48870, latitude, longitude, fotoDoPainel);

        JornadaResponse jornada = jornadaService.registrar(ID_TECNICO, chegadaEmCasa);

        assertThat(jornada.registros()).hasSize(2);
        assertThat(jornada.registros().getLast().fotoUrl()).isEqualTo("http://localhost:9000/link-temporario");
        assertThat(corolla.getKmAtual()).isEqualTo(48870);
    }

    @Test
    void naoDevePermitirSaidaDeCasaSemChegadaAntes() {
        prepararJornadaAberta();
        RegistroRequest saidaDeCasa = new RegistroRequest(TipoRegistro.SAIDA_CASA, 48870, null, null, null);

        assertThatThrownBy(() -> jornadaService.registrar(ID_TECNICO, saidaDeCasa))
                .isInstanceOf(RegraDeNegocioException.class)
                .hasMessage("Não é possível registrar SAIDA_CASA depois de RETIRADA");
    }

    @Test
    void deveDevolverVeiculoEFecharJornada() {
        prepararJornadaAberta();

        JornadaResponse jornada = jornadaService.devolver(ID_TECNICO, new DevolucaoRequest(48915, "Pneu com pouca calibragem"));

        assertThat(jornada.status()).isEqualTo(StatusJornada.FECHADA);
        assertThat(jornada.ocorrencia()).isEqualTo("Pneu com pouca calibragem");
        assertThat(jornada.encerradaEm()).isNotNull();
        assertThat(corolla.getStatus()).isEqualTo(StatusVeiculo.DISPONIVEL);
        assertThat(corolla.getKmAtual()).isEqualTo(48915);
    }

    @Test
    void tecnicoNaoDeveVerJornadasDeTodos() {
        assertThatThrownBy(() -> jornadaService.listar(ID_TECNICO, PerfilUsuario.TECNICO, true, PRIMEIRA_PAGINA))
                .isInstanceOf(AcessoNegadoException.class);

        verify(jornadaRepository, never()).findAll(any(Pageable.class));
    }

    @Test
    void deveListarSoAsJornadasDoProprioUsuario() {
        when(jornadaRepository.findByUsuarioId(ID_TECNICO, PRIMEIRA_PAGINA)).thenReturn(Page.empty());

        jornadaService.listar(ID_TECNICO, PerfilUsuario.TECNICO, false, PRIMEIRA_PAGINA);

        verify(jornadaRepository).findByUsuarioId(ID_TECNICO, PRIMEIRA_PAGINA);
        verify(jornadaRepository, never()).findAll(any(Pageable.class));
    }

    @Test
    void gestorDeveVerJornadasDeTodosComKmPercorrido() {
        Jornada jornada = new Jornada(tecnico, corolla, "Visita técnica");
        jornada.registrar(TipoRegistro.RETIRADA, 48850, null, null, null);
        jornada.registrar(TipoRegistro.CHEGADA_EMPRESA, 48900, null, null, null);
        when(jornadaRepository.findAll(PRIMEIRA_PAGINA)).thenReturn(new PageImpl<>(List.of(jornada)));

        Page<JornadaResumoResponse> jornadas = jornadaService.listar(ID_GESTOR, PerfilUsuario.GESTOR, true, PRIMEIRA_PAGINA);

        assertThat(jornadas.getContent()).hasSize(1);
        assertThat(jornadas.getContent().getFirst().motorista()).isEqualTo("Marcos Lima");
        assertThat(jornadas.getContent().getFirst().kmPercorrido()).isEqualTo(50);
    }

    private void prepararRetirada() {
        when(usuarioRepository.findById(ID_TECNICO)).thenReturn(Optional.of(tecnico));
        when(veiculoRepository.findById(ID_COROLLA)).thenReturn(Optional.of(corolla));
    }

    private void prepararJornadaAberta() {
        Jornada jornada = new Jornada(tecnico, corolla, "Levar material ao Senai");
        jornada.registrar(TipoRegistro.RETIRADA, 48850, null, null, null);
        corolla.iniciarUso(48850);

        when(jornadaRepository.findByUsuarioIdAndStatus(ID_TECNICO, StatusJornada.ABERTA)).thenReturn(Optional.of(jornada));
    }

    private RetiradaRequest retiradaComKm(int km) {
        return new RetiradaRequest(ID_COROLLA, "Levar material ao Senai", km, true);
    }
}
