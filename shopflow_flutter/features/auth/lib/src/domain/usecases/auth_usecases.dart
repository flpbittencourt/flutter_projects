import 'package:shopflow_core/shopflow_core.dart';

import '../repositories/auth_repository.dart';

/// Credenciais de login por e-mail e senha.
final class EmailCredentials extends Equatable {
  const EmailCredentials({required this.email, required this.password});

  final String email;
  final String password;

  // A senha fica fora do `props` para não aparecer em logs (toString).
  @override
  List<Object?> get props => [email];
}

class SignInWithEmail implements UseCase<Unit, EmailCredentials> {
  SignInWithEmail(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(EmailCredentials params) => _repository
      .signInWithEmail(email: params.email.trim(), password: params.password);
}

class SignInWithGoogle implements UseCase<Unit, NoParams> {
  SignInWithGoogle(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.signInWithGoogle();
}

class SendPasswordReset implements UseCase<Unit, String> {
  SendPasswordReset(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String email) =>
      _repository.sendPasswordReset(email.trim());
}

class SignOut implements UseCase<Unit, NoParams> {
  SignOut(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.signOut();
}
