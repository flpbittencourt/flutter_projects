import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopflow_core/shopflow_core.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';
import 'package:shopflow_flutter/app/theme/theme_config.dart';
import 'package:shopflow_flutter/app/theme/theme_cubit.dart';

void main() {
  const config = ThemeConfig(
    base: DsBrands.base,
    emailPassword: DsBrands.ametista,
    google: DsBrands.oceano,
  );

  test('padrão do app: X = Ametista (e-mail), Y = Oceano (Google)', () {
    final defaults = ThemeConfig.fromEnvironment();
    expect(defaults.base, DsBrands.base);
    expect(defaults.brandFor(SignInMethod.emailPassword), DsBrands.ametista);
    expect(defaults.brandFor(SignInMethod.google), DsBrands.oceano);
  });

  test('inicia no tema base', () {
    expect(ThemeCubit(config: config).state.brand, DsBrands.base);
  });

  blocTest<ThemeCubit, ThemeState>(
    'aplica o tema X para e-mail/senha e o Y para Google',
    build: () => ThemeCubit(config: config),
    act: (cubit) => cubit
      ..applySignInMethod(SignInMethod.emailPassword)
      ..applySignInMethod(SignInMethod.google)
      ..reset(),
    expect: () => const [
      ThemeState(brand: DsBrands.ametista, method: SignInMethod.emailPassword),
      ThemeState(brand: DsBrands.oceano, method: SignInMethod.google),
      ThemeState(brand: DsBrands.base),
    ],
  );

  // Fechado no tearDown do blocTest.
  // ignore: close_sinks
  final methods = StreamController<SignInMethod?>();
  blocTest<ThemeCubit, ThemeState>(
    'reage ao stream de formas de login da sessão',
    build: () => ThemeCubit(config: config, signInMethods: methods.stream),
    act: (_) => methods.add(SignInMethod.google),
    expect: () => const [
      ThemeState(brand: DsBrands.oceano, method: SignInMethod.google),
    ],
    tearDown: methods.close,
  );

  test('converte providerId do Firebase', () {
    expect(
      SignInMethod.fromFirebaseProviderId('password'),
      SignInMethod.emailPassword,
    );
    expect(
      SignInMethod.fromFirebaseProviderId('google.com'),
      SignInMethod.google,
    );
    expect(SignInMethod.fromFirebaseProviderId('github.com'), isNull);
  });
}
