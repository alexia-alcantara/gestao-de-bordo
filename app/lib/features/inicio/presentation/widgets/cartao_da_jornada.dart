import 'package:flutter/material.dart';

import '../../../jornada/data/jornada.dart';

class CartaoDaJornada extends StatelessWidget {
  const CartaoDaJornada({super.key, required this.jornada, required this.aoRegistrar});

  final Jornada jornada;
  final ValueChanged<TipoRegistro> aoRegistrar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final ultimo = jornada.ultimoRegistro;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card.filled(
          color: cores.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.directions_car_filled, color: cores.onPrimaryContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(jornada.modelo, style: textos.titleLarge?.copyWith(color: cores.onPrimaryContainer)),
                    ),
                    Chip(label: Text(jornada.placa)),
                  ],
                ),
                const SizedBox(height: 16),
                _Informacao(icone: Icons.flag_outlined, texto: jornada.objetivo),
                _Informacao(icone: Icons.schedule, texto: 'Retirado ${_quando(jornada.iniciadaEm)}'),
                _Informacao(icone: Icons.speed, texto: '${jornada.kmAtual} km'),
                _Informacao(
                  icone: Icons.history,
                  texto: 'Último registro: ${ultimo.tipo.descricao} ${_quando(ultimo.registradoEm)}',
                ),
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

   static String _quando(DateTime data) {
    final local = data.toLocal();
    final agora = DateTime.now();
    String doisDigitos(int valor) => valor.toString().padLeft(2, '0');

    final horario = '${doisDigitos(local.hour)}:${doisDigitos(local.minute)}';
    final ehHoje = local.year == agora.year && local.month == agora.month && local.day == agora.day;

    if (ehHoje) return 'hoje às $horario';
    return 'em ${doisDigitos(local.day)}/${doisDigitos(local.month)} às $horario';
  }
}

class _Informacao extends StatelessWidget {
  const _Informacao({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.onPrimaryContainer;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icone, size: 18, color: cor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(texto, style: TextStyle(color: cor)),
          ),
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
