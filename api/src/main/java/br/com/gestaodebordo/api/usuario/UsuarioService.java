package br.com.gestaodebordo.api.usuario;

import br.com.gestaodebordo.api.compartilhado.erro.RecursoNaoEncontradoException;
import br.com.gestaodebordo.api.compartilhado.erro.RegraDeNegocioException;
import br.com.gestaodebordo.api.usuario.dto.UsuarioRequest;
import br.com.gestaodebordo.api.usuario.dto.UsuarioResponse;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class UsuarioService {

    private final UsuarioRepository usuarioRepository;

    public UsuarioService(UsuarioRepository usuarioRepository) {
        this.usuarioRepository = usuarioRepository;
    }

    @Transactional(readOnly = true)
    public List<UsuarioResponse> listar() {
        return usuarioRepository.findAll().stream()
                .map(UsuarioResponse::de)
                .toList();
    }

    @Transactional(readOnly = true)
    public UsuarioResponse buscarPorId(Long id) {
        return UsuarioResponse.de(buscarUsuario(id));
    }

    @Transactional
    public UsuarioResponse cadastrar(UsuarioRequest request) {
        String email = request.emailNormalizado();

        if (usuarioRepository.existsByEmail(email)) {
            throw new RegraDeNegocioException("Já existe um usuário com o e-mail " + email);
        }

        Usuario usuario = new Usuario(request.nome(), email, request.perfil());
        return UsuarioResponse.de(usuarioRepository.save(usuario));
    }

    @Transactional
    public UsuarioResponse atualizar(Long id, UsuarioRequest request) {
        Usuario usuario = buscarUsuario(id);
        String email = request.emailNormalizado();

        if (usuarioRepository.existsByEmailAndIdNot(email, id)) {
            throw new RegraDeNegocioException("Já existe um usuário com o e-mail " + email);
        }

        usuario.atualizar(request.nome(), email, request.perfil());
        return UsuarioResponse.de(usuario);
    }

    @Transactional
    public void desativar(Long id) {
        Usuario usuario = buscarUsuario(id);
        usuario.desativar();
    }

    private Usuario buscarUsuario(Long id) {
        return usuarioRepository.findById(id)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Usuário  " + id + " não encontrado"));
    }
}
