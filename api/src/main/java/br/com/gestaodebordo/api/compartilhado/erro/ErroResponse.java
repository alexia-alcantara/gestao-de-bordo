package br.com.gestaodebordo.api.compartilhado.erro;

import java.util.List;

public record ErroResponse(int status, String mensagem, List<CampoInvalido> campos) {

    public record CampoInvalido(String campo, String mensagem) {
    }

    public static ErroResponse de(int status, String mensagem) {
        return new ErroResponse(status, mensagem, List.of());
    }
}
