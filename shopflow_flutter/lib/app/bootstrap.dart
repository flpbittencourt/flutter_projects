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
  // As opções vêm de --dart-define-from-file=config/firebase.web.json.
  final FirebaseOptions firebaseOptions;
  try {
    firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  } on StateError catch (error) {
    // Sem configuração, mostra o motivo na tela em vez de uma página branca.
    runApp(_ConfigErrorApp(message: error.message));
    return;
  }
  await Firebase.initializeApp(options: firebaseOptions);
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

/// Tela exibida quando o app foi compilado sem a configuração do Firebase.
class _ConfigErrorApp extends StatelessWidget {
  const _ConfigErrorApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.settings_suggest_outlined, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'O app foi iniciado sem a configuração do Firebase.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  SelectableText(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
