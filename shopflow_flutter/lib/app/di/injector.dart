import 'package:get_it/get_it.dart';
import 'package:shopflow_core/shopflow_core.dart';

/// Composition root: o ÚNICO lugar que conhece todos os módulos.
///
/// Ordem: primeiro a infraestrutura do core (Dio, TokenStorage...), depois
/// cada microfrontend, que pode depender do que o core registrou.
///
/// [tokenStorage], [tokenRefresher] e [onSessionExpired] permitem plugar o
/// provedor de identidade (ex.: implementações baseadas no Firebase,
/// fornecidas pela futura `features/auth`) sem que o core o conheça.
void configureDependencies(
  GetIt di, {
  required List<FeatureModule> modules,
  required ApiConfig apiConfig,
  TokenStorage? tokenStorage,
  TokenRefresher? tokenRefresher,
  void Function()? onSessionExpired,
}) {
  registerCoreDependencies(
    di,
    config: apiConfig,
    tokenStorage: tokenStorage,
    tokenRefresher: tokenRefresher,
    onSessionExpired: onSessionExpired,
  );
  for (final module in modules) {
    module.registerDependencies(di);
  }
}
