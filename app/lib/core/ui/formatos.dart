extension FormatosDeData on DateTime {
  String get horario {
    final local = toLocal();
    return '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
  }

  String get quando {
    final local = toLocal();
    final agora = DateTime.now();
    final ehHoje = local.year == agora.year && local.month == agora.month && local.day == agora.day;

    if (ehHoje) return 'hoje às $horario';
    return 'em ${_doisDigitos(local.day)}/${_doisDigitos(local.month)} às $horario';
  }

  static String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');
}
