import 'package:flutter/material.dart';

import '../../../../core/ui/tema.dart';
import '../../../jornada/data/veiculo.dart';

class CartaoDaFrota extends StatelessWidget {
  const CartaoDaFrota({super.key, required this.veiculo, this.aoTocar});

  final Veiculo veiculo;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: cores.primaryContainer,
                child: Icon(Icons.directions_car_filled, color: cores.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(veiculo.placa, style: textos.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(veiculo.modelo, style: TextStyle(color: cores.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Text('Km atual: ${veiculo.kmAtual}', style: TextStyle(color: cores.onSurfaceVariant)),
                  ],
                ),
              ),
              _ChipDeStatus(status: veiculo.status),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipDeStatus extends StatelessWidget {
  const _ChipDeStatus({required this.status});

  final StatusVeiculo status;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final (texto, cor, fundo) = switch (status) {
      StatusVeiculo.disponivel => ('Disponível', CoresDoApp.sucesso, CoresDoApp.sucessoClaro),
      StatusVeiculo.emUso => ('Em uso', CoresDoApp.atencao, CoresDoApp.atencaoClaro),
      StatusVeiculo.manutencao => ('Manutenção', cores.onSurfaceVariant, cores.surfaceContainerHighest),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(20)),
      child: Text(texto, style: TextStyle(color: cor, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}
