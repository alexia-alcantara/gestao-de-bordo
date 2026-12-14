package br.com.gestaodebordo.api.jornada.dto;

import br.com.gestaodebordo.api.jornada.Jornada;
import br.com.gestaodebordo.api.jornada.StatusJornada;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.function.Function;

public record JornadaResponse(
        Long id,
        String motorista,
        String placa,
        String modelo,
        String objetivo,
        StatusJornada status,
        OffsetDateTime termoAceitoEm,
        OffsetDateTime iniciadaEm,
        OffsetDateTime encerradaEm,
        String ocorrencia,
        List<RegistroResponse> registros
) {

    public static JornadaResponse de(Jornada jornada, Function<String, String> linkDaFoto) {
        return new JornadaResponse(
                jornada.getId(),
                jornada.getUsuario().getNome(),
                jornada.getVeiculo().getPlaca(),
                jornada.getVeiculo().getModelo(),
                jornada.getObjetivo(),
                jornada.getStatus(),
                jornada.getTermoAceitoEm(),
                jornada.getIniciadaEm(),
                jornada.getEncerradaEm(),
                jornada.getOcorrencia(),
                jornada.getRegistros().stream()
                        .map(registro -> RegistroResponse.de(registro, linkDaFoto))
                        .toList()
        );
    }
}
