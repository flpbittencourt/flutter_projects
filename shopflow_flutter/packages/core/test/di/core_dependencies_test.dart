import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopflow_core/shopflow_core.dart';

class _FakeTokenStorage implements TokenStorage {
  @override
  Future<AuthTokens?> read() async => const AuthTokens(accessToken: 'fake');

  @override
  Future<void> save(AuthTokens tokens) async {}

  @override
  Future<void> clear() async {}
}

void main() {
  const config = ApiConfig(baseUrl: 'https://api.test');
  late GetIt di;

  setUp(() => di = GetIt.asNewInstance());
  tearDown(() => di.reset());

  test('usa InMemoryTokenStorage quando nenhum storage é injetado', () {
    registerCoreDependencies(di, config: config);

    expect(di<TokenStorage>(), isA<InMemoryTokenStorage>());
  });

  test('usa o TokenStorage injetado (ex.: implementação do Firebase)', () {
    final storage = _FakeTokenStorage();

    registerCoreDependencies(di, config: config, tokenStorage: storage);

    expect(di<TokenStorage>(), same(storage));
  });
}
