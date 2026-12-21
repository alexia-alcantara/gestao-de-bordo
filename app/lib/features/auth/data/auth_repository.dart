import 'dart:convert';

import '../../../core/api/api_client.dart';
import '../../../core/armazenamento/token_storage.dart';

class AuthRepository {
  AuthRepository(this._apiClient, this._tokenStorage);

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<void> entrar({required String email, required String senha}) async {
    final resposta = await _apiClient.dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'senha': senha},
    );

    await _tokenStorage.salvar(resposta.data!['token'] as String);
  }

  Future<void> sair() => _tokenStorage.apagar();

  Future<bool> estaLogado() async => await _tokenStorage.ler() != null;

  Future<String?> nomeDoUsuarioLogado() async {
    final token = await _tokenStorage.ler();
    if (token == null) return null;

    return _dadosDoToken(token)['nome'] as String?;
  }

  Future<bool> usuarioLogadoEhGestor() async {
    final token = await _tokenStorage.ler();
    if (token == null) return false;

    return _dadosDoToken(token)['perfil'] == 'GESTOR';
  }

  Map<String, dynamic> _dadosDoToken(String token) {
    final dadosCodificados = base64Url.normalize(token.split('.')[1]);
    final dadosEmTexto = utf8.decode(base64Url.decode(dadosCodificados));

    return jsonDecode(dadosEmTexto) as Map<String, dynamic>;
  }
}
