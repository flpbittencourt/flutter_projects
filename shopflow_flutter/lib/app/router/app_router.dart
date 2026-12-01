import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:shopflow_core/shopflow_core.dart';

import '../pages/not_found_page.dart';
import '../pages/splash_page.dart';
import '../pages/welcome_page.dart';
import '../session/session_cubit.dart';
import '../shell/app_shell.dart';
import 'stream_listenable.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const splash = '/carregando';

  /// Query param da splash com o destino original (ex.: um deep link).
  static const redirectParam = 'destino';
}

/// Monta a navegação declarativa a partir dos módulos registrados.
///
/// * Módulos com `navigation` viram abas de um [StatefulShellRoute]: cada
///   aba é um branch com a própria pilha de navegação, preservada ao
///   alternar entre abas.
/// * Módulos sem `navigation` (ex.: checkout, login) têm as rotas
///   registradas no nível raiz, fora do shell (tela cheia).
///
/// Com [session], toda navegação espera a sessão ser restaurada: enquanto
/// ela é [SessionUnknown], o usuário fica na [SplashPage] e depois segue
/// para o destino original. Com [loginLocation], as rotas ficam protegidas:
/// deslogado → login; logado na tela de login → destino.
GoRouter createRouter(
  List<FeatureModule> modules, {
  SessionCubit? session,
  String? loginLocation,
}) {
  final tabs = [
    for (final module in modules)
      if (module.navigation case final navigation?) (module, navigation),
  ];
  final standalone = modules.where((module) => module.navigation == null);

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: kDebugMode,
    errorBuilder: (_, state) => NotFoundPage(location: state.uri.toString()),
    refreshListenable: session == null
        ? null
        : StreamListenable(session.stream),
    redirect: session == null
        ? null
        : (_, state) => sessionRedirect(
            session.state,
            state.uri,
            loginLocation: loginLocation,
          ),
    routes: [
      if (session != null)
        GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      if (tabs.isEmpty)
        GoRoute(path: AppRoutes.home, builder: (_, _) => const WelcomePage())
      else ...[
        GoRoute(
          path: AppRoutes.home,
          redirect: (_, _) => tabs.first.$2.initialLocation,
        ),
        StatefulShellRoute.indexedStack(
          builder: (_, _, navigationShell) => AppShell(
            navigationShell: navigationShell,
            destinations: [for (final (_, navigation) in tabs) navigation],
          ),
          branches: [
            for (final (module, _) in tabs)
              StatefulShellBranch(routes: module.routes),
          ],
        ),
      ],
      for (final module in standalone) ...module.routes,
    ],
  );
}

/// Regras de redirecionamento por sessão (função pura, fácil de testar).
///
/// 1. Sessão desconhecida → [AppRoutes.splash], guardando o destino.
/// 2. Com [loginLocation] (proteção de rotas ligada) e deslogado → login,
///    guardando o destino.
/// 3. Logado (ou sem proteção) na splash/login → segue para o destino.
///
/// O destino é preservado no query param [AppRoutes.redirectParam], para
/// que deep links e o F5 levem o usuário de volta aonde ele estava.
@visibleForTesting
String? sessionRedirect(
  SessionState session,
  Uri location, {
  String? loginLocation,
}) {
  final path = location.path;
  if (!session.isResolved) {
    return path == AppRoutes.splash
        ? null
        : _withTarget(AppRoutes.splash, location.toString());
  }

  final atSplash = path == AppRoutes.splash;
  final atLogin = loginLocation != null && path == loginLocation;
  final target = atSplash || atLogin
      ? _safeTarget(location, exclude: {AppRoutes.splash, ?loginLocation})
      : location.toString();

  if (loginLocation != null && session is SessionSignedOut) {
    if (atLogin) return null;
    return target == AppRoutes.home
        ? loginLocation
        : _withTarget(loginLocation, target);
  }
  return atSplash || atLogin ? target : null;
}

String _withTarget(String path, String target) => Uri(
  path: path,
  queryParameters: {AppRoutes.redirectParam: target},
).toString();

/// Destino guardado, aceito só se for um caminho interno (evita open
/// redirect) e não for a própria splash/login (evita loop).
String _safeTarget(Uri location, {required Set<String> exclude}) {
  final target = location.queryParameters[AppRoutes.redirectParam];
  if (target == null || !target.startsWith('/') || target.startsWith('//')) {
    return AppRoutes.home;
  }
  return exclude.contains(Uri.parse(target).path) ? AppRoutes.home : target;
}
