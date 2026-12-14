import 'package:flutter/material.dart';

import '../../../../core/ui/tema.dart';
import '../../data/veiculo.dart';

class CartaoDoVeiculo extends StatelessWidget {
  const CartaoDoVeiculo({super.key, required this.veiculo, required this.selecionado, required this.aoSelecionar});

  final Veiculo veiculo;
  final bool selecionado;
  final VoidCallback? aoSelecionar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selecionado ? CoresDoApp.primaria : Colors.transparent, width: 2),
      ),
      child: InkWell(
        onTap: aoSelecionar,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: CoresDoApp.fundo, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.directions_car_filled, color: CoresDoApp.primaria, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(veiculo.placa, style: textos.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(veiculo.modelo, style: textos.bodyMedium),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const _ChipDisponivel(),
                        const SizedBox(width: 8),
                        const Icon(Icons.speed, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text('${veiculo.kmAtual} km', style: textos.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                selecionado ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selecionado ? CoresDoApp.primaria : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipDisponivel extends StatelessWidget {
  const _ChipDisponivel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: const BoxDecoration(
        color: CoresDoApp.sucessoClaro,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: const Text(
        'Disponível',
        style: TextStyle(color: CoresDoApp.sucesso, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
