import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: DsTheme.light(),
  home: Scaffold(body: Form(child: child)),
);

void main() {
  testWidgets('DsTextField mostra rótulo, hint e erro de validação', (
    tester,
  ) async {
    final key = GlobalKey<FormFieldState<String>>();
    await tester.pumpWidget(
      _wrap(
        DsTextField(
          fieldKey: key,
          label: 'E-mail',
          hint: 'nome@email.com',
          validator: (v) => (v ?? '').isEmpty ? 'Obrigatório' : null,
        ),
      ),
    );

    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('nome@email.com'), findsOneWidget);

    key.currentState!.validate();
    await tester.pump();
    expect(find.text('Obrigatório'), findsOneWidget);
  });

  testWidgets('DsPasswordField oculta o valor e alterna pelo ícone', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const DsPasswordField()));
    bool obscured() =>
        tester.widget<EditableText>(find.byType(EditableText)).obscureText;

    expect(find.text('Digite sua senha'), findsOneWidget);
    expect(obscured(), isTrue);

    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.pump();
    expect(obscured(), isFalse);

    await tester.tap(find.byTooltip('Ocultar senha'));
    await tester.pump();
    expect(obscured(), isTrue);
  });

  testWidgets('DsLabeledDivider exibe o texto entre duas linhas', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const DsLabeledDivider(label: 'ou')));

    expect(find.text('ou'), findsOneWidget);
    expect(find.byType(Divider), findsNWidgets(2));
  });

  testWidgets('DsButton exibe o widget leading', (tester) async {
    await tester.pumpWidget(
      _wrap(
        DsButton(
          label: 'Google',
          leading: const Icon(Icons.star, key: Key('logo')),
          onPressed: () {},
        ),
      ),
    );

    expect(find.byKey(const Key('logo')), findsOneWidget);
  });
}
