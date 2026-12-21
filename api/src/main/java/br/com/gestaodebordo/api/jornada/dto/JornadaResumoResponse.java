package br.com.gestaodebordo.api.jornada.dto;

import br.com.gestaodebordo.api.jornada.Jornada;
import br.com.gestaodebordo.api.jornada.StatusJornada;

import java.time.OffsetDateTime;

public record JornadaResumoResponse(
        Long id,
        String motorista,
        String placa,
        String modelo,
        String objetivo,
        StatusJornada status,
        OffsetDateTime iniciadaEm,
        OffsetDateTime encerradaEm,
        int kmPercorrido
) {

    public static JornadaResumoResponse de(Jornada jornada) {
        return new JornadaResumoResponse(
                jornada.getId(),
                jornada.getUsuario().getNome(),
                jornada.getVeiculo().getPlaca(),
                jornada.getVeiculo().getModelo(),
                jornada.getObjetivo(),
                jornada.getStatus(),
                jornada.getIniciadaEm(),
                jornada.getEncerradaEm(),
                jornada.kmPercorrido()
        );
    }
}