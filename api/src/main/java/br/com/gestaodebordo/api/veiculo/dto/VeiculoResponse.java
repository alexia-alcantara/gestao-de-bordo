package br.com.gestaodebordo.api.veiculo.dto;

import br.com.gestaodebordo.api.veiculo.StatusVeiculo;
import br.com.gestaodebordo.api.veiculo.Veiculo;

import java.time.OffsetDateTime;

public record VeiculoResponse(
        Long id,
        String placa,
        String modelo,
        Integer kmAtual,
        StatusVeiculo status,
        OffsetDateTime criadoEm
) {

    public static VeiculoResponse de(Veiculo veiculo) {
        return new VeiculoResponse(
                veiculo.getId(),
                veiculo.getPlaca(),
                veiculo.getModelo(),
                veiculo.getKmAtual(),
                veiculo.getStatus(),
                veiculo.getCriadoEm()
        );
    }
}
