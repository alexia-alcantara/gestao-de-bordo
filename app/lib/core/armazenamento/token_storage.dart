import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage([FlutterSecureStorage? armazenamento])
      : _armazenamento = armazenamento ?? const FlutterSecureStorage();

  static const _chaveDoToken = 'token_jwt';

  final FlutterSecureStorage _armazenamento;

  Future<String?> ler() => _armazenamento.read(key: _chaveDoToken);

  Future<void> salvar(String token) => _armazenamento.write(key: _chaveDoToken, value: token);

  Future<void> apagar() => _armazenamento.delete(key: _chaveDoToken);
}
