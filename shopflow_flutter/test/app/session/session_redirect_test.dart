import 'package:flutter_test/flutter_test.dart';
import 'package:shopflow_core/shopflow_core.dart';
import 'package:shopflow_flutter/app/app.dart';
import 'package:shopflow_flutter/app/pages/splash_page.dart';
import 'package:shopflow_flutter/app/pages/welcome_page.dart';
import 'package:shopflow_flutter/app/router/app_router.dart';
import 'package:shopflow_flutter/app/session/session_cubit.dart';
import 'package:shopflow_flutter/app/theme/theme_config.dart';
import 'package:shopflow_flutter/app/theme/theme_cubit.dart';

import '../../helpers/fake_module.dart';
import '../../helpers/fake_sign_in_method_source.dart';

void main() {
  group('sessionRedirect', () {
    const unknown = SessionUnknown();
    const resolved = SessionSignedOut();

    test('sessão desconhecida leva à splash guardando o destino', () {
      expect(
        sessionRedirect(unknown, Uri.parse('/a/details?x=1')),
        '/carregando?destino=%2Fa%2Fdetails%3Fx%3D1',
      );
    });

    test('na splash, aguarda enquanto a sessão é desconhecida', () {
      expect(sessionRedirect(unknown, Uri.parse('/carregando')), isNull);
    });

    test('sessão resolvida sai da splash para o destino original', () {
      expect(
        sessionRedirect(resolved, Uri.parse('/carregando?destino=%2Fa')),
        '/a',
      );
    });

    test('sem destino (ou destino externo) vai para a home', () {
      expect(sessionRedirect(resolved, Uri.parse('/carregando')), '/');
      expect(
        sessionRedirect(
          resolved,
          Uri.parse('/carregando?destino=https%3A%2F%2Fmal.com'),
        ),
        '/',
      );
      expect(
        sessionRedirect(
          resolved,
          Uri.parse('/carregando?destino=%2F%2Fmal.com'),
        ),
        '/',
      );
    });

    test('sessão resolvida fora da splash não redireciona', () {
      expect(sessionRedirect(resolved, Uri.parse('/a')), isNull);
    });
  });

  group('sessionRedirect com proteção de rotas', () {
    const login = '/entrar';
    const signedOut = SessionSignedOut();
    const signedIn = SessionSignedIn(SignInMethod.google);

    String? redirect(SessionState s, String location) =>
        sessionRedirect(s, Uri.parse(location), loginLocation: login);

    test('deslogado em rota interna vai ao login guardando o destino', () {
      expect(redirect(signedOut, '/a'), '/entrar?destino=%2Fa');
      expect(redirect(signedOut, '/'), '/entrar');
    });

    test('deslogado na splash vai ao login mantendo o destino', () {
      expect(
        redirect(signedOut, '/carregando?destino=%2Fa'),
        '/entrar?destino=%2Fa',
      );
    });

    test('deslogado no login permanece', () {
      expect(redirect(signedOut, '/entrar?destino=%2Fa'), isNull);
    });

    test('logado no login segue para o destino ou home', () {
      expect(redirect(signedIn, '/entrar?destino=%2Fa'), '/a');
      expect(redirect(signedIn, '/entrar'), '/');
    });

    test('destino apontando para o próprio login vira home (sem loop)', () {
      expect(redirect(signedIn, '/entrar?destino=%2Fentrar'), '/');
    });

    test('logado em rota interna não redireciona', () {
      expect(redirect(signedIn, '/a'), isNull);
    });
  });

  testWidgets('mostra a splash até a sessão ser restaurada', (tester) async {
    final source = FakeSignInMethodSource();
    addTearDown(source.close);
    final session = SessionCubit(source: source);
    final router = createRouter(const [], session: session);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ShopFlowApp(
        router: router,
        themeCubit: ThemeCubit(config: ThemeConfig.fromEnvironment()),
      ),
    );
    await tester.pump();
    expect(find.byType(SplashPage), findsOneWidget);

    source.emit(SignInMethod.google);
    await tester.pumpAndSettle();

    expect(find.byType(SplashPage), findsNothing);
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('preserva o deep link aberto durante a splash', (tester) async {
    final source = FakeSignInMethodSource();
    addTearDown(source.close);
    final session = SessionCubit(source: source);
    final module = FakeModule('a');
    final router = createRouter([module], session: session);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ShopFlowApp(
        router: router,
        themeCubit: ThemeCubit(config: ThemeConfig.fromEnvironment()),
      ),
    );
    router.go('/a/details');
    await tester.pump();
    expect(find.byType(SplashPage), findsOneWidget);

    source.emit(null);
    await tester.pumpAndSettle();

    expect(find.text('details:a'), findsOneWidget);
  });
}
