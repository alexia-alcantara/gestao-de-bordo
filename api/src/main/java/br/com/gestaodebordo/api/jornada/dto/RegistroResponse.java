package br.com.gestaodebordo.api.jornada.dto;

import br.com.gestaodebordo.api.jornada.Registro;
import br.com.gestaodebordo.api.jornada.TipoRegistro;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

public record RegistroResponse(
        TipoRegistro tipo,
        Integer km,
        BigDecimal latitude,
        BigDecimal longitude,
        OffsetDateTime registradoEm
) {

    public static RegistroResponse de(Registro registro) {
        return new RegistroResponse(
                registro.getTipo(),
                registro.getKm(),
                registro.getLatitude(),
                registro.getLongitude(),
                registro.getRegistradoEm()
        );
    }
}
