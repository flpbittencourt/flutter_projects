import 'package:flutter_test/flutter_test.dart';
import 'package:shopflow_flutter/app/config/firebase_web_config.dart';
import 'package:shopflow_flutter/firebase_options.dart';

void main() {
  // Valores fictícios: nenhum teste usa (nem pode usar) chaves reais.
  const complete = FirebaseWebConfig(
    apiKey: 'chave-ficticia-de-teste',
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'shopflow-teste',
    authDomain: 'shopflow-teste.firebaseapp.com',
    storageBucket: 'shopflow-teste.firebasestorage.app',
    measurementId: 'G-TESTE',
  );

  group('FirebaseWebConfig.toOptions', () {
    test('com todos os valores, converte cada campo para FirebaseOptions', () {
      final options = complete.toOptions();

      expect(options.apiKey, 'chave-ficticia-de-teste');
      expect(options.appId, '1:000000000000:web:0000000000000000000000');
      expect(options.messagingSenderId, '000000000000');
      expect(options.projectId, 'shopflow-teste');
      expect(options.authDomain, 'shopflow-teste.firebaseapp.com');
      expect(options.storageBucket, 'shopflow-teste.firebasestorage.app');
      expect(options.measurementId, 'G-TESTE');
    });

    test('opcionais vazios viram null (o SDK usa os padrões)', () {
      const config = FirebaseWebConfig(
        apiKey: 'k',
        appId: 'a',
        messagingSenderId: 's',
        projectId: 'p',
      );

      final options = config.toOptions();

      expect(options.authDomain, isNull);
      expect(options.storageBucket, isNull);
      expect(options.measurementId, isNull);
    });

    test('remove espaços extras copiados junto com os valores', () {
      const config = FirebaseWebConfig(
        apiKey: '  k  ',
        appId: 'a\n',
        messagingSenderId: ' s',
        projectId: 'p ',
        authDomain: '   ',
      );

      final options = config.toOptions();

      expect(options.apiKey, 'k');
      expect(options.appId, 'a');
      expect(options.messagingSenderId, 's');
      expect(options.projectId, 'p');
      expect(options.authDomain, isNull);
    });

    test('sem nenhum valor (flutter run sem --dart-define-from-file), '
        'lança a exceção listando todos os obrigatórios', () {
      expect(
        () => const FirebaseWebConfig().toOptions(),
        throwsA(
          isA<MissingFirebaseConfigException>().having(
            (e) => e.missingKeys,
            'missingKeys',
            FirebaseWebConfig.requiredKeys,
          ),
        ),
      );
    });

    for (final key in FirebaseWebConfig.requiredKeys) {
      test('sem $key, lança a exceção apontando só esse valor', () {
        final config = FirebaseWebConfig(
          apiKey: key == FirebaseWebConfig.apiKeyName ? '' : complete.apiKey,
          appId: key == FirebaseWebConfig.appIdName ? '' : complete.appId,
          messagingSenderId: key == FirebaseWebConfig.messagingSenderIdName
              ? ''
              : complete.messagingSenderId,
          projectId: key == FirebaseWebConfig.projectIdName
              ? ''
              : complete.projectId,
        );

        expect(config.isComplete, isFalse);
        expect(config.missingKeys, [key]);
        expect(
          config.toOptions,
          throwsA(
            isA<MissingFirebaseConfigException>().having(
              (e) => e.missingKeys,
              'missingKeys',
              [key],
            ),
          ),
        );
      });
    }

    test('valor só com espaços conta como ausente', () {
      const config = FirebaseWebConfig(
        apiKey: '   ',
        appId: 'a',
        messagingSenderId: 's',
        projectId: 'p',
      );

      expect(config.missingKeys, [FirebaseWebConfig.apiKeyName]);
    });

    test('opcionais ausentes não impedem a inicialização', () {
      const config = FirebaseWebConfig(
        apiKey: 'k',
        appId: 'a',
        messagingSenderId: 's',
        projectId: 'p',
      );

      expect(config.isComplete, isTrue);
      expect(config.toOptions, returnsNormally);
    });
  });

  group('MissingFirebaseConfigException', () {
    test('a mensagem lista o que falta e ensina como rodar', () {
      const error = MissingFirebaseConfigException([
        FirebaseWebConfig.apiKeyName,
        FirebaseWebConfig.projectIdName,
      ]);

      expect(error.message, contains('FIREBASE_API_KEY, FIREBASE_PROJECT_ID'));
      expect(
        error.message,
        contains('--dart-define-from-file=config/firebase.web.json'),
      );
      expect(error.message, contains('docs/seguranca/chaves-de-api.md'));
      expect(error.toString(), contains(error.message));
    });
  });

  group('segurança', () {
    test('toString nunca expõe a chave de API', () {
      final text = complete.toString();

      expect(text, isNot(contains(complete.apiKey)));
      expect(text, contains('<oculta>'));
      expect(text, contains('shopflow-teste'));
    });

    test('toString indica quando a chave está vazia', () {
      expect(const FirebaseWebConfig().toString(), contains('<vazia>'));
    });

    test('a exceção de configuração ausente não carrega valores', () {
      const config = FirebaseWebConfig(
        apiKey: 'chave-ficticia-de-teste',
        appId: 'a',
        messagingSenderId: 's',
      );

      try {
        config.toOptions();
        fail('deveria ter lançado MissingFirebaseConfigException');
      } on MissingFirebaseConfigException catch (error) {
        expect(error.toString(), isNot(contains('chave-ficticia-de-teste')));
      }
    });

    test('allKeys cobre exatamente as variáveis lidas do ambiente', () {
      expect(FirebaseWebConfig.allKeys.toSet(), {
        'FIREBASE_API_KEY',
        'FIREBASE_APP_ID',
        'FIREBASE_MESSAGING_SENDER_ID',
        'FIREBASE_PROJECT_ID',
        'FIREBASE_AUTH_DOMAIN',
        'FIREBASE_STORAGE_BUCKET',
        'FIREBASE_MEASUREMENT_ID',
        'FIREBASE_APP_CHECK_SITE_KEY',
      });
      expect(FirebaseWebConfig.allKeys, hasLength(8));
    });
  });

  group('DefaultFirebaseOptions', () {
    test('fora da web, recusa com UnsupportedError', () {
      // Os testes rodam na VM (kIsWeb == false).
      expect(
        () => DefaultFirebaseOptions.currentPlatform,
        throwsUnsupportedError,
      );
    });

    test('compilado sem --dart-define, a configuração web lança a exceção '
        'clara (e não um erro genérico do Firebase)', () {
      expect(
        () => DefaultFirebaseOptions.web,
        throwsA(isA<MissingFirebaseConfigException>()),
      );
    });
  });

  group('App Check', () {
    test('ativo só com a site key preenchida', () {
      expect(const FirebaseWebConfig().hasAppCheck, isFalse);
      expect(
        const FirebaseWebConfig(appCheckSiteKey: '   ').hasAppCheck,
        isFalse,
      );
      expect(
        const FirebaseWebConfig(appCheckSiteKey: 'site-key').hasAppCheck,
        isTrue,
      );
    });

    test('é opcional: não impede a inicialização do Firebase', () {
      expect(
        FirebaseWebConfig.requiredKeys,
        isNot(contains(FirebaseWebConfig.appCheckSiteKeyName)),
      );
      expect(complete.toOptions, returnsNormally);
    });

    test('toString informa o estado sem mostrar valores', () {
      const config = FirebaseWebConfig(appCheckSiteKey: 'site-key-ficticia');

      expect(config.toString(), contains('appCheck: ativo'));
      expect(config.toString(), isNot(contains('site-key-ficticia')));
      expect(
        const FirebaseWebConfig().toString(),
        contains('appCheck: inativo'),
      );
    });
  });
}
