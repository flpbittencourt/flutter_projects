import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_core/shopflow_core.dart';

/// Microfrontend falso para testar o shell sem depender de features reais.
class FakeModule extends FeatureModule {
  FakeModule(this.name, {this.tab = true});

  @override
  final String name;
  final bool tab;
  bool registered = false;

  String get path => '/$name';

  @override
  FeatureNavigation? get navigation => tab
      ? FeatureNavigation(
          label: name,
          icon: Icons.circle_outlined,
          selectedIcon: Icons.circle,
          initialLocation: path,
        )
      : null;

  @override
  void registerDependencies(GetIt di) => registered = true;

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: path,
      builder: (_, _) => Scaffold(body: Text('page:$name')),
      routes: [
        GoRoute(
          path: 'details',
          builder: (_, _) => Scaffold(body: Text('details:$name')),
        ),
      ],
    ),
  ];
}
