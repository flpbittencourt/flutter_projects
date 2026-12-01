import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopflow_core/shopflow_core.dart';
import 'package:shopflow_flutter/app/di/injector.dart';

import '../helpers/fake_module.dart';

void main() {
  late GetIt di;

  setUp(() => di = GetIt.asNewInstance());
  tearDown(() => di.reset());

  test('registra o core e as dependências de cada módulo', () {
    final modules = [FakeModule('a'), FakeModule('b')];

    configureDependencies(
      di,
      modules: modules,
      apiConfig: const ApiConfig(baseUrl: 'https://api.test'),
    );

    expect(modules.every((m) => m.registered), isTrue);
    expect(di<Dio>().options.baseUrl, 'https://api.test');
    expect(di<TokenStorage>(), isA<InMemoryTokenStorage>());
  });

  test('Dio é lazy singleton: mesma instância a cada resolução', () {
    configureDependencies(
      di,
      modules: const [],
      apiConfig: const ApiConfig(baseUrl: 'https://api.test'),
    );

    expect(di<Dio>(), same(di<Dio>()));
  });
}
