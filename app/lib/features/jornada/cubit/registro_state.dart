import '../data/jornada.dart';

sealed class RegistroState {
  const RegistroState();
}

final class RegistroPreenchendo extends RegistroState {
  const RegistroPreenchendo({this.enviando = false, this.mensagemDeErro});

  final bool enviando;
  final String? mensagemDeErro;
}

final class RegistroConcluido extends RegistroState {
  const RegistroConcluido(this.jornada);

  final Jornada jornada;
}
