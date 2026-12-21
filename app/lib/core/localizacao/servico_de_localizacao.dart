import 'package:geolocator/geolocator.dart';

class Localizacao {
  const Localizacao({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class LocalizacaoIndisponivel implements Exception {
  const LocalizacaoIndisponivel(this.mensagem);

  final String mensagem;
}

class ServicoDeLocalizacao {
  Future<Localizacao> obterAtual() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocalizacaoIndisponivel('Localização do aparelho desligada');
    }

    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }

    if (permissao == LocationPermission.denied || permissao == LocationPermission.deniedForever) {
      throw const LocalizacaoIndisponivel('Acesso à localização negado');
    }

    try {
      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      return Localizacao(latitude: posicao.latitude, longitude: posicao.longitude);
    } on Exception {
      throw const LocalizacaoIndisponivel('Não foi possível obter a localização');
    }
  }
}
