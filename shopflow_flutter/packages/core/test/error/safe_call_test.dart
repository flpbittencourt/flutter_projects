import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopflow_core/shopflow_core.dart';

DioException _dioError(DioExceptionType type, {int? statusCode}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type,
    response: statusCode == null
        ? null
        : Response<void>(requestOptions: options, statusCode: statusCode),
  );
}

void main() {
  group('safeCall', () {
    test('retorna Right com o valor em caso de sucesso', () async {
      final result = await safeCall(() async => 42);
      expect(result, const Right<Failure, int>(42));
    });

    test('converte FormatException em ParsingFailure', () async {
      final result = await safeCall<int>(
        () async => throw const FormatException(),
      );
      expect(result, const Left<Failure, int>(ParsingFailure()));
    });

    test('converte exceções desconhecidas em UnexpectedFailure', () async {
      final result = await safeCall<int>(() async => throw StateError('x'));
      expect(result, const Left<Failure, int>(UnexpectedFailure()));
    });
  });

  group('mapDioException', () {
    final cases = <DioException, Failure>{
      _dioError(DioExceptionType.connectionTimeout): const TimeoutFailure(),
      _dioError(DioExceptionType.connectionError): const NetworkFailure(),
      _dioError(DioExceptionType.badResponse, statusCode: 401):
          const UnauthorizedFailure(),
      _dioError(DioExceptionType.badResponse, statusCode: 404):
          const NotFoundFailure(),
      _dioError(DioExceptionType.badResponse, statusCode: 500):
          const ServerFailure(statusCode: 500),
    };

    cases.forEach((error, expected) {
      test('${error.type.name} ${error.response?.statusCode ?? ''} '
          '→ ${expected.runtimeType}', () {
        expect(mapDioException(error), expected);
      });
    });
  });
}
