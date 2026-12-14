import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ui/aviso.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/login_page.dart';
import '../../jornada/data/jornada.dart';
import '../../jornada/data/jornada_repository.dart';
import '../cubit/inicio_cubit.dart';
import '../cubit/inicio_state.dart';
import 'widgets/cartao_da_jornada.dart';
import 'widgets/sem_jornada.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  static Route<void> rota() => MaterialPageRoute(builder: (_) => const InicioPage());

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InicioCubit(
        context.read<AuthRepository>(),
        context.read<JornadaRepository>(),
      )..carregar(),
      child: const _InicioView(),
    );
  }
}

class _InicioView extends StatelessWidget {
  const _InicioView();

  Future<void> _sair(BuildContext context) async {
    await context.read<AuthRepository>().sair();

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(LoginPage.rota(), (_) => false);
  }

  void _retirar(BuildContext context) {
    Aviso.informacao(context, 'A tela de retirada vem na próxima etapa');
  }

  void _registrar(BuildContext context, TipoRegistro tipo) {
    Aviso.informacao(context, 'Registro de ${tipo.descricao.toLowerCase()} vem nas próximas etapas');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diário de Bordo'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => _sair(context),
          ),
        ],
      ),
      body: BlocBuilder<InicioCubit, InicioState>(
        builder: (context, estado) => switch (estado) {
          InicioCarregando() => const Center(child: CircularProgressIndicator()),
          InicioErro(:final mensagem) => _ErroAoCarregar(
              mensagem: mensagem,
              aoTentarNovamente: context.read<InicioCubit>().carregar,
            ),
          InicioCarregado(:final nomeDoUsuario, :final jornada) => RefreshIndicator(
              onRefresh: context.read<InicioCubit>().carregar,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Olá, $nomeDoUsuario!',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 24),
                          if (jornada == null)
                            SemJornada(aoRetirar: () => _retirar(context))
                          else
                            CartaoDaJornada(
                              jornada: jornada,
                              aoRegistrar: (tipo) => _registrar(context, tipo),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        },
      ),
    );
  }
}

class _ErroAoCarregar extends StatelessWidget {
  const _ErroAoCarregar({required this.mensagem, required this.aoTentarNovamente});

  final String mensagem;
  final VoidCallback aoTentarNovamente;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 56, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(mensagem, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: aoTentarNovamente,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
