import 'package:flutter/foundation.dart';

abstract final class Ambiente {
  static const _urlDefinidaNoBuild = String.fromEnvironment('URL_DA_API');

  static String get urlDaApi {
    if (_urlDefinidaNoBuild.isNotEmpty) return _urlDefinidaNoBuild;
    if (kIsWeb) return 'http://localhost:8080';

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:8080',
      _ => 'http://localhost:8080',
    };
  }
}