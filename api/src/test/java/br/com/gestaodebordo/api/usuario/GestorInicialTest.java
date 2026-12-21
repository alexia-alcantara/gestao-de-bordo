package br.com.gestaodebordo.api.usuario;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.boot.DefaultApplicationArguments;
import org.springframework.security.crypto.password.PasswordEncoder;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class GestorInicialTest {

    private static final String SENHA = "Senha@Forte1";

    @Mock
    private UsuarioRepository usuarioRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    private final DefaultApplicationArguments semArgumentos = new DefaultApplicationArguments();

    @Test
    void deveCriarGestorQuandoNaoExisteNenhum() {
        when(usuarioRepository.existsByPerfil(PerfilUsuario.GESTOR)).thenReturn(false);
        when(passwordEncoder.encode(SENHA)).thenReturn("senha-criptografada");

        gestorInicial(" Gestor@Empresa.com ", SENHA).run(semArgumentos);

        ArgumentCaptor<Usuario> salvo = ArgumentCaptor.forClass(Usuario.class);
        verify(usuarioRepository).save(salvo.capture());
        assertThat(salvo.getValue().getEmail()).isEqualTo("gestor@empresa.com");
        assertThat(salvo.getValue().getPerfil()).isEqualTo(PerfilUsuario.GESTOR);
        assertThat(salvo.getValue().getSenhaHash()).isEqualTo("senha-criptografada");
    }

    @Test
    void naoDeveCriarQuandoJaExisteGestor() {
        when(usuarioRepository.existsByPerfil(PerfilUsuario.GESTOR)).thenReturn(true);

        gestorInicial("gestor@empresa.com", SENHA).run(semArgumentos);

        verify(usuarioRepository, never()).save(any());
    }

    @Test
    void naoDeveFazerNadaSemConfiguracao() {
        gestorInicial("", "").run(semArgumentos);

        verify(usuarioRepository, never()).existsByPerfil(any());
        verify(usuarioRepository, never()).save(any());
    }

    private GestorInicial gestorInicial(String email, String senha) {
        return new GestorInicial(usuarioRepository, passwordEncoder, email, senha);
    }
}