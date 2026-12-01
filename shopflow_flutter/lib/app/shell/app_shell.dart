import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_core/shopflow_core.dart';

/// Moldura de navegação principal, responsiva para web:
/// `NavigationRail` lateral em telas largas e `NavigationBar` inferior
/// em telas estreitas.
class AppShell extends StatelessWidget {
  const AppShell({
    required this.navigationShell,
    required this.destinations,
    super.key,
  });

  static const wideBreakpoint = 840.0;

  final StatefulNavigationShell navigationShell;
  final List<FeatureNavigation> destinations;

  void _onSelected(int index) => navigationShell.goBranch(
    index,
    // Tocar na aba ativa volta para a raiz dela.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    // NavigationBar/NavigationRail exigem ao menos 2 destinos.
    if (destinations.length < 2) return navigationShell;

    final isWide = MediaQuery.sizeOf(context).width >= wideBreakpoint;
    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelected,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onSelected,
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              selectedIcon: Icon(d.selectedIcon),
              label: d.label,
            ),
        ],
      ),
    );
  }
}
