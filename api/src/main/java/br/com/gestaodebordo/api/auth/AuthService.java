package br.com.gestaodebordo.api.auth;

import br.com.gestaodebordo.api.auth.dto.LoginRequest;
import br.com.gestaodebordo.api.auth.dto.LoginResponse;
import br.com.gestaodebordo.api.compartilhado.erro.CredenciaisInvalidasException;
import br.com.gestaodebordo.api.usuario.Usuario;
import br.com.gestaodebordo.api.usuario.UsuarioRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.Instant;

@Service
public class AuthService {

    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtEncoder jwtEncoder;
    private final Duration validadeDoToken;

    public AuthService(UsuarioRepository usuarioRepository,
                       PasswordEncoder passwordEncoder,
                       JwtEncoder jwtEncoder,
                       @Value("${jwt.expiracao-horas}") long horasDeValidade) {
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtEncoder = jwtEncoder;
        this.validadeDoToken = Duration.ofHours(horasDeValidade);
    }

    @Transactional(readOnly = true)
    public LoginResponse login(LoginRequest request) {
        Usuario usuario = usuarioRepository.findByEmail(request.emailNormalizado())
                .filter(Usuario::getAtivo)
                .filter(encontrado -> passwordEncoder.matches(request.senha(), encontrado.getSenhaHash()))
                .orElseThrow(CredenciaisInvalidasException::new);

        return gerarToken(usuario);
    }

    private LoginResponse gerarToken(Usuario usuario) {
        Instant agora = Instant.now();
        Instant expiraEm = agora.plus(validadeDoToken);

        JwtClaimsSet dadosDoToken = JwtClaimsSet.builder()
                .issuer("gestao-de-bordo-api")
                .subject(usuario.getId().toString())
                .issuedAt(agora)
                .expiresAt(expiraEm)
                .claim("nome", usuario.getNome())
                .claim("email", usuario.getEmail())
                .claim("perfil", usuario.getPerfil().name())
                .build();

        JwsHeader cabecalho = JwsHeader.with(MacAlgorithm.HS256).build();
        String token = jwtEncoder.encode(JwtEncoderParameters.from(cabecalho, dadosDoToken)).getTokenValue();

        return LoginResponse.bearer(token, expiraEm);
    }
}