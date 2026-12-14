sealed class LoginState {
  const LoginState();
}

final class LoginInicial extends LoginState {
  const LoginInicial();
}

final class LoginCarregando extends LoginState {
  const LoginCarregando();
}

final class LoginSucesso extends LoginState {
  const LoginSucesso();
}

final class LoginErro extends LoginState {
  const LoginErro(this.mensagem);

  final String mensagem;
}
