import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ui/erro_ao_carregar.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/login_page.dart';
import '../../jornada/data/jornada.dart';
import '../../jornada/data/jornada_repository.dart';
import '../../jornada/presentation/retirada_page.dart';
import '../cubit/inicio_cubit.dart';
import '../cubit/inicio_state.dart';
import 'widgets/cartao_da_jornada.dart';
import 'widgets/sem_jornada.dart';
import '../../jornada/presentation/registro_page.dart';
import '../../historico/presentation/historico_page.dart';
import '../../veiculos/presentation/veiculos_page.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  static Route<void> rota() =>
      MaterialPageRoute(builder: (_) => const InicioPage());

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

  Future<void> _abrirHistorico(BuildContext context) async {
    final ehGestor = await context
        .read<AuthRepository>()
        .usuarioLogadoEhGestor();

    if (!context.mounted) return;
    Navigator.of(context).push(HistoricoPage.rota(ehGestor: ehGestor));
  }

  Future<void> _abrirVeiculos(BuildContext context) async {
    final ehGestor = await context
        .read<AuthRepository>()
        .usuarioLogadoEhGestor();

    if (!context.mounted) return;
    Navigator.of(context).push(VeiculosPage.rota(ehGestor: ehGestor));
  }

  Future<void> _retirar(BuildContext context) async {
    final retirou = await Navigator.of(context).push(RetiradaPage.rota());

    if (retirou == true && context.mounted) {
      context.read<InicioCubit>().carregar();
    }
  }

  Future<void> _registrar(
    BuildContext context,
    Jornada jornada,
    TipoRegistro tipo,
  ) async {
    final registrou = await Navigator.of(
      context,
    ).push(RegistroPage.rota(jornada: jornada, tipo: tipo));

    if (registrou == true && context.mounted) {
      context.read<InicioCubit>().carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diário de Bordo'),
        actions: [
          IconButton(
            tooltip: 'Veículos',
            icon: const Icon(Icons.directions_car_outlined),
            onPressed: () => _abrirVeiculos(context),
          ),
          IconButton(
            tooltip: 'Histórico',
            icon: const Icon(Icons.history),
            onPressed: () => _abrirHistorico(context),
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => _sair(context),
          ),
        ],
      ),
      body: BlocBuilder<InicioCubit, InicioState>(
        builder: (context, estado) => switch (estado) {
          InicioCarregando() => const Center(
            child: CircularProgressIndicator(),
          ),
          InicioErro(:final mensagem) => ErroAoCarregar(
            mensagem: mensagem,
            aoTentarNovamente: context.read<InicioCubit>().carregar,
          ),
          InicioCarregado(:final nomeDoUsuario, :final jornada) =>
            RefreshIndicator(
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
                              aoRegistrar: (tipo) =>
                                  _registrar(context, jornada, tipo),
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
