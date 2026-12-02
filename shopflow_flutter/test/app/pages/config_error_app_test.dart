import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_flutter/app/pages/config_error_app.dart';

void main() {
  testWidgets('configuração ausente: título e mensagem visíveis e copiáveis', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ConfigErrorApp.missingConfig(message: 'Falta FIREBASE_API_KEY'),
    );

    expect(
      find.text('O app foi iniciado sem a configuração do Firebase.'),
      findsOneWidget,
    );
    // SelectableText: o desenvolvedor consegue copiar o comando da tela.
    expect(
      find.widgetWithText(SelectableText, 'Falta FIREBASE_API_KEY'),
      findsOneWidget,
    );
  });

  testWidgets('Firebase indisponível: orienta sem detalhes técnicos', (
    tester,
  ) async {
    await tester.pumpWidget(const ConfigErrorApp.firebaseUnavailable());

    expect(
      find.text('Não foi possível conectar ao serviço de login.'),
      findsOneWidget,
    );
    expect(find.textContaining('Tente novamente'), findsOneWidget);
  });

  testWidgets('não depende de DI nem de tema do app', (tester) async {
    // Precisa funcionar justamente quando o resto falhou.
    await tester.pumpWidget(
      const ConfigErrorApp(title: 'Título', message: 'Mensagem'),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Título'), findsOneWidget);
  });

  testWidgets('cabe em telas estreitas sem overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ConfigErrorApp.missingConfig(message: 'x' * 400));

    expect(tester.takeException(), isNull);
  });
}
