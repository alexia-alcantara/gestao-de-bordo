extension FormatosDeData on DateTime {
  String get horario {
    final local = toLocal();
    return '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
  }

  String get data {
    final local = toLocal();
    return '${_doisDigitos(local.day)}/${_doisDigitos(local.month)}/${local.year}';
  }

  String get quando {
    final local = toLocal();
    final agora = DateTime.now();
    final ehHoje = local.year == agora.year && local.month == agora.month && local.day == agora.day;

    if (ehHoje) return 'hoje às $horario';
    return 'em ${_doisDigitos(local.day)}/${_doisDigitos(local.month)} às $horario';
  }
}

extension FormatosDeDuracao on Duration {
  String get descricao {
    final dias = inDays;
    final horas = inHours.remainder(24);
    final minutos = inMinutes.remainder(60);

    if (dias > 0) return '${dias}d ${horas}h';
    if (horas > 0) return '${horas}h ${_doisDigitos(minutos)}min';
    return '${minutos}min';
  }
}

String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');
