import 'package:dio/dio.dart';

extension MensagemDaApi on DioException {
  String get mensagemDaApi {
    final corpo = response?.data;

    if (corpo is Map && corpo['mensagem'] is String) {
      return corpo['mensagem'] as String;
    }

    return switch (type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout => 'Sem conexão com o servidor',
      _ => 'Erro inesperado. Tente novamente',
    };
  }
}
