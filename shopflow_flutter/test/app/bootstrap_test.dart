import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopflow_flutter/app/bootstrap.dart';
import 'package:shopflow_flutter/app/config/firebase_web_config.dart';
import 'package:shopflow_flutter/app/pages/config_error_app.dart';

class MockFirebaseInitializer extends Mock implements FirebaseInitializer {}

class MockAppCheckActivator extends Mock implements AppCheckActivator {}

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
  late MockAppCheckActivator appCheck;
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
    appCheck = MockAppCheckActivator();
    appBuilds = 0;
    launched = null;
    logs = [];
  });

  Future<void> runBootstrap(FirebaseWebConfig config) => bootstrap(
    config: config,
    firebase: firebase,
    appCheck: appCheck,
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
        appCheck: appCheck,
        appBuilder: () {
          // O app (e a DI com FirebaseAuth) não pode nascer antes do Firebase.
          expect(firebaseReady, isTrue);
          appBuilds++;
          return const MaterialApp(home: Text('app pronto'));
        },
        run: (app) => launched = app,
        log: logs.add,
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

  group(
    'bootstrap com o Firebase sem responder (tela branca no navegador)',
    () {
      // Cenário real: o SDK JS do Firebase (www.gstatic.com) é bloqueado por um
      // bloqueador de anúncios ou pela rede, e o initializeApp nunca termina.
      testWidgets('após o tempo limite mostra a tela de serviço indisponível e '
          'não monta o app', (tester) async {
        when(() => firebase.initialize(any()))
            .thenAnswer((_) => Completer<void>().future);

        final done = runBootstrap(completeConfig);
        await tester.pump(firebaseInitTimeout - const Duration(seconds: 1));
        expect(launched, isNull, reason: 'ainda dentro do tempo limite');

        await tester.pump(const Duration(seconds: 2));
        await done;
        await tester.pumpWidget(launched!);

        expect(appBuilds, 0);
        expect(
          find.text('Não foi possível conectar ao serviço de login.'),
          findsOneWidget,
        );
        expect(logs.join('\n'), contains('TimeoutException'));
        verifyNever(() => appCheck.activate(siteKey: any(named: 'siteKey')));
      });

      testWidgets('o tempo limite pode ser ajustado', (tester) async {
        when(() => firebase.initialize(any()))
            .thenAnswer((_) => Completer<void>().future);

        final done = bootstrap(
          config: completeConfig,
          firebase: firebase,
          appCheck: appCheck,
          appBuilder: () => const SizedBox(),
          run: (app) => launched = app,
          log: logs.add,
          firebaseTimeout: const Duration(seconds: 1),
        );
        await tester.pump(const Duration(seconds: 1));
        await done;

        expect(launched, isA<ConfigErrorApp>());
      });
    },
  );

  group('tela de carregamento do index.html', () {
    Future<int> hideCallsAfterFirstFrame(
      WidgetTester tester,
      FirebaseWebConfig config,
    ) async {
      var hides = 0;
      final done = bootstrap(
        config: config,
        firebase: firebase,
        appCheck: appCheck,
        appBuilder: () => const MaterialApp(home: Text('app pronto')),
        run: (app) => launched = app,
        log: logs.add,
        hideLoading: () => hides++,
        firebaseTimeout: const Duration(seconds: 1),
      );
      await tester.pump(const Duration(seconds: 2));
      await done;
      expect(hides, 0, reason: 'só sai depois do primeiro frame');
      await tester.pumpWidget(launched!);
      return hides;
    }

    testWidgets('sai depois do primeiro frame do app', (tester) async {
      when(() => firebase.initialize(any())).thenAnswer((_) async {});
      expect(await hideCallsAfterFirstFrame(tester, completeConfig), 1);
    });

    testWidgets('sai também na tela de configuração ausente', (tester) async {
      expect(
        await hideCallsAfterFirstFrame(tester, const FirebaseWebConfig()),
        1,
      );
    });

    testWidgets('sai também quando o Firebase não responde', (tester) async {
      when(() => firebase.initialize(any()))
          .thenAnswer((_) => Completer<void>().future);
      expect(await hideCallsAfterFirstFrame(tester, completeConfig), 1);
      expect(find.byType(ConfigErrorApp), findsOneWidget);
    });
  });

  group('App Check', () {
    // Site key fictícia: no app real ela é pública, mas os testes não usam
    // nenhum valor real.
    const siteKey = 'site-key-ficticia';
    const withAppCheck = FirebaseWebConfig(
      apiKey: fakeKey,
      appId: '1:000000000000:web:0000000000000000000000',
      messagingSenderId: '000000000000',
      projectId: 'shopflow-teste',
      appCheckSiteKey: '  $siteKey ',
    );

    testWidgets('com a site key: ativa uma vez, depois do Firebase e antes '
        'de montar o app', (tester) async {
      final order = <String>[];
      when(() => firebase.initialize(any())).thenAnswer((_) async {
        order.add('firebase');
      });
      when(() => appCheck.activate(siteKey: any(named: 'siteKey')))
          .thenAnswer((_) async => order.add('appCheck'));

      await bootstrap(
        config: withAppCheck,
        firebase: firebase,
        appCheck: appCheck,
        appBuilder: () {
          order.add('app');
          return const MaterialApp(home: Text('app pronto'));
        },
        run: (app) => launched = app,
        log: logs.add,
      );

      expect(order, ['firebase', 'appCheck', 'app']);
      // A site key chega sem os espaços copiados junto.
      verify(() => appCheck.activate(siteKey: siteKey)).called(1);
      verifyNoMoreInteractions(appCheck);
    });

    testWidgets('sem a site key (emulador, modo estudo): não ativa, avisa no '
        'log e o app abre normalmente', (tester) async {
      when(() => firebase.initialize(any())).thenAnswer((_) async {});

      await runBootstrap(completeConfig);
      await tester.pumpWidget(launched!);

      verifyNever(() => appCheck.activate(siteKey: any(named: 'siteKey')));
      expect(logs.join('\n'), contains('FIREBASE_APP_CHECK_SITE_KEY'));
      expect(find.text('app pronto'), findsOneWidget);
    });

    testWidgets('falha ao ativar não derruba o app nem expõe valores', (
      tester,
    ) async {
      when(() => firebase.initialize(any())).thenAnswer((_) async {});
      when(() => appCheck.activate(siteKey: any(named: 'siteKey'))).thenAnswer(
        (_) async => throw FirebaseException(
          plugin: 'app-check',
          code: 'recaptcha-error',
          message: 'site key $siteKey recusada, api key $fakeKey',
        ),
      );

      await runBootstrap(withAppCheck);
      await tester.pumpWidget(launched!);

      expect(appBuilds, 1);
      expect(find.text('app pronto'), findsOneWidget);
      expect(find.byType(ConfigErrorApp), findsNothing);
      final allLogs = logs.join('\n');
      expect(allLogs, contains('Falha ao ativar o App Check'));
      expect(allLogs, isNot(contains(fakeKey)));
      expect(allLogs, isNot(contains(siteKey)));
    });

    testWidgets('erro síncrono ao ativar também é tratado', (tester) async {
      when(() => firebase.initialize(any())).thenAnswer((_) async {});
      when(() => appCheck.activate(siteKey: any(named: 'siteKey')))
          .thenThrow(StateError('falhou'));

      await runBootstrap(withAppCheck);

      expect(appBuilds, 1);
    });

    testWidgets('App Check sem responder (reCAPTCHA bloqueado): após o '
        'tempo limite o app abre sem o token', (tester) async {
      when(() => firebase.initialize(any())).thenAnswer((_) async {});
      when(() => appCheck.activate(siteKey: any(named: 'siteKey')))
          .thenAnswer((_) => Completer<void>().future);

      final done = runBootstrap(withAppCheck);
      await tester.pump(appCheckActivateTimeout - const Duration(seconds: 1));
      expect(appBuilds, 0, reason: 'ainda dentro do tempo limite');

      await tester.pump(const Duration(seconds: 2));
      await done;
      await tester.pumpWidget(launched!);

      expect(appBuilds, 1);
      expect(find.text('app pronto'), findsOneWidget);
      expect(logs.join('\n'), contains('Falha ao ativar o App Check'));
    });

    testWidgets('se o Firebase falhar, nem tenta ativar o App Check', (
      tester,
    ) async {
      when(() => firebase.initialize(any()))
          .thenAnswer((_) async => throw StateError('falhou'));

      await runBootstrap(withAppCheck);

      verifyNever(() => appCheck.activate(siteKey: any(named: 'siteKey')));
      expect(appBuilds, 0);
    });

    testWidgets('sem configuração do Firebase, nem tenta ativar', (
      tester,
    ) async {
      await runBootstrap(const FirebaseWebConfig(appCheckSiteKey: siteKey));

      verifyNever(() => appCheck.activate(siteKey: any(named: 'siteKey')));
      verifyNever(() => firebase.initialize(any()));
    });
  });
}
