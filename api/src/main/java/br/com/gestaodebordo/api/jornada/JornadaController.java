package br.com.gestaodebordo.api.jornada;

import br.com.gestaodebordo.api.jornada.dto.DevolucaoRequest;
import br.com.gestaodebordo.api.jornada.dto.JornadaResponse;
import br.com.gestaodebordo.api.jornada.dto.RegistroRequest;
import br.com.gestaodebordo.api.jornada.dto.RetiradaRequest;
import jakarta.validation.Valid;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import br.com.gestaodebordo.api.jornada.dto.JornadaResumoResponse;
import br.com.gestaodebordo.api.usuario.PerfilUsuario;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.data.web.PagedModel;
import org.springframework.web.bind.annotation.RequestParam;

import java.net.URI;

@RestController
@RequestMapping("/jornadas")
public class JornadaController {

    private final JornadaService jornadaService;

    public JornadaController(JornadaService jornadaService) {
        this.jornadaService = jornadaService;
    }

    @PostMapping("/retirada")
    public ResponseEntity<JornadaResponse> retirar(@AuthenticationPrincipal Jwt token,
                                                   @RequestBody @Valid RetiradaRequest request) {
        JornadaResponse jornada = jornadaService.retirar(usuarioLogado(token), request);
        return ResponseEntity.created(URI.create("/jornadas/" + jornada.id())).body(jornada);
    }

    @GetMapping
    public PagedModel<JornadaResumoResponse> listar(
            @AuthenticationPrincipal Jwt token,
            @RequestParam(defaultValue = "false") boolean todas,
            @PageableDefault(size = 10, sort = "iniciadaEm", direction = Sort.Direction.DESC) Pageable pagina) {
        return new PagedModel<>(jornadaService.listar(usuarioLogado(token), perfilLogado(token), todas, pagina));
    }

    @GetMapping("/atual")
    public JornadaResponse buscarAtual(@AuthenticationPrincipal Jwt token) {
        return jornadaService.buscarAtual(usuarioLogado(token));
    }

    @PostMapping(value = "/atual/registros", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public JornadaResponse registrar(@AuthenticationPrincipal Jwt token,
                                     @Valid @ModelAttribute RegistroRequest request) {
        return jornadaService.registrar(usuarioLogado(token), request);
    }

    @PostMapping("/atual/devolucao")
    public JornadaResponse devolver(@AuthenticationPrincipal Jwt token,
                                    @RequestBody @Valid DevolucaoRequest request) {
        return jornadaService.devolver(usuarioLogado(token), request);
    }

    private Long usuarioLogado(Jwt token) {
        return Long.valueOf(token.getSubject());
    }

    private PerfilUsuario perfilLogado(Jwt token) {
        return PerfilUsuario.valueOf(token.getClaimAsString("perfil"));
    }
}
