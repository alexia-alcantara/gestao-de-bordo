import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ui/aviso.dart';
import '../../principal/presentation/principal_page.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';
import '../data/auth_repository.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static Route<void> rota() =>
      MaterialPageRoute(builder: (_) => const LoginPage());

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(context.read<AuthRepository>()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formulario = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _senhaVisivel = false;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _entrar() {
    if (!_formulario.currentState!.validate()) return;

    context.read<LoginCubit>().entrar(email: _email.text, senha: _senha.text);
  }

  void _reagirAoLogin(BuildContext context, LoginState estado) {
    switch (estado) {
      case LoginSucesso():
                Navigator.of(context).pushReplacement(PrincipalPage.rota());
      case LoginErro(:final mensagem):
        Aviso.erro(context, mensagem);
      case LoginInicial() || LoginCarregando():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      body: BlocConsumer<LoginCubit, LoginState>(
        listener: _reagirAoLogin,
        builder: (context, estado) {
          final carregando = estado is LoginCarregando;

          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formulario,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.directions_car_filled_outlined,
                          size: 72,
                          color: cores.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Diário de Bordo',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: cores.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          'Controle de Frota',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 40),
                        TextFormField(
                          controller: _email,
                          enabled: !carregando,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'E-mail',
                            prefixIcon: Icon(Icons.mail_outline),
                          ),
                          validator: (valor) =>
                              (valor == null || valor.trim().isEmpty)
                              ? 'Informe o e-mail'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _senha,
                          enabled: !carregando,
                          obscureText: !_senhaVisivel,
                          autofillHints: const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: 'Senha',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _senhaVisivel
                                  ? 'Ocultar senha'
                                  : 'Mostrar senha',
                              icon: Icon(
                                _senhaVisivel
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                              onPressed: () => setState(
                                () => _senhaVisivel = !_senhaVisivel,
                              ),
                            ),
                          ),
                          validator: (valor) => (valor == null || valor.isEmpty)
                              ? 'Informe a senha'
                              : null,
                          onFieldSubmitted: (_) => _entrar(),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: carregando ? null : _entrar,
                          child: carregando
                              ? const SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text('Entrar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
