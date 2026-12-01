import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_core/shopflow_core.dart';

import '../firebase_options.dart';
import 'app.dart';
import 'di/injector.dart';
import 'modules.dart';
import 'observers/app_bloc_observer.dart';
import 'router/app_router.dart';
import 'session/session_cubit.dart';
import 'theme/theme_config.dart';
import 'theme/theme_cubit.dart';

/// Inicialização do app: configura a plataforma, o Firebase, a DI e as rotas.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Precisa terminar antes de qualquer uso do Firebase (ex.: FirebaseAuth
  // registrado na DI pelo futuro microfrontend de autenticação).
  // `firebase_options.dart` é gerado por `flutterfire configure`.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // URLs limpas na web (`/catalogo` em vez de `/#/catalogo`).
  usePathUrlStrategy();
  Bloc.observer = const AppBlocObserver();
  runApp(createApp());
}

/// Monta a árvore do app. Separado de [bootstrap] para ser reutilizado
/// em testes de integração (patrol) com um container e módulos próprios.
Widget createApp({
  GetIt? di,
  List<FeatureModule> modules = appModules,
  ApiConfig? apiConfig,
  ThemeConfig? themeConfig,
}) {
  final container = di ?? GetIt.instance;
  configureDependencies(
    container,
    modules: modules,
    apiConfig: apiConfig ?? ApiConfig.fromEnvironment(),
  );
  // A sessão vem da feature de auth (SignInMethodSource). Sem ela, o app
  // já nasce deslogado, no tema base e sem splash.
  final hasAuth = container.isRegistered<SignInMethodSource>();
  final sessionCubit = SessionCubit(
    source: hasAuth ? container<SignInMethodSource>() : null,
  );
  // O tema é derivado da sessão: só a COR muda entre as formas de login.
  final themeCubit = ThemeCubit(
    config: themeConfig ?? ThemeConfig.fromEnvironment(),
    signInMethods: sessionCubit.stream.map((state) => state.method),
  )..applySignInMethod(sessionCubit.state.method);
  return ShopFlowApp(
    router: createRouter(
      modules,
      session: sessionCubit,
      // Proteção de rotas só quando a feature de auth está plugada.
      loginLocation: hasAuth ? AuthRoutes.login : null,
    ),
    themeCubit: themeCubit,
  );
}
