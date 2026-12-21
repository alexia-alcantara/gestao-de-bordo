import 'package:flutter/material.dart';

import '../../../../core/ui/formatos.dart';
import '../../../../core/ui/tema.dart';
import '../../../jornada/data/jornada.dart';

class LinhaDoTempo extends StatelessWidget {
  const LinhaDoTempo({super.key, required this.jornada});

  final Jornada jornada;

  @override
  Widget build(BuildContext context) {
    final registros = jornada.registros;
    final aguardandoDevolucao = jornada.status == StatusJornada.aberta;

    return Column(
      children: [
        for (final (indice, registro) in registros.indexed)
          _Passo(
            feito: true,
            ehUltimo: indice == registros.length - 1 && !aguardandoDevolucao,
            proximoFeito: indice < registros.length - 1,
            conteudo: _DetalheDoRegistro(registro: registro),
          ),
        if (aguardandoDevolucao)
          const _Passo(
            feito: false,
            ehUltimo: true,
            proximoFeito: false,
            conteudo: _RegistroPendente(tipo: TipoRegistro.devolucao),
          ),
      ],
    );
  }
}

class _Passo extends StatelessWidget {
  const _Passo({required this.feito, required this.ehUltimo, required this.proximoFeito, required this.conteudo});

  final bool feito;
  final bool ehUltimo;
  final bool proximoFeito;
  final Widget conteudo;

  @override
  Widget build(BuildContext context) {
    final corPendente = Theme.of(context).colorScheme.outlineVariant;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                _Marcador(feito: feito),
                if (!ehUltimo)
                  Expanded(
                    child: Container(width: 2, color: proximoFeito ? CoresDoApp.sucesso : corPendente),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 3, bottom: ehUltimo ? 0 : 24),
              child: conteudo,
            ),
          ),
        ],
      ),
    );
  }
}

class _Marcador extends StatelessWidget {
  const _Marcador({required this.feito});

  final bool feito;

  @override
  Widget build(BuildContext context) {
    final corPendente = Theme.of(context).colorScheme.outlineVariant;

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: feito ? CoresDoApp.sucesso : Colors.white,
        border: feito ? null : Border.all(color: corPendente, width: 2),
      ),
      child: feito ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
    );
  }
}

class _DetalheDoRegistro extends StatelessWidget {
  const _DetalheDoRegistro({required this.registro});

  final Registro registro;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final latitude = registro.latitude;
    final longitude = registro.longitude;
    final fotoUrl = registro.fotoUrl;
    final textoSecundario = TextStyle(color: cores.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(registro.tipo.descricao, style: textos.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text('${registro.registradoEm.quando} · ${registro.km} km', style: textoSecundario),
        if (latitude != null && longitude != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: cores.onSurfaceVariant),
              const SizedBox(width: 4),
              Text('${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}', style: textoSecundario),
            ],
          ),
        ],
        if (fotoUrl != null) ...[
          const SizedBox(height: 8),
          _MiniaturaDaFoto(url: fotoUrl),
        ],
      ],
    );
  }
}

class _MiniaturaDaFoto extends StatelessWidget {
  const _MiniaturaDaFoto({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        url,
        width: 140,
        height: 90,
        fit: BoxFit.cover,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        errorBuilder: (_, _, _) => Container(
          width: 140,
          height: 90,
          color: cores.surfaceContainerHighest,
          child: Icon(Icons.broken_image_outlined, color: cores.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _RegistroPendente extends StatelessWidget {
  const _RegistroPendente({required this.tipo});

  final TipoRegistro tipo;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tipo.descricao, style: textos.titleSmall?.copyWith(color: cores.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text('Aguardando registro…', style: TextStyle(color: cores.onSurfaceVariant)),
      ],
    );
  }
}
