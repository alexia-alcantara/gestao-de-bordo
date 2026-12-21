package br.com.gestaodebordo.api.usuario;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
public class GestorInicial implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(GestorInicial.class);

    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final String email;
    private final String senha;

    public GestorInicial(UsuarioRepository usuarioRepository,
                         PasswordEncoder passwordEncoder,
                         @Value("${gestor-inicial.email}") String email,
                         @Value("${gestor-inicial.senha}") String senha) {
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
        this.email = email;
        this.senha = senha;
    }

    @Override
    public void run(ApplicationArguments argumentos) {
        if (email.isBlank() || senha.isBlank()) return;
        if (usuarioRepository.existsByPerfil(PerfilUsuario.GESTOR)) return;

        String emailNormalizado = email.trim().toLowerCase();
        usuarioRepository.save(new Usuario("Gestor", emailNormalizado, PerfilUsuario.GESTOR, passwordEncoder.encode(senha)));
        log.info("Gestor inicial criado: {}", emailNormalizado);
    }
}