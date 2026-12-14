package br.com.gestaodebordo.api.jornada.dto;

import br.com.gestaodebordo.api.jornada.Registro;
import br.com.gestaodebordo.api.jornada.TipoRegistro;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.function.Function;

public record RegistroResponse(
        TipoRegistro tipo,
        Integer km,
        BigDecimal latitude,
        BigDecimal longitude,
        String fotoUrl,
        OffsetDateTime registradoEm
) {

    public static RegistroResponse de(Registro registro, Function<String, String> linkDaFoto) {
        String fotoUrl = registro.getFotoChave() == null ? null : linkDaFoto.apply(registro.getFotoChave());

        return new RegistroResponse(
                registro.getTipo(),
                registro.getKm(),
                registro.getLatitude(),
                registro.getLongitude(),
                fotoUrl,
                registro.getRegistradoEm()
        );
    }
}
