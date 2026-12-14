package br.com.gestaodebordo.api.jornada;

import java.util.Set;

public enum TipoRegistro {
    RETIRADA,
    CHEGADA_CASA,
    SAIDA_CASA,
    CHEGADA_EMPRESA,
    DEVOLUCAO;

    public boolean permiteEmSeguida(TipoRegistro proximo) {
        return proximosPermitidos().contains(proximo);
    }

    public boolean exigeLocalizacao() {
        return this == CHEGADA_CASA || this == SAIDA_CASA;
    }

    public boolean exigeFoto() {
        return this == CHEGADA_CASA || this == SAIDA_CASA;
    }

    private Set<TipoRegistro> proximosPermitidos() {
        return switch (this) {
            case RETIRADA -> Set.of(CHEGADA_CASA, CHEGADA_EMPRESA, DEVOLUCAO);
            case CHEGADA_CASA -> Set.of(SAIDA_CASA);
            case SAIDA_CASA -> Set.of(CHEGADA_CASA, CHEGADA_EMPRESA);
            case CHEGADA_EMPRESA -> Set.of(DEVOLUCAO);
            case DEVOLUCAO -> Set.of();
        };
    }
}
