import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopflow_flutter/app/bootstrap.dart';
import 'package:shopflow_flutter/app/config/firebase_web_config.dart';
import 'package:shopflow_flutter/app/pages/config_error_app.dart';

class MockFirebaseInitializer extends Mock implements FirebaseInitializer {}

void main() {
  // Valores fictícios: nenhum teste usa (nem pode usar) chaves reais.
  const fakeKey = 'chave-ficticia-de-teste';
  const completeConfig = FirebaseWebConfig(
    apiKey: fakeKey,
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'shopflow-teste',
    authDomain: 'shopflow-teste.firebaseapp.com',
  );

  late MockFirebaseInitializer firebase;
  late int appBuilds;
  Widget? launched;
  late List<String> logs;

  setUpAll(() {
    // Necessário para usar any()/captureAny() com FirebaseOptions.
    registerFallbackValue(
      const FirebaseOptions(
        apiKey: 'fallback',
        appId: 'fallback',
        messagingSenderId: 'fallback',
        projectId: 'fallback',
      ),
    );
  });

  setUp(() {
    firebase = MockFirebaseInitializer();
    appBuilds = 0;
    launched = null;
    logs = [];
  });

  Future<void> runBootstrap(FirebaseWebConfig config) => bootstrap(
    config: config,
    firebase: firebase,
    appBuilder: () {
      appBuilds++;
      return const MaterialApp(home: Text('app pronto'));
    },
    run: (app) => launched = app,
    log: logs.add,
  );

  group('bootstrap com a configuração completa', () {
    testWidgets(
      'inicializa o Firebase uma vez, com as opções da configuração',
      (tester) async {
        when(() => firebase.initialize(any())).thenAnswer((_) async {});

        await runBootstrap(completeConfig);

        final options =
            verify(() => firebase.initialize(captureAny())).captured.single
                as FirebaseOptions;
        expect(options.apiKey, fakeKey);
        expect(options.appId, completeConfig.appId);
        expect(options.messagingSenderId, completeConfig.messagingSenderId);
        expect(options.projectId, 'shopflow-teste');
        expect(options.authDomain, 'shopflow-teste.firebaseapp.com');
        verifyNoMoreInteractions(firebase);
      },
    );

    testWidgets('monta o app só depois do Firebase e exibe a tela do app', (
      tester,
    ) async {
      var firebaseReady = false;
      when(() => firebase.initialize(any())).thenAnswer((_) async {
        firebaseReady = true;
      });

      await bootstrap(
        config: completeConfig,
        firebase: firebase,
        appBuilder: () {
          // O app (e a DI com FirebaseAuth) não pode nascer antes do Firebase.
          expect(firebaseReady, isTrue);
          appBuilds++;
          return const MaterialApp(home: Text('app pronto'));
        },
        run: (app) => launched = app,
      );
      await tester.pumpWidget(launched!);

      expect(appBuilds, 1);
      expect(find.text('app pronto'), findsOneWidget);
      expect(find.byType(ConfigErrorApp), findsNothing);
    });
  });

  group('bootstrap sem a configuração (antiga tela branca)', () {
    testWidgets('flutter run sem --dart-define-from-file: mostra o motivo, '
        'não chama o Firebase e não monta o app', (tester) async {
      await runBootstrap(const FirebaseWebConfig());

      verifyNever(() => firebase.initialize(any()));
      expect(appBuilds, 0);

      await tester.pumpWidget(launched!);
      expect(find.byType(ConfigErrorApp), findsOneWidget);
      expect(
        find.text('O app foi iniciado sem a configuração do Firebase.'),
        findsOneWidget,
      );
      for (final key in FirebaseWebConfig.requiredKeys) {
        expect(find.textContaining(key), findsOneWidget);
      }
      expect(
        find.textContaining('--dart-define-from-file=config/firebase.web.json'),
        findsOneWidget,
      );
    });

    testWidgets('configuração parcial: aponta só o valor que falta', (
      tester,
    ) async {
      const partial = FirebaseWebConfig(
        apiKey: fakeKey,
        appId: 'a',
        messagingSenderId: 's',
      );

      await runBootstrap(partial);
      await tester.pumpWidget(launched!);

      verifyNever(() => firebase.initialize(any()));
      expect(find.textContaining('FIREBASE_PROJECT_ID'), findsOneWidget);
      expect(find.textContaining('FIREBASE_API_KEY'), findsNothing);
      expect(find.textContaining(fakeKey), findsNothing);
    });
  });

  group('bootstrap com falha do Firebase', () {
    testWidgets('erro assíncrono (ex.: chave inválida): mostra a tela de '
        'serviço indisponível e não monta o app', (tester) async {
      when(() => firebase.initialize(any())).thenAnswer(
        (_) async => throw FirebaseException(
          plugin: 'core',
          code: 'invalid-api-key',
          message: 'API key $fakeKey inválida',
        ),
      );

      await runBootstrap(completeConfig);
      await tester.pumpWidget(launched!);

      verify(() => firebase.initialize(any())).called(1);
      expect(appBuilds, 0);
      expect(
        find.text('Não foi possível conectar ao serviço de login.'),
        findsOneWidget,
      );
    });

    testWidgets('erro síncrono também é tratado', (tester) async {
      when(() => firebase.initialize(any())).thenThrow(StateError('falhou'));

      await runBootstrap(completeConfig);
      await tester.pumpWidget(launched!);

      expect(appBuilds, 0);
      expect(find.byType(ConfigErrorApp), findsOneWidget);
    });

    testWidgets('não expõe a chave na tela nem nos logs', (tester) async {
      when(() => firebase.initialize(any())).thenAnswer(
        (_) async => throw FirebaseException(
          plugin: 'core',
          code: 'invalid-api-key',
          message: 'API key $fakeKey inválida',
        ),
      );

      await runBootstrap(completeConfig);
      await tester.pumpWidget(launched!);

      expect(find.textContaining(fakeKey), findsNothing);
      expect(logs, isNotEmpty);
      expect(logs.join('\n'), isNot(contains(fakeKey)));
      expect(logs.join('\n'), contains('FirebaseException'));
    });
  });
}
