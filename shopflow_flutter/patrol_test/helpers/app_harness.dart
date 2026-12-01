import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:shopflow_core/shopflow_core.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';
import 'package:shopflow_flutter/app/bootstrap.dart';
import 'package:shopflow_flutter/firebase_options.dart';

/// Credenciais do usuário de teste, lidas de `patrol_test/e2e.env.json`
/// (ignorado pelo git) via `--dart-define-from-file`.
abstract final class E2eUser {
  static const email = String.fromEnvironment('E2E_EMAIL');
  static const password = String.fromEnvironment('E2E_PASSWORD');

  /// `true` quando as credenciais não foram fornecidas: os cenários que
  /// dependem do usuário real são pulados.
  static bool get missing => email.isEmpty || password.isEmpty;
}

/// Inicia o app real, garantindo que não há sessão aberta, e espera a tela
/// de login (a proteção de rotas leva o usuário deslogado para lá).
Future<void> startSignedOut(PatrolIntegrationTester $) async {
  await GetIt.instance.reset();
  // Os cenários rodam no mesmo navegador: inicializa o Firebase uma vez só.
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  final app = createApp();
  await GetIt.instance<SignOutService>().signOut();

  await $.pumpWidgetAndSettle(app);
  await LoginScreen.google($).waitUntilVisible();
}

/// Page Object da tela de login: os cenários descrevem a intenção
/// ("preencher e-mail") sem repetir detalhes de widgets.
abstract final class LoginScreen {
  static PatrolFinder google(PatrolIntegrationTester $) =>
      $('Continuar com o Google');

  static PatrolFinder email(PatrolIntegrationTester $) =>
      $(TextFormField).at(0);

  static PatrolFinder password(PatrolIntegrationTester $) =>
      $(TextFormField).at(1);

  static PatrolFinder submit(PatrolIntegrationTester $) =>
      $(DsButton).$('Entrar');

  static PatrolFinder forgotPassword(PatrolIntegrationTester $) =>
      $('Esqueceu sua senha?');

  static Future<void> signIn(
    PatrolIntegrationTester $, {
    required String email,
    required String password,
  }) async {
    await LoginScreen.email($).enterText(email);
    await LoginScreen.password($).enterText(password);
    await submit($).tap();
  }

  /// O valor digitado no campo de senha está oculto?
  static bool passwordObscured(PatrolIntegrationTester $) => $.tester
      .widget<EditableText>(
        find.descendant(
          of: password($).finder,
          matching: find.byType(EditableText),
        ),
      )
      .obscureText;
}
