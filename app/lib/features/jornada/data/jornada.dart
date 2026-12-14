enum StatusJornada {
  aberta('ABERTA'),
  fechada('FECHADA');

  const StatusJornada(this.valorNaApi);

  final String valorNaApi;

  static StatusJornada daApi(String valor) => values.firstWhere((status) => status.valorNaApi == valor);
}

enum TipoRegistro {
  retirada('RETIRADA', 'Retirada'),
  chegadaCasa('CHEGADA_CASA', 'Chegada em casa'),
  saidaCasa('SAIDA_CASA', 'Saída de casa'),
  chegadaEmpresa('CHEGADA_EMPRESA', 'Chegada na empresa'),
  devolucao('DEVOLUCAO', 'Devolução');

  const TipoRegistro(this.valorNaApi, this.descricao);

  final String valorNaApi;
  final String descricao;

  static TipoRegistro daApi(String valor) => values.firstWhere((tipo) => tipo.valorNaApi == valor);

  bool get exigeFotoELocalizacao => this == chegadaCasa || this == saidaCasa;

  Set<TipoRegistro> get proximosPermitidos => switch (this) {
        retirada => {chegadaCasa, chegadaEmpresa, devolucao},
        chegadaCasa => {saidaCasa},
        saidaCasa => {chegadaCasa, chegadaEmpresa},
        chegadaEmpresa => {devolucao},
        devolucao => {},
      };
}

class Registro {
  const Registro({
    required this.tipo,
    required this.km,
    required this.registradoEm,
    this.latitude,
    this.longitude,
    this.fotoUrl,
  });

  factory Registro.daApi(Map<String, dynamic> json) => Registro(
        tipo: TipoRegistro.daApi(json['tipo'] as String),
        km: json['km'] as int,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        fotoUrl: json['fotoUrl'] as String?,
        registradoEm: DateTime.parse(json['registradoEm'] as String),
      );

  final TipoRegistro tipo;
  final int km;
  final double? latitude;
  final double? longitude;
  final String? fotoUrl;
  final DateTime registradoEm;
}

class Jornada {
  const Jornada({
    required this.id,
    required this.motorista,
    required this.placa,
    required this.modelo,
    required this.objetivo,
    required this.status,
    required this.iniciadaEm,
    required this.registros,
    this.encerradaEm,
    this.ocorrencia,
  });

  factory Jornada.daApi(Map<String, dynamic> json) => Jornada(
        id: json['id'] as int,
        motorista: json['motorista'] as String,
        placa: json['placa'] as String,
        modelo: json['modelo'] as String,
        objetivo: json['objetivo'] as String,
        status: StatusJornada.daApi(json['status'] as String),
        iniciadaEm: DateTime.parse(json['iniciadaEm'] as String),
        encerradaEm: json['encerradaEm'] == null ? null : DateTime.parse(json['encerradaEm'] as String),
        ocorrencia: json['ocorrencia'] as String?,
        registros: (json['registros'] as List)
            .map((registro) => Registro.daApi(registro as Map<String, dynamic>))
            .toList(),
      );

  final int id;
  final String motorista;
  final String placa;
  final String modelo;
  final String objetivo;
  final StatusJornada status;
  final DateTime iniciadaEm;
  final DateTime? encerradaEm;
  final String? ocorrencia;
  final List<Registro> registros;

  Registro get ultimoRegistro => registros.last;

  int get kmAtual => ultimoRegistro.km;

  Set<TipoRegistro> get proximosRegistros => ultimoRegistro.tipo.proximosPermitidos;
}
