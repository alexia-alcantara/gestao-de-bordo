package br.com.gestaodebordo.api.jornada.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;

public record DevolucaoRequest(

        @NotNull
        @PositiveOrZero
        Integer km,

        String ocorrencia
) {
}
