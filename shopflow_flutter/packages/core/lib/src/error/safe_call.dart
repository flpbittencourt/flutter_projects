import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import 'failure.dart';

/// Executa [action] e converte exceções de infraestrutura em [Failure].
///
/// Usado pelos repositórios da camada Data para que nenhuma exceção vaze
/// para Domain/Presentation: todo resultado vira `Either<Failure, T>`.
Future<Either<Failure, T>> safeCall<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on DioException catch (error) {
    return Left(mapDioException(error));
  } on FormatException {
    return const Left(ParsingFailure());
  } on TypeError {
    // Casts inválidos durante a desserialização de JSON.
    return const Left(ParsingFailure());
  } on Object {
    return const Left(UnexpectedFailure());
  }
}

/// Traduz um [DioException] para a [Failure] de domínio correspondente.
Failure mapDioException(DioException error) => switch (error.type) {
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout ||
  DioExceptionType.transformTimeout => const TimeoutFailure(),
  DioExceptionType.connectionError => const NetworkFailure(),
  DioExceptionType.badResponse => _fromStatusCode(error.response?.statusCode),
  DioExceptionType.cancel => const UnexpectedFailure('Requisição cancelada.'),
  DioExceptionType.badCertificate ||
  DioExceptionType.unknown => const UnexpectedFailure(),
};

Failure _fromStatusCode(int? statusCode) => switch (statusCode) {
  401 || 403 => const UnauthorizedFailure(),
  404 => const NotFoundFailure(),
  _ => ServerFailure(statusCode: statusCode),
};
