import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopflow_core/shopflow_core.dart';

import '../helpers/fake_http_adapter.dart';

class _MockTokenRefresher extends Mock implements TokenRefresher {}

void main() {
  const oldTokens = AuthTokens(accessToken: 'old', refreshToken: 'r1');
  const newTokens = AuthTokens(accessToken: 'new', refreshToken: 'r2');

  late FakeHttpAdapter adapter;
  late InMemoryTokenStorage storage;
  late _MockTokenRefresher refresher;
  late bool sessionExpired;

  Dio buildDio(List<FakeReply> replies) {
    adapter = FakeHttpAdapter(replies);
    final dio = Dio()..httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        storage: storage,
        refresher: refresher,
        onSessionExpired: () => sessionExpired = true,
      ),
    );
    return dio;
  }

  setUpAll(() => registerFallbackValue(oldTokens));

  setUp(() async {
    storage = InMemoryTokenStorage();
    await storage.save(oldTokens);
    refresher = _MockTokenRefresher();
    sessionExpired = false;
  });

  test('anexa o header Authorization com o access token', () async {
    final dio = buildDio([(statusCode: 200, body: {})]);

    await dio.get<void>('/me');

    expect(adapter.requests.single.headers['Authorization'], 'Bearer old');
  });

  test('não anexa token em rotas marcadas com skipAuthKey', () async {
    final dio = buildDio([(statusCode: 200, body: {})]);

    await dio.get<void>(
      '/auth/login',
      options: Options(extra: {AuthInterceptor.skipAuthKey: true}),
    );

    expect(adapter.requests.single.headers, isNot(contains('Authorization')));
  });

  test('em 401 renova o token, salva e refaz a requisição', () async {
    when(() => refresher.refresh(oldTokens)).thenAnswer((_) async => newTokens);
    final dio = buildDio([
      (statusCode: 401, body: null),
      (statusCode: 200, body: {'name': 'Ana'}),
    ]);

    final response = await dio.get<Map<String, dynamic>>('/me');

    expect(response.data, {'name': 'Ana'});
    expect(adapter.requests.last.headers['Authorization'], 'Bearer new');
    expect(await storage.read(), newTokens);
    verify(() => refresher.refresh(oldTokens)).called(1);
  });

  test('renova mesmo sem refresh token (provedores como o Firebase)', () async {
    const firebaseTokens = AuthTokens(accessToken: 'id-token');
    await storage.save(firebaseTokens);
    when(() => refresher.refresh(firebaseTokens))
        .thenAnswer((_) async => const AuthTokens(accessToken: 'id-token-2'));
    final dio = buildDio([
      (statusCode: 401, body: null),
      (statusCode: 200, body: {}),
    ]);

    await dio.get<void>('/me');

    expect(adapter.requests.last.headers['Authorization'], 'Bearer id-token-2');
  });

  test('quando o refresh falha, limpa a sessão e propaga o 401', () async {
    when(() => refresher.refresh(any())).thenThrow(Exception('expired'));
    final dio = buildDio([(statusCode: 401, body: null)]);

    await expectLater(
      dio.get<void>('/me'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    expect(await storage.read(), isNull);
    expect(sessionExpired, isTrue);
  });
}
