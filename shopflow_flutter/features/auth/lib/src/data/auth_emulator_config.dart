/// Endereço do Firebase Auth Emulator, para testes automatizados.
///
/// Ativado com `--dart-define=AUTH_EMULATOR_HOST=127.0.0.1:9099`. Sem esse
/// valor (uso normal e produção), o app fala com o Firebase real.
final class AuthEmulatorConfig {
  const AuthEmulatorConfig({required this.host, required this.port});

  /// Lê `AUTH_EMULATOR_HOST`; retorna `null` quando não definido.
  static AuthEmulatorConfig? fromEnvironment() =>
      parse(const String.fromEnvironment('AUTH_EMULATOR_HOST'));

  /// Converte `host:porta`. Valor vazio ou inválido → `null` (Firebase real).
  static AuthEmulatorConfig? parse(String value) {
    final separator = value.lastIndexOf(':');
    if (separator <= 0) return null;
    final port = int.tryParse(value.substring(separator + 1));
    if (port == null) return null;
    return AuthEmulatorConfig(host: value.substring(0, separator), port: port);
  }

  final String host;
  final int port;
}
