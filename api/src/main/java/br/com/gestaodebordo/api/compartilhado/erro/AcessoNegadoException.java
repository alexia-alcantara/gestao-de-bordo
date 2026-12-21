package br.com.gestaodebordo.api.compartilhado.erro;

public class AcessoNegadoException extends RuntimeException {

    public AcessoNegadoException(String mensagem) {
        super(mensagem);
    }
}