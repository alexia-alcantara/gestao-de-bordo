import '../../jornada/data/veiculo.dart';

sealed class VeiculosState {
  const VeiculosState();
}

final class VeiculosCarregando extends VeiculosState {
  const VeiculosCarregando();
}

final class VeiculosErro extends VeiculosState {
  const VeiculosErro(this.mensagem);

  final String mensagem;
}

final class VeiculosCarregados extends VeiculosState {
  const VeiculosCarregados(this.veiculos);

  final List<Veiculo> veiculos;
}
