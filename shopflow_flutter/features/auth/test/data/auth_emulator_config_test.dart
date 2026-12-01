import 'package:feature_auth/src/data/auth_emulator_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converte host:porta', () {
    final config = AuthEmulatorConfig.parse('127.0.0.1:9099');
    expect(config?.host, '127.0.0.1');
    expect(config?.port, 9099);
  });

  test('vazio ou inválido usa o Firebase real (null)', () {
    expect(AuthEmulatorConfig.parse(''), isNull);
    expect(AuthEmulatorConfig.parse('localhost'), isNull);
    expect(AuthEmulatorConfig.parse('localhost:porta'), isNull);
    expect(AuthEmulatorConfig.parse(':9099'), isNull);
  });

  test('sem dart-define, não há emulador', () {
    expect(AuthEmulatorConfig.fromEnvironment(), isNull);
  });
}
