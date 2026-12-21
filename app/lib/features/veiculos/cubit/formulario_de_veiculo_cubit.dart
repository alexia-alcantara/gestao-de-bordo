import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/mensagem_da_api.dart';
import '../../jornada/data/veiculo.dart';
import '../data/veiculo_repository.dart';
import 'formulario_de_veiculo_state.dart';

class FormularioDeVeiculoCubit extends Cubit<FormularioDeVeiculoState> {
  FormularioDeVeiculoCubit(this._veiculoRepository, {this.veiculoEmEdicao}) : super(const FormularioPreenchendo());

  final VeiculoRepository _veiculoRepository;
  final Veiculo? veiculoEmEdicao;

  Future<void> salvar({required String placa, required String modelo, required int kmAtual}) async {
    final estado = state;
    if (estado is! FormularioPreenchendo || estado.enviando) return;

    emit(const FormularioPreenchendo(enviando: true));

    try {
      final emEdicao = veiculoEmEdicao;
      final veiculo = emEdicao == null
          ? await _veiculoRepository.cadastrar(placa: placa, modelo: modelo, kmAtual: kmAtual)
          : await _veiculoRepository.atualizar(id: emEdicao.id, placa: placa, modelo: modelo, kmAtual: kmAtual);

      emit(FormularioSalvo(veiculo));
    } on DioException catch (erro) {
      emit(FormularioPreenchendo(mensagemDeErro: erro.mensagemDaApi));
    }
  }
}
