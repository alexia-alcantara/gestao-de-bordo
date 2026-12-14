import 'dart:async';

import 'package:flutter/material.dart';

import 'tema.dart';

enum TipoAviso {
  sucesso(Icons.check_circle_outline, CoresDoApp.sucesso),
  erro(Icons.error_outline, CoresDoApp.erro),
  informacao(Icons.info_outline, CoresDoApp.primaria);

  const TipoAviso(this.icone, this.cor);

  final IconData icone;
  final Color cor;
}

abstract final class Aviso {
  static OverlayEntry? _atual;

  static void sucesso(BuildContext context, String mensagem) =>
      mostrar(context, mensagem, tipo: TipoAviso.sucesso);

  static void erro(BuildContext context, String mensagem) =>
      mostrar(context, mensagem, tipo: TipoAviso.erro);

  static void informacao(BuildContext context, String mensagem) =>
      mostrar(context, mensagem, tipo: TipoAviso.informacao);

  static void mostrar(BuildContext context, String mensagem, {required TipoAviso tipo}) {
    _fechar();

    late final OverlayEntry entrada;
    entrada = OverlayEntry(
      builder: (_) => _AvisoFlutuante(
        mensagem: mensagem,
        tipo: tipo,
        aoFechar: () {
          if (_atual == entrada) _fechar();
        },
      ),
    );

    _atual = entrada;
    Overlay.of(context).insert(entrada);
  }

  static void _fechar() {
    _atual?.remove();
    _atual = null;
  }
}

class _AvisoFlutuante extends StatefulWidget {
  const _AvisoFlutuante({required this.mensagem, required this.tipo, required this.aoFechar});

  final String mensagem;
  final TipoAviso tipo;
  final VoidCallback aoFechar;

  @override
  State<_AvisoFlutuante> createState() => _AvisoFlutuanteState();
}

class _AvisoFlutuanteState extends State<_AvisoFlutuante> with SingleTickerProviderStateMixin {
  static const _duracaoNaTela = Duration(seconds: 4);

  late final AnimationController _animacao;
  late final Animation<double> _entrada;
  late final Timer _temporizador;

  @override
  void initState() {
    super.initState();
    _animacao = AnimationController(vsync: this, duration: const Duration(milliseconds: 250))..forward();
    _entrada = CurvedAnimation(parent: _animacao, curve: Curves.easeOutCubic);
    _temporizador = Timer(_duracaoNaTela, _sair);
  }

  @override
  void dispose() {
    _temporizador.cancel();
    _animacao.dispose();
    super.dispose();
  }

  Future<void> _sair() async {
    _temporizador.cancel();
    await _animacao.reverse();
    widget.aoFechar();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 16,
      left: 16,
      right: 16,
      child: Align(
        alignment: Alignment.topRight,
        child: FadeTransition(
          opacity: _entrada,
          child: SlideTransition(
            position: Tween(begin: const Offset(0.3, 0), end: Offset.zero).animate(_entrada),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Material(
                color: widget.tipo.cor,
                elevation: 6,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                  child: Row(
                    children: [
                      Icon(widget.tipo.icone, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.mensagem,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                        ),
                      ),
                      IconButton(
                        onPressed: _sair,
                        icon: const Icon(Icons.close, size: 18),
                        color: Colors.white,
                        tooltip: 'Fechar',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
