import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shopflow_core/shopflow_core.dart';

void main() {
  test('registra FirebaseAuth e SignInMethodSource de forma lazy', () {
    final di = GetIt.asNewInstance();
    addTearDown(di.reset);

    const AuthModule().registerDependencies(di);

    // Apenas registrados: nada é instanciado (o Firebase não foi iniciado).
    expect(di.isRegistered<FirebaseAuth>(), isTrue);
    expect(di.isRegistered<SignInMethodSource>(), isTrue);
    expect(di.isRegistered<SignOutService>(), isTrue);
  });

  test('expõe a rota de login', () {
    final paths = const AuthModule().routes.whereType<GoRoute>().map(
      (r) => r.path,
    );
    expect(paths, [AuthRoutes.login]);
  });

  test('não vira aba do shell', () {
    expect(const AuthModule().navigation, isNull);
  });
}
