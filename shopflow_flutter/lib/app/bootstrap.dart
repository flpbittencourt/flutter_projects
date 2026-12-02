import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_core/shopflow_core.dart';

import 'app.dart';
import 'config/firebase_web_config.dart';
import 'di/injector.dart';
import 'modules.dart';
import 'observers/app_bloc_observer.dart';
import 'pages/config_error_app.dart';
import 'router/app_router.dart';
import 'session/session_cubit.dart';
import 'theme/theme_config.dart';
import 'theme/theme_cubit.dart';

/// Inicializa o Firebase com as [FirebaseOptions] do app.
///
/// Abstração para que o [bootstrap] seja testado sem o Firebase real.
abstract interface class FirebaseInitializer {
  Future<void> initialize(FirebaseOptions options);
}

/// Implementação real, com o SDK do Firebase.
class DefaultFirebaseInitializer implements FirebaseInitializer {
  const DefaultFirebaseInitializer();

  @override
  Future<void> initialize(FirebaseOptions options) =>
      Firebase.initializeApp(options: options);
}

/// Ativa o App Check, que prova ao Firebase que as chamadas vêm do app real.
///
/// Abstração para que o [bootstrap] seja testado sem o Firebase real.
abstract interface class AppCheckActivator {
  Future<void> activate({required String siteKey});
}

/// Implementação real: reCAPTCHA Enterprise (Google Cloud Fraud Defense),
/// nível Essentials (gratuito até 10 mil avaliações por mês).
class DefaultAppCheckActivator implements AppCheckActivator {
  const DefaultAppCheckActivator();

  @override
  Future<void> activate({required String siteKey}) => FirebaseAppCheck.instance
      .activate(providerWeb: ReCaptchaEnterpriseProvider(siteKey));
}

/// Inicialização do app: configura a plataforma, o Firebase, a DI e as rotas.
///
/// Os parâmetros existem para os testes; em produção ficam os padrões.
/// Se a configuração faltar ou o Firebase falhar, exibe [ConfigErrorApp]
/// (nunca uma página em branco) e não monta o app.
Future<void> bootstrap({
  FirebaseWebConfig config = const FirebaseWebConfig.fromEnvironment(),
  FirebaseInitializer firebase = const DefaultFirebaseInitializer(),
  AppCheckActivator appCheck = const DefaultAppCheckActivator(),
  Widget Function() appBuilder = createApp,
  void Function(Widget app) run = runApp,
  void Function(String message) log = _log,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final FirebaseOptions options;
  try {
    options = config.toOptions();
  } on MissingFirebaseConfigException catch (error) {
    run(ConfigErrorApp.missingConfig(message: error.message));
    return;
  }

  // Precisa terminar antes de qualquer uso do Firebase (ex.: FirebaseAuth
  // registrado na DI pelo microfrontend de autenticação).
  try {
    await firebase.initialize(options);
  } catch (error) {
    // Só o tipo do erro: a mensagem pode trazer detalhes da configuração.
    log('Falha ao inicializar o Firebase (${error.runtimeType}).');
    run(const ConfigErrorApp.firebaseUnavailable());
    return;
  }

  // Antes de montar o app: as chamadas do login já saem com o token.
  // Uma falha aqui não derruba o app (enquanto a aplicação obrigatória não
  // estiver ativa no console, o Firebase aceita chamadas sem token).
  if (config.hasAppCheck) {
    try {
      await appCheck.activate(siteKey: config.appCheckSiteKey.trim());
    } catch (error) {
      log('Falha ao ativar o App Check (${error.runtimeType}).');
    }
  } else {
    log(
      'App Check desativado: ${FirebaseWebConfig.appCheckSiteKeyName} '
      'não definida.',
    );
  }

  // URLs limpas na web (`/catalogo` em vez de `/#/catalogo`).
  usePathUrlStrategy();
  Bloc.observer = const AppBlocObserver();
  run(appBuilder());
}

void _log(String message) => debugPrint(message);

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
