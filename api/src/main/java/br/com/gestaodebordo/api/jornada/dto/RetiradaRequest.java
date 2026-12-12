package br.com.gestaodebordo.api.jornada.dto;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

public record RetiradaRequest(

        @NotNull
        Long veiculoId,

        @NotBlank
        @Size(max = 255)
        String objetivo,

        @NotNull
        @PositiveOrZero
        Integer km,

        @AssertTrue(message = "deve ser aceito para retirar o veículo")
        boolean termoAceito
) {
}
