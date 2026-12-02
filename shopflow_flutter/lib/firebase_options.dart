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

  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const _measurementId = String.fromEnvironment(
    'FIREBASE_MEASUREMENT_ID',
  );

  static FirebaseOptions get web {
    const required = {
      'FIREBASE_API_KEY': _apiKey,
      'FIREBASE_APP_ID': _appId,
      'FIREBASE_MESSAGING_SENDER_ID': _messagingSenderId,
      'FIREBASE_PROJECT_ID': _projectId,
    };
    final missing = [
      for (final MapEntry(:key, :value) in required.entries)
        if (value.isEmpty) key,
    ];
    if (missing.isNotEmpty) {
      throw StateError(
        'Configuração do Firebase ausente: ${missing.join(', ')}. '
        'Rode com --dart-define-from-file=config/firebase.web.json '
        '(veja docs/seguranca/chaves-de-api.md).',
      );
    }
    return const FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: _messagingSenderId,
      projectId: _projectId,
      authDomain: _authDomain == '' ? null : _authDomain,
      storageBucket: _storageBucket == '' ? null : _storageBucket,
      measurementId: _measurementId == '' ? null : _measurementId,
    );
  }
}
