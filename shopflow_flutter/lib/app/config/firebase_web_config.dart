import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Configuração do Firebase para a web.
///
/// Os valores NÃO ficam no código: em produção vêm de
/// `--dart-define-from-file=config/firebase.web.json` (arquivo local, ignorado
/// pelo git) ou dos secrets do CI. Veja docs/seguranca/chaves-de-api.md.
class FirebaseWebConfig {
  const FirebaseWebConfig({
    this.apiKey = '',
    this.appId = '',
    this.messagingSenderId = '',
    this.projectId = '',
    this.authDomain = '',
    this.storageBucket = '',
    this.measurementId = '',
    this.appCheckSiteKey = '',
  });

  /// Lê os valores das variáveis de compilação (`--dart-define`).
  const FirebaseWebConfig.fromEnvironment()
    : apiKey = const String.fromEnvironment(apiKeyName),
      appId = const String.fromEnvironment(appIdName),
      messagingSenderId = const String.fromEnvironment(messagingSenderIdName),
      projectId = const String.fromEnvironment(projectIdName),
      authDomain = const String.fromEnvironment(authDomainName),
      storageBucket = const String.fromEnvironment(storageBucketName),
      measurementId = const String.fromEnvironment(measurementIdName),
      appCheckSiteKey = const String.fromEnvironment(appCheckSiteKeyName);

  static const apiKeyName = 'FIREBASE_API_KEY';
  static const appIdName = 'FIREBASE_APP_ID';
  static const messagingSenderIdName = 'FIREBASE_MESSAGING_SENDER_ID';
  static const projectIdName = 'FIREBASE_PROJECT_ID';
  static const authDomainName = 'FIREBASE_AUTH_DOMAIN';
  static const storageBucketName = 'FIREBASE_STORAGE_BUCKET';
  static const measurementIdName = 'FIREBASE_MEASUREMENT_ID';

  /// Site key do reCAPTCHA Enterprise (Google Cloud Fraud Defense) usada pelo
  /// App Check. É pública por natureza (vai no JavaScript do site); a secret
  /// key do reCAPTCHA NUNCA entra no app.
  static const appCheckSiteKeyName = 'FIREBASE_APP_CHECK_SITE_KEY';

  /// Sem estes valores o Firebase não inicializa.
  static const requiredKeys = [
    apiKeyName,
    appIdName,
    messagingSenderIdName,
    projectIdName,
  ];

  /// Todas as variáveis aceitas (as de [requiredKeys] e as opcionais).
  static const allKeys = [
    ...requiredKeys,
    authDomainName,
    storageBucketName,
    measurementIdName,
    appCheckSiteKeyName,
  ];

  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String authDomain;
  final String storageBucket;
  final String measurementId;

  /// Vazia: o App Check fica desativado (ex.: emulador, modo estudo).
  final String appCheckSiteKey;

  bool get hasAppCheck => appCheckSiteKey.trim().isNotEmpty;

  /// Variáveis obrigatórias que estão vazias, na ordem de [requiredKeys].
  List<String> get missingKeys => [
    if (apiKey.trim().isEmpty) apiKeyName,
    if (appId.trim().isEmpty) appIdName,
    if (messagingSenderId.trim().isEmpty) messagingSenderIdName,
    if (projectId.trim().isEmpty) projectIdName,
  ];

  bool get isComplete => missingKeys.isEmpty;

  /// Converte para [FirebaseOptions].
  ///
  /// Lança [MissingFirebaseConfigException] se faltar algum valor obrigatório.
  FirebaseOptions toOptions() {
    final missing = missingKeys;
    if (missing.isNotEmpty) throw MissingFirebaseConfigException(missing);
    return FirebaseOptions(
      apiKey: apiKey.trim(),
      appId: appId.trim(),
      messagingSenderId: messagingSenderId.trim(),
      projectId: projectId.trim(),
      authDomain: _optional(authDomain),
      storageBucket: _optional(storageBucket),
      measurementId: _optional(measurementId),
    );
  }

  static String? _optional(String value) =>
      value.trim().isEmpty ? null : value.trim();

  /// Nunca expõe a chave (logs, mensagens de erro, relatórios de falha).
  @override
  String toString() =>
      'FirebaseWebConfig(projectId: $projectId, '
      'apiKey: ${apiKey.isEmpty ? '<vazia>' : '<oculta>'}, '
      'appCheck: ${hasAppCheck ? 'ativo' : 'inativo'}, '
      'missing: $missingKeys)';
}

/// O app foi compilado sem algum valor obrigatório da configuração.
class MissingFirebaseConfigException implements Exception {
  const MissingFirebaseConfigException(this.missingKeys);

  final List<String> missingKeys;

  String get message =>
      'Configuração do Firebase ausente: ${missingKeys.join(', ')}. '
      'Rode com --dart-define-from-file=config/firebase.web.json '
      '(veja docs/seguranca/chaves-de-api.md).';

  @override
  String toString() => 'MissingFirebaseConfigException: $message';
}
