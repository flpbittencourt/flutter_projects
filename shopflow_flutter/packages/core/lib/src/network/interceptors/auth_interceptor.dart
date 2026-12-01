import 'package:dio/dio.dart';

import '../auth/auth_tokens.dart';
import '../auth/token_refresher.dart';
import '../auth/token_storage.dart';

/// Anexa o access token às requisições e, ao receber `401`, renova a sessão
/// com o refresh token e refaz a requisição original.
///
/// Por ser um [QueuedInterceptor], os erros são processados um de cada vez:
/// se várias requisições falharem com `401` ao mesmo tempo, só a primeira
/// renova o token; as demais apenas são refeitas com o token novo.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this._dio,
    required this._storage,
    this._refresher,
    this._onSessionExpired,
  });

  /// Use `extra: {AuthInterceptor.skipAuthKey: true}` em rotas públicas
  /// (ex.: login, refresh) para não anexar nem renovar tokens.
  static const skipAuthKey = 'skip_auth';
  static const _retriedKey = 'auth_retried';

  final Dio _dio;
  final TokenStorage _storage;
  final TokenRefresher? _refresher;
  final void Function()? _onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] != true) {
      final tokens = await _storage.read();
      if (tokens != null) {
        options.headers['Authorization'] = _bearer(tokens.accessToken);
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final refresher = _refresher;
    final canRefresh =
        err.response?.statusCode == 401 &&
        refresher != null &&
        request.extra[skipAuthKey] != true &&
        request.extra[_retriedKey] != true;
    if (!canRefresh) return handler.next(err);

    final current = await _storage.read();
    if (current == null) return handler.next(err);

    final AuthTokens tokens;
    try {
      // Se o token enviado já não é o atual, outra requisição da fila já
      // renovou a sessão: basta refazer a chamada.
      final alreadyRefreshed =
          request.headers['Authorization'] != _bearer(current.accessToken);
      tokens = alreadyRefreshed ? current : await refresher.refresh(current);
      if (!alreadyRefreshed) await _storage.save(tokens);
    } on Object {
      await _storage.clear();
      _onSessionExpired?.call();
      return handler.next(err);
    }

    try {
      final response = await _dio.fetch<dynamic>(
        request.copyWith(
          headers: {
            ...request.headers,
            'Authorization': _bearer(tokens.accessToken),
          },
          extra: {...request.extra, _retriedKey: true},
        ),
      );
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  static String _bearer(String token) => 'Bearer $token';
}
