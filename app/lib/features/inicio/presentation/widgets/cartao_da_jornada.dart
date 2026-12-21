import 'package:flutter/material.dart';

import '../../../../core/ui/formatos.dart';
import '../../../../core/ui/tema.dart';
import '../../../jornada/data/jornada.dart';
import 'linha_do_tempo.dart';

class CartaoDaJornada extends StatelessWidget {
  const CartaoDaJornada({super.key, required this.jornada, required this.aoRegistrar});

  final Jornada jornada;
  final ValueChanged<TipoRegistro> aoRegistrar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResumoDaJornada(jornada: jornada),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Jornada do veículo', style: textos.titleMedium),
                const SizedBox(height: 16),
                LinhaDoTempo(jornada: jornada),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('O que você quer registrar?', style: textos.titleMedium),
        const SizedBox(height: 12),
        for (final tipo in jornada.proximosRegistros) ...[
          _BotaoDeRegistro(tipo: tipo, aoPressionar: () => aoRegistrar(tipo)),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ResumoDaJornada extends StatelessWidget {
  const _ResumoDaJornada({required this.jornada});

  final Jornada jornada;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SeloEmAndamento(),
            const SizedBox(height: 16),
            Text(jornada.placa, style: textos.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            Text(jornada.modelo, style: textos.bodyLarge?.copyWith(color: cores.onSurfaceVariant)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: cores.primaryContainer, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Icon(Icons.key_outlined, size: 20, color: cores.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Retirada ${jornada.iniciadaEm.quando} por ${jornada.motorista}',
                      style: TextStyle(color: cores.onPrimaryContainer),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.flag_outlined, size: 20, color: cores.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(child: Text(jornada.objetivo)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SeloEmAndamento extends StatelessWidget {
  const _SeloEmAndamento();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(color: CoresDoApp.sucessoClaro, borderRadius: BorderRadius.all(Radius.circular(20))),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.directions_car_filled, size: 18, color: CoresDoApp.sucesso),
          SizedBox(width: 6),
          Text('Viagem em andamento', style: TextStyle(color: CoresDoApp.sucesso, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _BotaoDeRegistro extends StatelessWidget {
  const _BotaoDeRegistro({required this.tipo, required this.aoPressionar});

  final TipoRegistro tipo;
  final VoidCallback aoPressionar;

  @override
  Widget build(BuildContext context) {
    final (icone, texto) = switch (tipo) {
      TipoRegistro.chegadaCasa => (Icons.home_outlined, 'Cheguei em casa'),
      TipoRegistro.saidaCasa => (Icons.directions_car_outlined, 'Saí de casa'),
      TipoRegistro.chegadaEmpresa => (Icons.business_outlined, 'Cheguei na empresa'),
      TipoRegistro.devolucao => (Icons.key_off_outlined, 'Devolver veículo'),
      TipoRegistro.retirada => (Icons.key_outlined, 'Retirar veículo'),
    };

    return tipo == TipoRegistro.devolucao
        ? FilledButton.tonalIcon(onPressed: aoPressionar, icon: Icon(icone), label: Text(texto))
        : OutlinedButton.icon(onPressed: aoPressionar, icon: Icon(icone), label: Text(texto));
  }
}
