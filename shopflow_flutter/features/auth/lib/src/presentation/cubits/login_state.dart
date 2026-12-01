import 'package:shopflow_core/shopflow_core.dart';

/// Qual ação da tela está em andamento (para o spinner no botão certo).
enum LoginAction { email, google, passwordReset }

sealed class LoginState extends Equatable {
  const LoginState();

  bool get isBusy => this is LoginInProgress || this is LoginSucceeded;

  @override
  List<Object?> get props => [];
}

final class LoginIdle extends LoginState {
  const LoginIdle();
}

final class LoginInProgress extends LoginState {
  const LoginInProgress(this.action);

  final LoginAction action;

  @override
  List<Object?> get props => [action];
}

/// Login concluído. A navegação é feita pelo redirect do router, que reage
/// à sessão; a tela só mantém os botões desabilitados até sair.
final class LoginSucceeded extends LoginState {
  const LoginSucceeded();
}

final class LoginFailed extends LoginState {
  const LoginFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class LoginPasswordResetSent extends LoginState {
  const LoginPasswordResetSent(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}
