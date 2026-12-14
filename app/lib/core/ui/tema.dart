import 'package:flutter/material.dart';

abstract final class CoresDoApp {
  static const primaria = Color(0xFF0B4DA2);
  static const fundo = Color(0xFFF3F6FB);
  static const texto = Color(0xFF0D1B3E);
  static const sucesso = Color(0xFF2E7D32);
  static const sucessoClaro = Color(0xFFE3F4E5);
  static const atencao = Color(0xFFF5A623);
  static const atencaoClaro = Color(0xFFFDEBD3);
  static const erro = Color(0xFFC62828);
}

abstract final class TemaDoApp {
  static const _bordaArredondada = BorderRadius.all(Radius.circular(16));
  static const _alturaDosBotoes = Size.fromHeight(52);
  static const _textoDosBotoes = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

  static ThemeData get claro {
    final cores = ColorScheme.fromSeed(
      seedColor: CoresDoApp.primaria,
      primary: CoresDoApp.primaria,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: CoresDoApp.texto,
      error: CoresDoApp.erro,
    );

    return ThemeData(
      colorScheme: cores,
      scaffoldBackgroundColor: CoresDoApp.fundo,
      appBarTheme: const AppBarTheme(
        backgroundColor: CoresDoApp.primaria,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: CoresDoApp.primaria.withValues(alpha: 0.12),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: _bordaArredondada),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _alturaDosBotoes,
          shape: const StadiumBorder(),
          textStyle: _textoDosBotoes,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _alturaDosBotoes,
          shape: const StadiumBorder(),
          foregroundColor: CoresDoApp.primaria,
          backgroundColor: Colors.white,
          side: const BorderSide(color: CoresDoApp.primaria, width: 1.5),
          textStyle: _textoDosBotoes,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cores.outlineVariant),
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: CoresDoApp.fundo,
        side: BorderSide.none,
        shape: StadiumBorder(),
        labelStyle: TextStyle(color: CoresDoApp.texto, fontWeight: FontWeight.w600),
      ),
    );
  }
}
