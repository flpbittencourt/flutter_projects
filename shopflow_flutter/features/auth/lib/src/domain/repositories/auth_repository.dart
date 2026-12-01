import 'package:shopflow_core/shopflow_core.dart';

/// Contrato de autenticação (camada de domínio, sem Firebase).
abstract interface class AuthRepository {
  Future<Either<Failure, Unit>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> signInWithGoogle();

  Future<Either<Failure, Unit>> sendPasswordReset(String email);

  Future<Either<Failure, Unit>> signOut();
}
