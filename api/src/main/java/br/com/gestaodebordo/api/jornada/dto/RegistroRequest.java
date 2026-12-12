package br.com.gestaodebordo.api.jornada.dto;

import br.com.gestaodebordo.api.jornada.TipoRegistro;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;

import java.math.BigDecimal;

public record RegistroRequest(

        @NotNull
        TipoRegistro tipo,

        @NotNull
        @PositiveOrZero
        Integer km,

        @DecimalMin("-90")
        @DecimalMax("90")
        BigDecimal latitude,

        @DecimalMin("-180")
        @DecimalMax("180")
        BigDecimal longitude
) {

    public boolean temLocalizacao() {
        return latitude != null && longitude != null;
    }
}
