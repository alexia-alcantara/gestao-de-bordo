import '../../jornada/data/veiculo.dart';

sealed class FormularioDeVeiculoState {
  const FormularioDeVeiculoState();
}

final class FormularioPreenchendo extends FormularioDeVeiculoState {
  const FormularioPreenchendo({this.enviando = false, this.mensagemDeErro});

  final bool enviando;
  final String? mensagemDeErro;
}

final class FormularioSalvo extends FormularioDeVeiculoState {
  const FormularioSalvo(this.veiculo);

  final Veiculo veiculo;
}
