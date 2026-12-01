import 'dart:math' as math;

import 'package:dio/dio.dart';

/// Refaz requisições idempotentes que falharam por instabilidade
/// (timeout, queda de conexão ou erro 5xx), com backoff exponencial.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this._dio,
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 300),
    Future<void> Function(Duration duration)? delay,
  }) : _delay = delay ?? Future<void>.delayed;

  static const attemptKey = 'retry_attempt';
  static const _idempotentMethods = {'GET', 'HEAD', 'OPTIONS', 'PUT', 'DELETE'};

  final Dio _dio;
  final int maxRetries;
  final Duration baseDelay;
  final Future<void> Function(Duration duration) _delay;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = options.extra[attemptKey] as int? ?? 0;
    if (attempt >= maxRetries || !_shouldRetry(err)) return handler.next(err);

    await _delay(baseDelay * math.pow(2, attempt));
    try {
      final response = await _dio.fetch<dynamic>(
        options.copyWith(extra: {...options.extra, attemptKey: attempt + 1}),
      );
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _shouldRetry(DioException error) {
    final method = error.requestOptions.method.toUpperCase();
    if (!_idempotentMethods.contains(method)) return false;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => (error.response?.statusCode ?? 0) >= 500,
      _ => false,
    };
  }
}
