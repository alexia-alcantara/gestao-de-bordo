import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/mensagem_da_api.dart';
import '../../veiculos/data/veiculo_repository.dart';
import '../data/jornada_repository.dart';
import '../data/veiculo.dart';
import 'retirada_state.dart';

class RetiradaCubit extends Cubit<RetiradaState> {
  RetiradaCubit(this._jornadaRepository, this._veiculoRepository) : super(const RetiradaCarregando());

  final JornadaRepository _jornadaRepository;
  final VeiculoRepository _veiculoRepository;

  Future<void> carregarVeiculos() async {
    emit(const RetiradaCarregando());

    try {
      final veiculos = await _veiculoRepository.listar();
      emit(RetiradaPronta(veiculos: veiculos.where((veiculo) => veiculo.estaDisponivel).toList()));
    } on DioException catch (erro) {
      emit(RetiradaErroAoCarregar(erro.mensagemDaApi));
    }
  }

  Future<void> retirar({
    required Veiculo veiculo,
    required String objetivo,
    required int km,
    required bool termoAceito,
  }) async {
    final estado = state;
    if (estado is! RetiradaPronta || estado.enviando) return;

    emit(RetiradaPronta(veiculos: estado.veiculos, enviando: true));

    try {
      final jornada = await _jornadaRepository.retirar(
        veiculoId: veiculo.id,
        objetivo: objetivo.trim(),
        km: km,
        termoAceito: termoAceito,
      );
      emit(RetiradaConcluida(jornada));
    } on DioException catch (erro) {
      emit(RetiradaPronta(veiculos: estado.veiculos, mensagemDeErro: erro.mensagemDaApi));
    }
  }
}
