package br.com.gestaodebordo.api.veiculo.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

public record VeiculoRequest(

        @NotBlank
        @Pattern(regexp = "(?i)^[A-Z]{3}-?\\d[A-Z0-9]\\d{2}$", message = "deve seguir o formato ABC1D23 ou ABC-1234")
        String placa,

        @NotBlank
        @Size(max = 80)
        String modelo,

        @NotNull
        @PositiveOrZero
        Integer kmAtual
) {

    public String placaNormalizada() {
        return placa.replace("-", "").toUpperCase();
    }
}
