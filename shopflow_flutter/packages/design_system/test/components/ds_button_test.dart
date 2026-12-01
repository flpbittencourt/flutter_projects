import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: DsTheme.light(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('DsButton', () {
    testWidgets('dispara onPressed ao ser tocado', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(DsButton(label: 'Comprar', onPressed: () => taps++)),
      );

      await tester.tap(find.text('Comprar'));

      expect(taps, 1);
    });

    testWidgets('mapeia cada variante para o botão Material correto', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              DsButton(label: 'a', onPressed: () {}),
              DsButton(
                label: 'b',
                onPressed: () {},
                variant: DsButtonVariant.secondary,
              ),
              DsButton(
                label: 'c',
                onPressed: () {},
                variant: DsButtonVariant.text,
              ),
            ],
          ),
        ),
      );

      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('em loading exibe progresso e fica desabilitado', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          DsButton(label: 'Pagar', isLoading: true, onPressed: () => taps++),
        ),
      );

      await tester.tap(find.text('Pagar'));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(taps, 0);
    });
  });

  group('DsFeedbackView', () {
    testWidgets('error exibe a mensagem e aciona o retry', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        _wrap(
          DsFeedbackView.error(message: 'Falhou', onRetry: () => retries++),
        ),
      );

      expect(find.text('Falhou'), findsOneWidget);
      await tester.tap(find.text('Tentar novamente'));
      expect(retries, 1);
    });
  });
}
