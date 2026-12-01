import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_config.dart';
import 'auth/token_refresher.dart';
import 'auth/token_storage.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

/// Monta o cliente HTTP com a cadeia de interceptors padrão:
/// autenticação/refresh → retry → logs (apenas em debug).
abstract final class DioFactory {
  static Dio create({
    required ApiConfig config,
    required TokenStorage tokenStorage,
    TokenRefresher? tokenRefresher,
    void Function()? onSessionExpired,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        contentType: Headers.jsonContentType,
      ),
    );
    dio.interceptors.addAll([
      AuthInterceptor(
        dio: dio,
        storage: tokenStorage,
        refresher: tokenRefresher,
        onSessionExpired: onSessionExpired,
      ),
      RetryInterceptor(dio: dio),
      if (config.enableLogs)
        LogInterceptor(responseBody: false, logPrint: (o) => debugPrint('$o')),
    ]);
    return dio;
  }
}
