import 'package:flutter/material.dart';

import '../../../../core/ui/formatos.dart';
import '../../../../core/ui/tema.dart';
import '../../../jornada/data/jornada_resumo.dart';

class CartaoDoHistorico extends StatelessWidget {
  const CartaoDoHistorico({super.key, required this.jornada, required this.mostrarMotorista});

  final JornadaResumo jornada;
  final bool mostrarMotorista;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final textoSecundario = TextStyle(color: cores.onSurfaceVariant);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  Text(jornada.placa, style: textos.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  Text(jornada.modelo, style: textoSecundario),
                  const SizedBox(height: 8),
                  Text('${jornada.iniciadaEm.data} · ${jornada.duracao.descricao}', style: textoSecundario),
                  Text('${jornada.kmPercorrido} km percorridos', style: textoSecundario),
                  if (mostrarMotorista) Text(jornada.motorista, style: textoSecundario),
                ],
              ),
            ),
            _ChipDeStatus(estaAberta: jornada.estaAberta),
          ],
        ),
      ),
    );
  }
}

class _ChipDeStatus extends StatelessWidget {
  const _ChipDeStatus({required this.estaAberta});

  final bool estaAberta;

  @override
  Widget build(BuildContext context) {
    final (texto, cor, fundo) = estaAberta
        ? ('Em andamento', CoresDoApp.atencao, CoresDoApp.atencaoClaro)
        : ('Concluída', CoresDoApp.sucesso, CoresDoApp.sucessoClaro);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(20)),
      child: Text(texto, style: TextStyle(color: cor, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}
