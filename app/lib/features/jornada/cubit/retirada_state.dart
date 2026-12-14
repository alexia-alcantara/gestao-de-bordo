import '../data/jornada.dart';
import '../data/veiculo.dart';

sealed class RetiradaState {
  const RetiradaState();
}

final class RetiradaCarregando extends RetiradaState {
  const RetiradaCarregando();
}

final class RetiradaErroAoCarregar extends RetiradaState {
  const RetiradaErroAoCarregar(this.mensagem);

  final String mensagem;
}

final class RetiradaPronta extends RetiradaState {
  const RetiradaPronta({required this.veiculos, this.enviando = false, this.mensagemDeErro});

  final List<Veiculo> veiculos;
  final bool enviando;
  final String? mensagemDeErro;
}

final class RetiradaConcluida extends RetiradaState {
  const RetiradaConcluida(this.jornada);

  final Jornada jornada;
}
