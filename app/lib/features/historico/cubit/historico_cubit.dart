import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/mensagem_da_api.dart';
import '../../jornada/data/jornada_repository.dart';
import 'historico_state.dart';

class HistoricoCubit extends Cubit<HistoricoState> {
  HistoricoCubit(this._jornadaRepository, {required this.todas}) : super(const HistoricoCarregando());

  final JornadaRepository _jornadaRepository;
  final bool todas;

  Future<void> carregar() async {
    if (state is! HistoricoCarregado) emit(const HistoricoCarregando());

    try {
      final pagina = await _jornadaRepository.listar(todas: todas, pagina: 0);

      emit(HistoricoCarregado(jornadas: pagina.jornadas, paginaAtual: pagina.numero, temProxima: pagina.temProxima));
    } on DioException catch (erro) {
      emit(HistoricoErro(erro.mensagemDaApi));
    }
  }

  Future<void> carregarMais() async {
    final estado = state;
    if (estado is! HistoricoCarregado || !estado.temProxima || estado.carregandoMais) return;

    emit(HistoricoCarregado(
      jornadas: estado.jornadas,
      paginaAtual: estado.paginaAtual,
      temProxima: estado.temProxima,
      carregandoMais: true,
    ));

    try {
      final proxima = await _jornadaRepository.listar(todas: todas, pagina: estado.paginaAtual + 1);

      emit(HistoricoCarregado(
        jornadas: [...estado.jornadas, ...proxima.jornadas],
        paginaAtual: proxima.numero,
        temProxima: proxima.temProxima,
      ));
    } on DioException catch (erro) {
      emit(HistoricoCarregado(
        jornadas: estado.jornadas,
        paginaAtual: estado.paginaAtual,
        temProxima: estado.temProxima,
        mensagemDeErro: erro.mensagemDaApi,
      ));
    }
  }
}
