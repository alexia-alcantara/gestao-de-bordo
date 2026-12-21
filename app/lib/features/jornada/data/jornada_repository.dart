import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import 'jornada.dart';
import 'veiculo.dart';
import 'jornada_resumo.dart';

class FotoDoHodometro {
  const FotoDoHodometro({required this.bytes, required this.nomeDoArquivo});

  final Uint8List bytes;
  final String nomeDoArquivo;

  String get tipo => nomeDoArquivo.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
}

class JornadaRepository {
  JornadaRepository(this._apiClient);

  final ApiClient _apiClient;

  Dio get _dio => _apiClient.dio;

  Future<Jornada?> buscarAtual() async {
    try {
      final resposta = await _dio.get<Map<String, dynamic>>('/jornadas/atual');
      return Jornada.daApi(resposta.data!);
    } on DioException catch (erro) {
      if (erro.response?.statusCode == 404) return null;
      rethrow;
    }
  }

    Future<PaginaDeJornadas> listar({required bool todas, required int pagina}) async {
    final resposta = await _dio.get<Map<String, dynamic>>(
      '/jornadas',
      queryParameters: {'todas': todas, 'page': pagina, 'size': 10},
    );

    return PaginaDeJornadas.daApi(resposta.data!);
  }

  Future<List<Veiculo>> listarVeiculos() async {
    final resposta = await _dio.get<List<dynamic>>('/veiculos');

    return resposta.data!.map((veiculo) => Veiculo.daApi(veiculo as Map<String, dynamic>)).toList();
  }

  Future<Jornada> retirar({
    required int veiculoId,
    required String objetivo,
    required int km,
    required bool termoAceito,
  }) async {
    final resposta = await _dio.post<Map<String, dynamic>>(
      '/jornadas/retirada',
      data: {'veiculoId': veiculoId, 'objetivo': objetivo, 'km': km, 'termoAceito': termoAceito},
    );

    return Jornada.daApi(resposta.data!);
  }

  Future<Jornada> registrar({
    required TipoRegistro tipo,
    required int km,
    double? latitude,
    double? longitude,
    FotoDoHodometro? foto,
  }) async {
    final formulario = FormData.fromMap({
      'tipo': tipo.valorNaApi,
      'km': km,
      'latitude': ?latitude,
      'longitude': ?longitude,
      if (foto != null)
        'foto': MultipartFile.fromBytes(
          foto.bytes,
          filename: foto.nomeDoArquivo,
          contentType: DioMediaType.parse(foto.tipo),
        ),
    });

    final resposta = await _dio.post<Map<String, dynamic>>('/jornadas/atual/registros', data: formulario);

    return Jornada.daApi(resposta.data!);
  }

  Future<Jornada> devolver({required int km, String? ocorrencia}) async {
    final resposta = await _dio.post<Map<String, dynamic>>(
      '/jornadas/atual/devolucao',
      data: {'km': km, 'ocorrencia': ?ocorrencia},
    );

    return Jornada.daApi(resposta.data!);
  }
}
