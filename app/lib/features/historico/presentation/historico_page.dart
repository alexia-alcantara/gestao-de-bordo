import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ui/aviso.dart';
import '../../../core/ui/erro_ao_carregar.dart';
import '../../jornada/data/jornada_repository.dart';
import '../cubit/historico_cubit.dart';
import '../cubit/historico_state.dart';
import 'widgets/cartao_do_historico.dart';

class HistoricoPage extends StatelessWidget {
  const HistoricoPage({super.key, required this.ehGestor});

  final bool ehGestor;

  static Route<void> rota({required bool ehGestor}) =>
      MaterialPageRoute(builder: (_) => HistoricoPage(ehGestor: ehGestor));

  @override
  Widget build(BuildContext context) {
    if (!ehGestor) {
      return Scaffold(
        appBar: AppBar(title: const Text('Histórico')),
        body: const _ListaDoHistorico(todas: false),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Histórico'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [Tab(text: 'Minhas Viagens'), Tab(text: 'Todos')],
          ),
        ),
        body: const TabBarView(
          children: [_ListaDoHistorico(todas: false), _ListaDoHistorico(todas: true)],
        ),
      ),
    );
  }
}

class _ListaDoHistorico extends StatelessWidget {
  const _ListaDoHistorico({required this.todas});

  final bool todas;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HistoricoCubit(context.read<JornadaRepository>(), todas: todas)..carregar(),
      child: _ListaView(mostrarMotorista: todas),
    );
  }
}

class _ListaView extends StatelessWidget {
  const _ListaView({required this.mostrarMotorista});

  final bool mostrarMotorista;

  static const _distanciaDoFimParaCarregarMais = 300.0;

  void _reagir(BuildContext context, HistoricoState estado) {
    if (estado is HistoricoCarregado && estado.mensagemDeErro != null) {
      Aviso.erro(context, estado.mensagemDeErro!);
    }
  }

  bool _aoRolar(BuildContext context, ScrollNotification notificacao) {
    if (notificacao.metrics.extentAfter < _distanciaDoFimParaCarregarMais) {
      context.read<HistoricoCubit>().carregarMais();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HistoricoCubit>();

    return BlocConsumer<HistoricoCubit, HistoricoState>(
      listener: _reagir,
      builder: (context, estado) => switch (estado) {
        HistoricoCarregando() => const Center(child: CircularProgressIndicator()),
        HistoricoErro(:final mensagem) => ErroAoCarregar(mensagem: mensagem, aoTentarNovamente: cubit.carregar),
        HistoricoCarregado(:final jornadas) when jornadas.isEmpty => const Center(
          child: Text('Nenhuma viagem registrada'),
        ),
        HistoricoCarregado(:final jornadas, :final carregandoMais) => NotificationListener<ScrollNotification>(
          onNotification: (notificacao) => _aoRolar(context, notificacao),
          child: RefreshIndicator(
            onRefresh: cubit.carregar,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              itemCount: jornadas.length + (carregandoMais ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, indice) => indice == jornadas.length
                  ? const Center(child: CircularProgressIndicator())
                  : Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: CartaoDoHistorico(jornada: jornadas[indice], mostrarMotorista: mostrarMotorista),
                      ),
                    ),
            ),
          ),
        ),
      },
    );
  }
}
