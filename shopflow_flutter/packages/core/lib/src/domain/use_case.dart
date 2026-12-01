import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failure.dart';

/// Contrato de caso de uso (Clean Architecture).
///
/// Cada caso de uso tem uma única responsabilidade (SRP) e é invocado como
/// uma função: `await getProducts(params)`.
abstract interface class UseCase<R, Params> {
  Future<Either<Failure, R>> call(Params params);
}

/// Parâmetro vazio para casos de uso que não recebem entrada.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const [];
}
