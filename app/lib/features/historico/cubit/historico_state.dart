import '../../jornada/data/jornada_resumo.dart';

sealed class HistoricoState {
  const HistoricoState();
}

final class HistoricoCarregando extends HistoricoState {
  const HistoricoCarregando();
}

final class HistoricoErro extends HistoricoState {
  const HistoricoErro(this.mensagem);

  final String mensagem;
}

final class HistoricoCarregado extends HistoricoState {
  const HistoricoCarregado({
    required this.jornadas,
    required this.paginaAtual,
    required this.temProxima,
    this.carregandoMais = false,
    this.mensagemDeErro,
  });

  final List<JornadaResumo> jornadas;
  final int paginaAtual;
  final bool temProxima;
  final bool carregandoMais;
  final String? mensagemDeErro;
}
