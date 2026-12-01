import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import 'helpers/app_harness.dart';

/// Teste E2E: roda o app real no navegador.
/// Execute com: `patrol test --device chrome`
void main() {
  patrolTest('deslogado, abre o app na tela de login', ($) async {
    // Passa pela splash até o Firebase restaurar a sessão e, deslogado,
    // a proteção de rotas leva à tela de login.
    await startSignedOut($);

    expect(LoginScreen.forgotPassword($), findsOneWidget);
  });
}
