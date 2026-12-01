import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopflow_core/shopflow_core.dart';

import '../../domain/usecases/auth_usecases.dart';
import 'login_state.dart';

/// Não é `final` para poder ser mockada nos testes da View.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    required this.signInWithEmailUseCase,
    required this.signInWithGoogleUseCase,
    required this.sendPasswordResetUseCase,
  }) : super(const LoginIdle());

  final SignInWithEmail signInWithEmailUseCase;
  final SignInWithGoogle signInWithGoogleUseCase;
  final SendPasswordReset sendPasswordResetUseCase;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (state.isBusy) return;
    emit(const LoginInProgress(LoginAction.email));
    final result = await signInWithEmailUseCase(
      EmailCredentials(email: email, password: password),
    );
    _emitResult(result, onSuccess: const LoginSucceeded());
  }

  Future<void> signInWithGoogle() async {
    if (state.isBusy) return;
    emit(const LoginInProgress(LoginAction.google));
    final result = await signInWithGoogleUseCase(const NoParams());
    _emitResult(result, onSuccess: const LoginSucceeded());
  }

  Future<void> sendPasswordReset(String email) async {
    if (state.isBusy) return;
    emit(const LoginInProgress(LoginAction.passwordReset));
    final result = await sendPasswordResetUseCase(email);
    _emitResult(result, onSuccess: LoginPasswordResetSent(email.trim()));
  }

  void _emitResult(
    Either<Failure, Unit> result, {
    required LoginState onSuccess,
  }) {
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => switch (failure) {
          // Fechar o pop-up do Google não é erro: só volta ao estado inicial.
          CancelledFailure() => const LoginIdle(),
          _ => LoginFailed(failure.message),
        },
        (_) => onSuccess,
      ),
    );
  }
}
