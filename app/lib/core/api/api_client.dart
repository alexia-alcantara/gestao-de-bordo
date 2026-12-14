import 'dart:async';

import 'package:dio/dio.dart';

import '../armazenamento/token_storage.dart';
import '../config/ambiente.dart';

class ApiClient {
  ApiClient(this._tokenStorage) {
    dio = Dio(
      BaseOptions(
        baseUrl: Ambiente.urlDaApi,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _adicionarToken,
        onError: _tratarSessaoExpirada,
      ),
    );
  }

  final TokenStorage _tokenStorage;
  final _sessaoExpirada = StreamController<void>.broadcast();

  late final Dio dio;

  Stream<void> get aoExpirarSessao => _sessaoExpirada.stream;

  Future<void> _adicionarToken(RequestOptions requisicao, RequestInterceptorHandler handler) async {
    final token = await _tokenStorage.ler();

    if (token != null) {
      requisicao.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(requisicao);
  }

  Future<void> _tratarSessaoExpirada(DioException erro, ErrorInterceptorHandler handler) async {
    final ehTentativaDeLogin = erro.requestOptions.path == '/auth/login';

    if (erro.response?.statusCode == 401 && !ehTentativaDeLogin) {
      await _tokenStorage.apagar();
      _sessaoExpirada.add(null);
    }

    handler.next(erro);
  }
}
