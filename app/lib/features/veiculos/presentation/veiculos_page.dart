import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ui/erro_ao_carregar.dart';
import '../../jornada/data/veiculo.dart';
import '../cubit/veiculos_cubit.dart';
import '../cubit/veiculos_state.dart';
import '../data/veiculo_repository.dart';
import 'formulario_de_veiculo_page.dart';
import 'widgets/cartao_da_frota.dart';

class VeiculosPage extends StatelessWidget {
  const VeiculosPage({super.key, required this.ehGestor});

  final bool ehGestor;

  static Route<void> rota({required bool ehGestor}) =>
      MaterialPageRoute(builder: (_) => VeiculosPage(ehGestor: ehGestor));

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VeiculosCubit(context.read<VeiculoRepository>())..carregar(),
      child: _VeiculosView(ehGestor: ehGestor),
    );
  }
}

class _VeiculosView extends StatefulWidget {
  const _VeiculosView({required this.ehGestor});

  final bool ehGestor;

  @override
  State<_VeiculosView> createState() => _VeiculosViewState();
}

class _VeiculosViewState extends State<_VeiculosView> {
  String _busca = '';

  List<Veiculo> _filtrar(List<Veiculo> veiculos) {
    final termo = _busca.trim().toLowerCase();
    if (termo.isEmpty) return veiculos;

    return veiculos
        .where((veiculo) => veiculo.placa.toLowerCase().contains(termo) || veiculo.modelo.toLowerCase().contains(termo))
        .toList();
  }

  Future<void> _abrirFormulario({Veiculo? veiculo}) async {
    final salvou = await Navigator.of(context).push(FormularioDeVeiculoPage.rota(veiculo: veiculo));

    if (salvou == true && mounted) {
      context.read<VeiculosCubit>().carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VeiculosCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('Veículos')),
      floatingActionButton: widget.ehGestor
          ? FloatingActionButton.extended(
              onPressed: () => _abrirFormulario(),
              icon: const Icon(Icons.add),
              label: const Text('Novo veículo'),
            )
          : null,
      body: BlocBuilder<VeiculosCubit, VeiculosState>(
        builder: (context, estado) => switch (estado) {
          VeiculosCarregando() => const Center(child: CircularProgressIndicator()),
          VeiculosErro(:final mensagem) => ErroAoCarregar(mensagem: mensagem, aoTentarNovamente: cubit.carregar),
          VeiculosCarregados(:final veiculos) => _listaDeVeiculos(_filtrar(veiculos), cubit),
        },
      ),
    );
  }

  Widget _listaDeVeiculos(List<Veiculo> veiculos, VeiculosCubit cubit) {
    return RefreshIndicator(
      onRefresh: cubit.carregar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    onChanged: (texto) => setState(() => _busca = texto),
                    decoration: const InputDecoration(
                      hintText: 'Buscar por placa ou modelo',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (veiculos.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 32),
                      child: Text('Nenhum veículo encontrado', textAlign: TextAlign.center),
                    ),
                  for (final veiculo in veiculos) ...[
                    CartaoDaFrota(
                      veiculo: veiculo,
                      aoTocar: widget.ehGestor ? () => _abrirFormulario(veiculo: veiculo) : null,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
