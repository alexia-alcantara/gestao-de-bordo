package br.com.gestaodebordo.api.veiculo;

import br.com.gestaodebordo.api.compartilhado.erro.RecursoNaoEncontradoException;
import br.com.gestaodebordo.api.compartilhado.erro.RegraDeNegocioException;
import br.com.gestaodebordo.api.veiculo.dto.VeiculoRequest;
import br.com.gestaodebordo.api.veiculo.dto.VeiculoResponse;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class VeiculoService {

    private final VeiculoRepository veiculoRepository;

    public VeiculoService(VeiculoRepository veiculoRepository) {
        this.veiculoRepository = veiculoRepository;
    }

    @Transactional(readOnly = true)
    public List<VeiculoResponse> listar() {
        return veiculoRepository.findAll().stream()
                .map(VeiculoResponse::de)
                .toList();
    }

    @Transactional(readOnly = true)
    public VeiculoResponse buscarPorId(Long id) {
        return VeiculoResponse.de(buscarVeiculo(id));
    }

    @Transactional
    public VeiculoResponse cadastrar(VeiculoRequest request) {
        String placa = request.placaNormalizada();

        if (veiculoRepository.existsByPlaca(placa)) {
            throw new RegraDeNegocioException("Já existe um veículo com a placa " + placa);
        }

        Veiculo veiculo = new Veiculo(placa, request.modelo(), request.kmAtual());
        return VeiculoResponse.de(veiculoRepository.save(veiculo));
    }

    @Transactional
    public VeiculoResponse atualizar(Long id, VeiculoRequest request) {
        Veiculo veiculo = buscarVeiculo(id);
        String placa = request.placaNormalizada();

        if (veiculoRepository.existsByPlacaAndIdNot(placa, id)) {
            throw new RegraDeNegocioException("Já existe um veículo com a placa " + placa);
        }

        if (request.kmAtual() < veiculo.getKmAtual()) {
            throw new RegraDeNegocioException(
                    "O km informado (" + request.kmAtual() + ") é menor que o km atual (" + veiculo.getKmAtual() + ")");
        }

        veiculo.atualizar(placa, request.modelo(), request.kmAtual());
        return VeiculoResponse.de(veiculo);
    }

    @Transactional
    public void excluir(Long id) {
        Veiculo veiculo = buscarVeiculo(id);

        if (veiculo.estaEmUso()) {
            throw new RegraDeNegocioException("Veículo em uso não pode ser excluído");
        }

        veiculoRepository.delete(veiculo);
    }

    private Veiculo buscarVeiculo(Long id) {
        return veiculoRepository.findById(id)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Veículo " + id + " não encontrado"));
    }
}
