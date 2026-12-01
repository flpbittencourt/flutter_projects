import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../network/api_config.dart';
import '../network/auth/token_refresher.dart';
import '../network/auth/token_storage.dart';
import '../network/dio_factory.dart';

/// Registra as dependências de infraestrutura compartilhadas por todos os
/// microfrontends. Tudo é lazy: nada é instanciado antes do primeiro uso.
///
/// As abstrações de autenticação são injetáveis para que o core não conheça
/// o provedor de identidade (DIP):
/// * [tokenStorage]: de onde o `AuthInterceptor` lê o token. Quando omitido,
///   usa [InMemoryTokenStorage] (nenhum token é anexado até alguém salvar um).
/// * [tokenRefresher]: como renovar a sessão em `401`. Quando omitido, o
///   interceptor não tenta renovar.
/// * [onSessionExpired]: chamado quando a renovação falha.
void registerCoreDependencies(
  GetIt di, {
  required ApiConfig config,
  TokenStorage? tokenStorage,
  TokenRefresher? tokenRefresher,
  void Function()? onSessionExpired,
}) {
  di
    ..registerSingleton<ApiConfig>(config)
    ..registerLazySingleton<TokenStorage>(
      () => tokenStorage ?? InMemoryTokenStorage(),
    )
    ..registerLazySingleton<Dio>(
      () => DioFactory.create(
        config: di<ApiConfig>(),
        tokenStorage: di<TokenStorage>(),
        tokenRefresher: tokenRefresher,
        onSessionExpired: onSessionExpired,
      ),
      // Libera as conexões abertas quando o container for resetado.
      dispose: (dio) => dio.close(force: true),
    );
}
