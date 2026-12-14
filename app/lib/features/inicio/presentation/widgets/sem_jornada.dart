import 'package:flutter/material.dart';

class SemJornada extends StatelessWidget {
  const SemJornada({super.key, required this.aoRetirar});

  final VoidCallback aoRetirar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.no_crash_outlined, size: 56, color: cores.outline),
            const SizedBox(height: 12),
            Text('Nenhum veículo com você', style: textos.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Retire um veículo para começar a jornada',
              textAlign: TextAlign.center,
              style: textos.bodyMedium?.copyWith(color: cores.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: aoRetirar,
              icon: const Icon(Icons.key_outlined),
              label: const Text('Retirar veículo'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
          ],
        ),
      ),
    );
  }
}
