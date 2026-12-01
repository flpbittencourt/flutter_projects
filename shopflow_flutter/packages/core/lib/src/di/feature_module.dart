import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

/// Contrato que todo microfrontend implementa para se plugar ao app shell.
///
/// O shell não conhece as classes internas de nenhuma feature: ele recebe
/// uma lista de [FeatureModule], registra as dependências de cada um e monta
/// as rotas. Adicionar uma feature = adicionar um módulo (OCP).
abstract class FeatureModule {
  const FeatureModule();

  /// Identificador único do módulo (útil para logs e escopos de DI).
  String get name;

  /// Registra as dependências do módulo no container.
  ///
  /// Ciclo de vida recomendado:
  /// * `registerLazySingleton` → data sources e repositórios (criados no
  ///   primeiro uso, vivem enquanto o app viver);
  /// * `registerFactory` → casos de uso e Cubits/BLoCs (nova instância a
  ///   cada tela; o `BlocProvider` chama `close()` quando a tela é descartada);
  /// * `DependencyScope` → objetos que só devem existir durante um fluxo.
  void registerDependencies(GetIt di);

  /// Rotas expostas pelo módulo.
  List<RouteBase> get routes;

  /// Quando não nulo, o módulo vira uma aba da navegação principal (shell).
  FeatureNavigation? get navigation => null;
}

/// Metadados para exibir o módulo na navegação principal.
final class FeatureNavigation {
  const FeatureNavigation({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.initialLocation,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String initialLocation;
}
