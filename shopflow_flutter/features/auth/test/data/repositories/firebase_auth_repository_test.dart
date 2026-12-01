import 'package:feature_auth/src/data/repositories/firebase_auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopflow_core/shopflow_core.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockCredential extends Mock implements UserCredential {}

void main() {
  late _MockAuth auth;
  late FirebaseAuthRepository repository;

  setUpAll(() => registerFallbackValue(GoogleAuthProvider()));

  setUp(() {
    auth = _MockAuth();
    repository = FirebaseAuthRepository(auth);
  });

  void stubEmailSignIn(Future<UserCredential> Function() answer) => when(
    () => auth.signInWithEmailAndPassword(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) => answer());

  test('login por e-mail com sucesso devolve Right', () async {
    stubEmailSignIn(() async => _MockCredential());

    final result = await repository.signInWithEmail(
      email: 'ana@email.com',
      password: '123456',
    );

    expect(result, const Right<Failure, Unit>(unit));
  });

  test('credencial inválida vira AuthFailure com mensagem pt-BR', () async {
    stubEmailSignIn(
      () => Future.error(FirebaseAuthException(code: 'invalid-credential')),
    );

    final result = await repository.signInWithEmail(
      email: 'ana@email.com',
      password: 'errada',
    );

    expect(
      result,
      const Left<Failure, Unit>(AuthFailure('E-mail ou senha incorretos.')),
    );
  });

  test('fechar o pop-up do Google vira CancelledFailure', () async {
    when(() => auth.signInWithPopup(any()))
        .thenThrow(FirebaseAuthException(code: 'popup-closed-by-user'));

    final result = await repository.signInWithGoogle();

    expect(result, const Left<Failure, Unit>(CancelledFailure()));
  });

  test(
    'redefinição para e-mail sem conta responde sucesso (sem revelar)',
    () async {
      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenThrow(FirebaseAuthException(code: 'user-not-found'));

      expect(
        await repository.sendPasswordReset('ninguem@example.com'),
        const Right<Failure, Unit>(unit),
      );
    },
  );

  test('redefinição com e-mail inválido continua sendo erro', () async {
    when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
        .thenThrow(FirebaseAuthException(code: 'invalid-email'));

    expect(
      await repository.sendPasswordReset('x'),
      const Left<Failure, Unit>(AuthFailure('E-mail inválido.')),
    );
  });

  test('erro desconhecido vira UnexpectedFailure', () async {
    when(auth.signOut).thenThrow(StateError('boom'));

    expect(
      await repository.signOut(),
      const Left<Failure, Unit>(UnexpectedFailure()),
    );
  });

  group('mapFirebaseAuthError', () {
    test('mapeia códigos conhecidos', () {
      expect(mapFirebaseAuthError('user-not-found'), isA<AuthFailure>());
      expect(mapFirebaseAuthError('too-many-requests'), isA<AuthFailure>());
      expect(
        mapFirebaseAuthError('network-request-failed'),
        isA<NetworkFailure>(),
      );
      expect(
        mapFirebaseAuthError('cancelled-popup-request'),
        isA<CancelledFailure>(),
      );
    });

    test('código desconhecido tem mensagem genérica', () {
      expect(
        mapFirebaseAuthError('algo-novo'),
        const AuthFailure('Não foi possível entrar. Tente novamente.'),
      );
    });
  });
}
