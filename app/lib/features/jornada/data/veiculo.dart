enum StatusVeiculo {
  disponivel('DISPONIVEL'),
  emUso('EM_USO'),
  manutencao('MANUTENCAO');

  const StatusVeiculo(this.valorNaApi);

  final String valorNaApi;

  static StatusVeiculo daApi(String valor) => values.firstWhere((status) => status.valorNaApi == valor);
}

class Veiculo {
  const Veiculo({
    required this.id,
    required this.placa,
    required this.modelo,
    required this.kmAtual,
    required this.status,
  });

  factory Veiculo.daApi(Map<String, dynamic> json) => Veiculo(
        id: json['id'] as int,
        placa: json['placa'] as String,
        modelo: json['modelo'] as String,
        kmAtual: json['kmAtual'] as int,
        status: StatusVeiculo.daApi(json['status'] as String),
      );

  final int id;
  final String placa;
  final String modelo;
  final int kmAtual;
  final StatusVeiculo status;

  bool get estaDisponivel => status == StatusVeiculo.disponivel;
}
