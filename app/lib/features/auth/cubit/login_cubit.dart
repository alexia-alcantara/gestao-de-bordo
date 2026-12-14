import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/mensagem_da_api.dart';
import '../data/auth_repository.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._authRepository) : super(const LoginInicial());

  final AuthRepository _authRepository;

  Future<void> entrar({required String email, required String senha}) async {
    emit(const LoginCarregando());

    try {
      await _authRepository.entrar(email: email.trim(), senha: senha);
      emit(const LoginSucesso());
    } on DioException catch (erro) {
      emit(LoginErro(erro.mensagemDaApi));
    }
  }
}
