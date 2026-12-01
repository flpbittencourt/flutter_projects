import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_flutter/app/app.dart';
import 'package:shopflow_flutter/app/pages/not_found_page.dart';
import 'package:shopflow_flutter/app/pages/welcome_page.dart';
import 'package:shopflow_flutter/app/router/app_router.dart';
import 'package:shopflow_flutter/app/theme/theme_config.dart';
import 'package:shopflow_flutter/app/theme/theme_cubit.dart';

import '../helpers/fake_module.dart';

void main() {
  Future<GoRouter> pumpRouter(
    WidgetTester tester,
    List<FakeModule> modules,
  ) async {
    final router = createRouter(modules);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ShopFlowApp(router: router, themeCubit: _themeCubit()),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('sem módulos, exibe a página de boas-vindas', (tester) async {
    await pumpRouter(tester, []);

    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('redireciona "/" para a primeira aba', (tester) async {
    await pumpRouter(tester, [FakeModule('a'), FakeModule('b')]);

    expect(find.text('page:a'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('preserva a pilha de cada aba ao alternar (shell route)', (
    tester,
  ) async {
    final router = await pumpRouter(tester, [FakeModule('a'), FakeModule('b')]);

    router.go('/a/details'); // rota aninhada
    await tester.pumpAndSettle();
    await tester.tap(find.text('b'));
    await tester.pumpAndSettle();
    expect(find.text('page:b'), findsOneWidget);

    await tester.tap(find.text('a'));
    await tester.pumpAndSettle();
    expect(find.text('details:a'), findsOneWidget);
  });

  testWidgets('módulos sem navegação ficam fora do shell', (tester) async {
    final router = await pumpRouter(tester, [
      FakeModule('a'),
      FakeModule('b'),
      FakeModule('checkout', tab: false),
    ]);

    router.go('/checkout');
    await tester.pumpAndSettle();

    expect(find.text('page:checkout'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('rota desconhecida exibe NotFoundPage', (tester) async {
    final router = await pumpRouter(tester, [FakeModule('a')]);

    router.go('/nao-existe');
    await tester.pumpAndSettle();

    expect(find.byType(NotFoundPage), findsOneWidget);
  });

  testWidgets('usa NavigationRail em telas largas', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpRouter(tester, [FakeModule('a'), FakeModule('b')]);

    expect(find.byType(NavigationRail), findsOneWidget);
  });
}

ThemeCubit _themeCubit() => ThemeCubit(config: ThemeConfig.fromEnvironment());
