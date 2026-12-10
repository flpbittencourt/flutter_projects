import 'package:bloc_test/bloc_test.dart';
import 'package:feature_auth/src/presentation/cubits/login_cubit.dart';
import 'package:feature_auth/src/presentation/cubits/login_state.dart';
import 'package:feature_auth/src/presentation/pages/login_page.dart';
import 'package:feature_auth/src/presentation/widgets/login_brand_header.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

class _MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late _MockLoginCubit cubit;

  setUp(() {
    cubit = _MockLoginCubit();
    when(() => cubit.state).thenReturn(const LoginIdle());
    when(
      () => cubit.signInWithEmail(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    when(() => cubit.signInWithGoogle()).thenAnswer((_) async {});
    when(() => cubit.sendPasswordReset(any())).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester) {
    // O cabeçalho (logo de 128 px) empurra o formulário para baixo: uma
    // janela mais alta evita ter que rolar para alcançar os botões.
    tester.view
      ..physicalSize = const Size(1000, 1200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        home: BlocProvider<LoginCubit>.value(
          value: cubit,
          child: const LoginView(),
        ),
      ),
    );
  }

  Finder field(String hint) => find.widgetWithText(TextFormField, hint);
  final submit = find.widgetWithText(DsButton, 'Entrar');

  testWidgets('exibe a estrutura na ordem da referência', (tester) async {
    await pump(tester);

    final order = [
      'Continuar com o Google',
      'ou',
      'E-mail',
      'Senha',
      'Esqueceu sua senha?',
    ];
    final ys = [for (final t in order) tester.getTopLeft(find.text(t)).dy];
    expect(ys, orderedEquals([...ys]..sort()));
    expect(field('nome@email.com'), findsOneWidget);
    expect(field('Digite sua senha'), findsOneWidget);
    expect(
      tester.getTopLeft(submit).dy,
      greaterThan(tester.getTopLeft(find.text('Esqueceu sua senha?')).dy),
    );
  });

  testWidgets('logo e nome ficam acima do formulário, sem o título Entrar', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byType(LoginBrandHeader), findsOneWidget);
    // Só o botão tem o texto "Entrar": o antigo título saiu.
    expect(find.text('Entrar'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.byType(LoginBrandHeader)).dy,
      lessThan(tester.getTopLeft(find.text('Continuar com o Google')).dy),
    );
  });

  testWidgets('senha começa oculta e o ícone alterna a visibilidade', (
    tester,
  ) async {
    await pump(tester);
    EditableText password() => tester.widget<EditableText>(
      find.descendant(
        of: field('Digite sua senha'),
        matching: find.byType(EditableText),
      ),
    );

    expect(password().obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.pump();
    expect(password().obscureText, isFalse);
    expect(find.byTooltip('Ocultar senha'), findsOneWidget);
  });

  testWidgets('valida os campos antes de entrar', (tester) async {
    await pump(tester);

    await tester.tap(submit);
    await tester.pump();

    expect(find.text('Informe seu e-mail.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
    verifyNever(
      () => cubit.signInWithEmail(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('envia e-mail e senha preenchidos', (tester) async {
    await pump(tester);

    await tester.enterText(field('nome@email.com'), 'ana@email.com');
    await tester.enterText(field('Digite sua senha'), 'segredo');
    await tester.tap(submit);
    await tester.pump();

    verify(
      () => cubit.signInWithEmail(email: 'ana@email.com', password: 'segredo'),
    ).called(1);
  });

  testWidgets('botão do Google inicia o login social', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Continuar com o Google'));

    verify(() => cubit.signInWithGoogle()).called(1);
  });

  testWidgets('"Esqueceu sua senha?" exige só um e-mail válido', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Esqueceu sua senha?'));
    await tester.pump();
    expect(find.text('Informe seu e-mail.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsNothing);

    await tester.enterText(field('nome@email.com'), 'ana@email.com');
    await tester.tap(find.text('Esqueceu sua senha?'));

    verify(() => cubit.sendPasswordReset('ana@email.com')).called(1);
  });

  testWidgets('falha é exibida em um SnackBar', (tester) async {
    whenListen(
      cubit,
      Stream.value(const LoginFailed('E-mail ou senha incorretos.')),
      initialState: const LoginIdle(),
    );
    await pump(tester);
    await tester.pump();

    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
  });

  testWidgets('desabilita as ações enquanto entra', (tester) async {
    when(() => cubit.state)
        .thenReturn(const LoginInProgress(LoginAction.email));
    await pump(tester);

    await tester.tap(find.text('Continuar com o Google'));
    verifyNever(() => cubit.signInWithGoogle());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
