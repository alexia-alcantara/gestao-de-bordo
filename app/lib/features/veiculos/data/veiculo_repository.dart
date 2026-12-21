import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../jornada/data/veiculo.dart';

class VeiculoRepository {
  VeiculoRepository(this._apiClient);

  final ApiClient _apiClient;

  Dio get _dio => _apiClient.dio;

  Future<List<Veiculo>> listar() async {
    final resposta = await _dio.get<List<dynamic>>('/veiculos');

    return resposta.data!.map((veiculo) => Veiculo.daApi(veiculo as Map<String, dynamic>)).toList();
  }

  Future<Veiculo> cadastrar({required String placa, required String modelo, required int kmAtual}) async {
    final resposta = await _dio.post<Map<String, dynamic>>(
      '/veiculos',
      data: {'placa': placa, 'modelo': modelo, 'kmAtual': kmAtual},
    );

    return Veiculo.daApi(resposta.data!);
  }

  Future<Veiculo> atualizar({
    required int id,
    required String placa,
    required String modelo,
    required int kmAtual,
  }) async {
    final resposta = await _dio.put<Map<String, dynamic>>(
      '/veiculos/$id',
      data: {'placa': placa, 'modelo': modelo, 'kmAtual': kmAtual},
    );

    return Veiculo.daApi(resposta.data!);
  }
}
