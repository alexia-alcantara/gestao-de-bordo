import '../../jornada/data/jornada.dart';

sealed class InicioState {
  const InicioState();
}

final class InicioCarregando extends InicioState {
  const InicioCarregando();
}

final class InicioCarregado extends InicioState {
  const InicioCarregado({required this.nomeDoUsuario, this.jornada});

  final String nomeDoUsuario;
  final Jornada? jornada;
}

final class InicioErro extends InicioState {
  const InicioErro(this.mensagem);

  final String mensagem;
}
