package br.com.gestaodebordo.api.compartilhado.erro;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.util.List;

@RestControllerAdvice
public class TratadorDeErros {

    @ExceptionHandler(RecursoNaoEncontradoException.class)
    public ResponseEntity<ErroResponse> tratarNaoEncontrado(RecursoNaoEncontradoException erro) {
        return responder(HttpStatus.NOT_FOUND, erro.getMessage());
    }

    @ExceptionHandler(RegraDeNegocioException.class)
    public ResponseEntity<ErroResponse> tratarRegraDeNegocio(RegraDeNegocioException erro) {
        return responder(HttpStatus.CONFLICT, erro.getMessage());
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErroResponse> tratarCamposInvalidos(MethodArgumentNotValidException erro) {
        List<ErroResponse.CampoInvalido> campos = erro.getBindingResult().getFieldErrors().stream()
                .map(campo -> new ErroResponse.CampoInvalido(campo.getField(), campo.getDefaultMessage()))
                .toList();

        ErroResponse resposta = new ErroResponse(HttpStatus.BAD_REQUEST.value(), "Dados inválidos", campos);
        return ResponseEntity.badRequest().body(resposta);
    }

    @ExceptionHandler(CredenciaisInvalidasException.class)
    public ResponseEntity<ErroResponse> tratarCredenciaisInvalidas(CredenciaisInvalidasException erro) {
        return responder(HttpStatus.UNAUTHORIZED, erro.getMessage());
    }

    @ExceptionHandler(AcessoNegadoException.class)
    public ResponseEntity<ErroResponse> tratarAcessoNegado(AcessoNegadoException erro) {
        return responder(HttpStatus.FORBIDDEN, erro.getMessage());
    }

    private ResponseEntity<ErroResponse> responder(HttpStatus status, String mensagem) {
        return ResponseEntity.status(status).body(ErroResponse.de(status.value(), mensagem));
    }
}
