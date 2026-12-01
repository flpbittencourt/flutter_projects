import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

import 'helpers/app_harness.dart';

/// Cenários E2E do login, no app real contra o Firebase Auth.
///
/// Execute com:
///
/// ```bash
/// patrol test --device chrome -t patrol_test/login_test.dart \
///   --dart-define-from-file=patrol_test/e2e.env.json
/// ```
///
/// | # | Cenário                                   | Usa o usuário real? |
/// |---|-------------------------------------------|---------------------|
/// | 1 | Campos vazios mostram as validações       | não                 |
/// | 2 | E-mail com formato inválido               | não                 |
/// | 3 | Mostrar/ocultar a senha                   | não                 |
/// | 4 | "Esqueceu sua senha?" sem e-mail          | não                 |
/// | 5 | "Esqueceu sua senha?" com e-mail          | não (example.com)   |
/// | 6 | Senha incorreta                           | sim                 |
/// | 7 | Login com sucesso → tema Ametista → Sair  | sim                 |
void main() {
  patrolTest('1. campos vazios mostram as mensagens de validação', ($) async {
    await startSignedOut($);

    await LoginScreen.submit($).tap();

    expect($('Informe seu e-mail.'), findsOneWidget);
    expect($('Informe sua senha.'), findsOneWidget);
    // Continua na tela de login.
    expect(LoginScreen.google($), findsOneWidget);
  });

  patrolTest('2. e-mail com formato inválido é recusado', ($) async {
    await startSignedOut($);

    await LoginScreen.signIn($, email: 'nome-sem-arroba', password: 'x');

    expect($('Informe um e-mail válido.'), findsOneWidget);
    expect(LoginScreen.google($), findsOneWidget);
  });

  patrolTest('3. a senha começa oculta e o ícone alterna a exibição', (
    $,
  ) async {
    await startSignedOut($);
    await LoginScreen.password($).enterText('segredo');

    expect(LoginScreen.passwordObscured($), isTrue);

    await $(find.byTooltip('Mostrar senha')).tap();
    expect(LoginScreen.passwordObscured($), isFalse);

    await $(find.byTooltip('Ocultar senha')).tap();
    expect(LoginScreen.passwordObscured($), isTrue);
  });

  patrolTest('4. "Esqueceu sua senha?" exige o e-mail', ($) async {
    await startSignedOut($);

    await LoginScreen.forgotPassword($).tap();

    expect($('Informe seu e-mail.'), findsOneWidget);
    // Só o e-mail é obrigatório para redefinir a senha.
    expect($('Informe sua senha.'), findsNothing);
  });

  patrolTest('5. "Esqueceu sua senha?" confirma o envio do link', ($) async {
    await startSignedOut($);
    // Domínio reservado (example.com): nenhum e-mail real é enviado. Com a
    // proteção contra enumeração do Firebase, a resposta é a mesma de uma
    // conta existente, e a mensagem não revela se a conta existe.
    await LoginScreen.email($).enterText('ninguem@example.com');

    await LoginScreen.forgotPassword($).tap();

    await $(find.textContaining('enviaremos um link para redefinir a senha'))
        .waitUntilVisible(timeout: const Duration(seconds: 20));
  });

  patrolTest(
    '6. senha incorreta exibe erro e mantém o usuário no login',
    skip: E2eUser.missing,
    ($) async {
      await startSignedOut($);

      await LoginScreen.signIn(
        $,
        email: E2eUser.email,
        password: '${E2eUser.password}-incorreta',
      );

      await $('E-mail ou senha incorretos.')
          .waitUntilVisible(timeout: const Duration(seconds: 20));
      expect(LoginScreen.google($), findsOneWidget);
    },
  );

  patrolTest(
    '7. login com sucesso aplica o tema Ametista e "Sair" volta ao login',
    skip: E2eUser.missing,
    ($) async {
      await startSignedOut($);

      await LoginScreen.signIn(
        $,
        email: E2eUser.email,
        password: E2eUser.password,
      );

      // O redirect leva à home assim que a sessão é aberta.
      await $(find.textContaining('Você entrou com e-mail e senha'))
          .waitUntilVisible(timeout: const Duration(seconds: 20));
      expect(find.textContaining('Tema aplicado: Ametista'), findsOneWidget);

      final context = $.tester.element(find.byType(Scaffold).first);
      expect(
        context.dsColors.brand,
        DsColorTokens.fromBrand(
          DsBrands.ametista,
          Theme.of(context).brightness,
        ).brand,
      );

      await $(DsButton).$('Sair').tap();
      await LoginScreen.google($).waitUntilVisible();
    },
  );
}
