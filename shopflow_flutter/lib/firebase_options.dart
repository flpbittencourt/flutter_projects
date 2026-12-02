// ATENÇÃO: este arquivo NÃO contém chaves e não deve conter.
//
// Os valores do Firebase são injetados no build com
// `--dart-define-from-file=config/firebase.web.json` (arquivo local, ignorado
// pelo git; modelo em config/firebase.web.example.json). No CI eles vêm dos
// secrets do repositório. Veja docs/seguranca/chaves-de-api.md.
//
// NÃO rode `flutterfire configure` sobre este arquivo: ele seria reescrito com
// as chaves em texto puro. Se rodar, copie os valores para o
// config/firebase.web.json e restaure este arquivo (`git restore`).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

import 'app/config/firebase_web_config.dart';

/// [FirebaseOptions] do app, lidas de variáveis de compilação.
abstract final class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb) {
      throw UnsupportedError(
        'O ShopFlow só tem configuração do Firebase para a web.',
      );
    }
    return web;
  }

  /// Lança [MissingFirebaseConfigException] se faltar algum valor.
  static FirebaseOptions get web =>
      const FirebaseWebConfig.fromEnvironment().toOptions();
}
