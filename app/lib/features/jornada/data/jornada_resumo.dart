import 'jornada.dart';

class JornadaResumo {
  const JornadaResumo({
    required this.id,
    required this.motorista,
    required this.placa,
    required this.modelo,
    required this.objetivo,
    required this.status,
    required this.iniciadaEm,
    required this.kmPercorrido,
    this.encerradaEm,
  });

  factory JornadaResumo.daApi(Map<String, dynamic> json) => JornadaResumo(
    id: json['id'] as int,
    motorista: json['motorista'] as String,
    placa: json['placa'] as String,
    modelo: json['modelo'] as String,
    objetivo: json['objetivo'] as String,
    status: StatusJornada.daApi(json['status'] as String),
    iniciadaEm: DateTime.parse(json['iniciadaEm'] as String),
    encerradaEm: json['encerradaEm'] == null ? null : DateTime.parse(json['encerradaEm'] as String),
    kmPercorrido: json['kmPercorrido'] as int,
  );

  final int id;
  final String motorista;
  final String placa;
  final String modelo;
  final String objetivo;
  final StatusJornada status;
  final DateTime iniciadaEm;
  final DateTime? encerradaEm;
  final int kmPercorrido;

  bool get estaAberta => status == StatusJornada.aberta;

  Duration get duracao => (encerradaEm ?? DateTime.now()).difference(iniciadaEm);
}

class PaginaDeJornadas {
  const PaginaDeJornadas({required this.jornadas, required this.numero, required this.totalDePaginas});

  factory PaginaDeJornadas.daApi(Map<String, dynamic> json) {
    final pagina = json['page'] as Map<String, dynamic>;

    return PaginaDeJornadas(
      jornadas: (json['content'] as List)
          .map((jornada) => JornadaResumo.daApi(jornada as Map<String, dynamic>))
          .toList(),
      numero: pagina['number'] as int,
      totalDePaginas: pagina['totalPages'] as int,
    );
  }

  final List<JornadaResumo> jornadas;
  final int numero;
  final int totalDePaginas;

  bool get temProxima => numero + 1 < totalDePaginas;
}
