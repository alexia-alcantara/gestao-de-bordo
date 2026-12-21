import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/mensagem_da_api.dart';
import '../data/veiculo_repository.dart';
import 'veiculos_state.dart';

class VeiculosCubit extends Cubit<VeiculosState> {
  VeiculosCubit(this._veiculoRepository) : super(const VeiculosCarregando());

  final VeiculoRepository _veiculoRepository;

  Future<void> carregar() async {
    if (state is! VeiculosCarregados) emit(const VeiculosCarregando());

    try {
      final veiculos = await _veiculoRepository.listar();
      emit(VeiculosCarregados(veiculos));
    } on DioException catch (erro) {
      emit(VeiculosErro(erro.mensagemDaApi));
    }
  }
}
