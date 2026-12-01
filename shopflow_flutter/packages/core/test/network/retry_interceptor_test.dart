import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopflow_core/shopflow_core.dart';

import '../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;
  late Dio dio;

  Dio buildDio(List<FakeReply> replies) {
    adapter = FakeHttpAdapter(replies);
    final client = Dio()..httpClientAdapter = adapter;
    client.interceptors.add(RetryInterceptor(dio: client, delay: (_) async {}));
    return client;
  }

  test('refaz GET após erro 5xx e retorna a resposta de sucesso', () async {
    dio = buildDio([
      (statusCode: 503, body: null),
      (statusCode: null, body: null),
      (statusCode: 200, body: {'ok': true}),
    ]);

    final response = await dio.get<Map<String, dynamic>>('/products');

    expect(response.data, {'ok': true});
    expect(adapter.requests, hasLength(3));
  });

  test('desiste após o número máximo de tentativas', () async {
    dio = buildDio(
      List.filled(4, (statusCode: 500, body: null), growable: true),
    );

    await expectLater(dio.get<void>('/products'), throwsA(isA<DioException>()));
    expect(adapter.requests, hasLength(4)); // 1 original + 3 retries
  });

  test('não refaz métodos não idempotentes (POST)', () async {
    dio = buildDio([(statusCode: 500, body: null)]);

    await expectLater(dio.post<void>('/orders'), throwsA(isA<DioException>()));
    expect(adapter.requests, hasLength(1));
  });

  test('não refaz erros 4xx', () async {
    dio = buildDio([(statusCode: 404, body: null)]);

    await expectLater(dio.get<void>('/x'), throwsA(isA<DioException>()));
    expect(adapter.requests, hasLength(1));
  });
}
