import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/mensagem_da_api.dart';
import '../../auth/data/auth_repository.dart';
import '../../jornada/data/jornada_repository.dart';
import 'inicio_state.dart';

class InicioCubit extends Cubit<InicioState> {
  InicioCubit(this._authRepository, this._jornadaRepository) : super(const InicioCarregando());

  final AuthRepository _authRepository;
  final JornadaRepository _jornadaRepository;

  Future<void> carregar() async {
    if (state is! InicioCarregado) emit(const InicioCarregando());

    try {
      final nome = await _authRepository.nomeDoUsuarioLogado();
      final jornada = await _jornadaRepository.buscarAtual();

      emit(InicioCarregado(nomeDoUsuario: nome ?? '', jornada: jornada));
    } on DioException catch (erro) {
      emit(InicioErro(erro.mensagemDaApi));
    }
  }
}
