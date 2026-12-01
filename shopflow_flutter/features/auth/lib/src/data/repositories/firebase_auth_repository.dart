import 'package:firebase_auth/firebase_auth.dart';
import 'package:shopflow_core/shopflow_core.dart';

import '../../domain/repositories/auth_repository.dart';

/// [AuthRepository] com Firebase Auth.
///
/// Toda exceção do Firebase é traduzida em [Failure] com mensagem em pt-BR;
/// nada vaza para as camadas de domínio e apresentação.
final class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Future<Either<Failure, Unit>> signInWithEmail({
    required String email,
    required String password,
  }) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  /// Na web, o login social usa o pop-up do Google gerenciado pelo Firebase
  /// (requer o provedor Google habilitado no console do Firebase).
  @override
  Future<Either<Failure, Unit>> signInWithGoogle() =>
      _guard(() => _auth.signInWithPopup(GoogleAuthProvider()));

  /// "Conta inexistente" é tratada como sucesso: a tela exibe a mesma
  /// confirmação para qualquer e-mail, sem revelar quais estão cadastrados.
  /// (Com a proteção contra enumeração ligada, o próprio Firebase já faz
  /// isso; o Auth Emulator e projetos antigos devolvem `user-not-found`.)
  @override
  Future<Either<Failure, Unit>> sendPasswordReset(String email) => _guard(
    () => _auth.sendPasswordResetEmail(email: email),
    treatAsSuccess: const {'user-not-found'},
  );

  @override
  Future<Either<Failure, Unit>> signOut() => _guard(_auth.signOut);

  /// Executa [action] traduzindo exceções em [Failure]. Códigos em
  /// [treatAsSuccess] são considerados sucesso.
  Future<Either<Failure, Unit>> _guard(
    Future<Object?> Function() action, {
    Set<String> treatAsSuccess = const {},
  }) async {
    try {
      await action();
      return const Right(unit);
    } on FirebaseAuthException catch (error) {
      if (treatAsSuccess.contains(error.code)) return const Right(unit);
      return Left(mapFirebaseAuthError(error.code));
    } on Object {
      return const Left(UnexpectedFailure());
    }
  }
}

/// Traduz os códigos do Firebase Auth para falhas de domínio.
///
/// Com a proteção contra enumeração de e-mails (padrão em projetos novos),
/// usuário inexistente e senha errada chegam como `invalid-credential`:
/// a mensagem não revela qual dos dois está errado.
Failure mapFirebaseAuthError(String code) => switch (code) {
  'invalid-credential' ||
  'invalid-login-credentials' ||
  'wrong-password' ||
  'user-not-found' => const AuthFailure('E-mail ou senha incorretos.'),
  'invalid-email' => const AuthFailure('E-mail inválido.'),
  'user-disabled' => const AuthFailure('Esta conta foi desativada.'),
  'too-many-requests' => const AuthFailure(
    'Muitas tentativas. Aguarde alguns minutos e tente novamente.',
  ),
  'account-exists-with-different-credential' => const AuthFailure(
    'Este e-mail já está cadastrado com outra forma de login.',
  ),
  'popup-blocked' => const AuthFailure(
    'O navegador bloqueou a janela do Google. Permita pop-ups e tente '
    'novamente.',
  ),
  'operation-not-allowed' => const AuthFailure(
    'Esta forma de login não está habilitada.',
  ),
  'popup-closed-by-user' ||
  'cancelled-popup-request' ||
  'user-cancelled' => const CancelledFailure(),
  'network-request-failed' => const NetworkFailure(),
  _ => const AuthFailure('Não foi possível entrar. Tente novamente.'),
};
