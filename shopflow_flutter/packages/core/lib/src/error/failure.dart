import 'package:equatable/equatable.dart';

/// Falha de domínio: o lado `Left` de um `Either<Failure, T>`.
///
/// É `sealed` para que a camada de apresentação possa tratar cada caso com
/// `switch` exaustivo, sem depender de detalhes de infraestrutura (Dio, HTTP).
sealed class Failure extends Equatable {
  const Failure(this.message);

  /// Mensagem pronta para exibição ao usuário.
  final String message;

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sem conexão com a internet.']);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'O servidor demorou para responder.']);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Sessão expirada. Faça login novamente.',
  ]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Recurso não encontrado.']);
}

final class ServerFailure extends Failure {
  const ServerFailure({
    String message = 'Erro no servidor. Tente novamente.',
    this.statusCode,
  }) : super(message);

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

final class ParsingFailure extends Failure {
  const ParsingFailure([super.message = 'Resposta inesperada do servidor.']);
}

/// Falha de autenticação com mensagem pronta (ex.: credenciais inválidas).
final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// O usuário desistiu da operação (ex.: fechou o pop-up do Google).
/// A UI normalmente não exibe nada nesse caso.
final class CancelledFailure extends Failure {
  const CancelledFailure([super.message = 'Operação cancelada.']);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Ocorreu um erro inesperado.']);
}
