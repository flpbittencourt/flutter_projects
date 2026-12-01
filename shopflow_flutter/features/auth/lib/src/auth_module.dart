import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shopflow_core/shopflow_core.dart';

import 'auth_routes.dart';
import 'auth_sign_out_service.dart';
import 'data/auth_emulator_config.dart';
import 'data/datasources/firebase_sign_in_method_source.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/auth_usecases.dart';
import 'presentation/cubits/login_cubit.dart';
import 'presentation/pages/login_page.dart';

/// Microfrontend de autenticação.
///
/// Publica para o app shell:
/// * [SignInMethodSource]: forma de login da sessão (tema e redirects);
/// * [SignOutService]: botão "Sair";
/// * a rota [AuthRoutes.login], fora do shell (tela cheia).
final class AuthModule extends FeatureModule {
  const AuthModule();

  @override
  String get name => 'auth';

  @override
  void registerDependencies(GetIt di) {
    di
      // Infraestrutura (lazy: criada depois do Firebase.initializeApp).
      ..registerLazySingleton<FirebaseAuth>(_createFirebaseAuth)
      ..registerLazySingleton<SignInMethodSource>(
        () => FirebaseSignInMethodSource(di<FirebaseAuth>()),
      )
      ..registerLazySingleton<AuthRepository>(
        () => FirebaseAuthRepository(di<FirebaseAuth>()),
      )
      // Casos de uso
      ..registerFactory(() => SignInWithEmail(di()))
      ..registerFactory(() => SignInWithGoogle(di()))
      ..registerFactory(() => SendPasswordReset(di()))
      ..registerFactory(() => SignOut(di()))
      ..registerLazySingleton<SignOutService>(() => AuthSignOutService(di()))
      // Apresentação
      ..registerFactory(
        () => LoginCubit(
          signInWithEmailUseCase: di(),
          signInWithGoogleUseCase: di(),
          sendPasswordResetUseCase: di(),
        ),
      );
  }

  /// Em testes E2E com `AUTH_EMULATOR_HOST`, conecta ao Auth Emulator
  /// local antes de qualquer outra chamada ao Firebase Auth.
  static FirebaseAuth _createFirebaseAuth() {
    final auth = FirebaseAuth.instance;
    if (AuthEmulatorConfig.fromEnvironment() case final emulator?) {
      unawaited(auth.useAuthEmulator(emulator.host, emulator.port));
    }
    return auth;
  }

  @override
  List<RouteBase> get routes => [
    GoRoute(path: AuthRoutes.login, builder: (_, _) => const LoginPage()),
  ];
}
