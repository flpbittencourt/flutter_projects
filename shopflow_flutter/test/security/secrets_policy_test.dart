// Política de segredos do repositório (docs/seguranca/chaves-de-api.md).
//
// Roda junto com os demais testes (`flutter test`), a partir da raiz do pacote.
// Complementa o hook de pre-commit e o gitleaks do CI: se uma chave ou uma
// configuração insegura voltar ao código, estes testes falham.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shopflow_flutter/app/config/firebase_web_config.dart';

/// Padrões de credenciais reais. Montados por partes para que este arquivo
/// não seja confundido com um segredo pelos scanners.
final _secretPatterns = <String, RegExp>{
  'chave de API do Google/Firebase': RegExp(
    'AI'
    r'za[0-9A-Za-z_\-]{35}',
  ),
  'chave de acesso da AWS': RegExp(
    'AK'
    'IA[0-9A-Z]{16}',
  ),
  'token do GitHub': RegExp(
    'gh'
    r'[pousr]_[0-9A-Za-z]{36,}',
  ),
  'chave privada': RegExp(
    '-----BEGIN '
    r'[A-Z ]*'
    'PRIVATE KEY-----',
  ),
  // Site key e secret key do reCAPTCHA têm o mesmo formato: nenhuma das duas
  // é versionada (a site key entra por --dart-define).
  'chave do reCAPTCHA': RegExp(
    '6'
    r'L[0-9A-Za-z_\-]{38}',
  ),
};

const _scannedDirs = [
  'lib',
  'test',
  'patrol_test',
  'web',
  'tool',
  'docs',
  '.vscode',
  'packages',
  'features',
];

const _scannedRootFiles = [
  'pubspec.yaml',
  'README.md',
  'firebase.json',
  'analysis_options.yaml',
  '.gitlab-ci.yml',
];

const _textExtensions = {
  '.dart',
  '.json',
  '.yaml',
  '.yml',
  '.md',
  '.html',
  '.js',
  '.mjs',
  '.sh',
  '.ps1',
  '.txt',
  '.toml',
  '.xml',
  '.gradle',
  '.properties',
  '.plist',
  '.env',
};

const _ignoredDirs = {'build', '.dart_tool', 'coverage', 'node_modules'};

/// Raiz do repositório git (um nível acima do pacote), se existir.
Directory? get _repoRoot {
  final parent = Directory.current.parent;
  return Directory('${parent.path}/.git').existsSync() ? parent : null;
}

Iterable<File> _filesToScan() sync* {
  for (final dir in _scannedDirs) {
    final directory = Directory(dir);
    if (!directory.existsSync()) continue;
    for (final entity in directory.listSync(recursive: true)) {
      if (entity is! File) continue;
      final segments = entity.uri.pathSegments;
      if (segments.any(_ignoredDirs.contains)) continue;
      final name = segments.last;
      final dot = name.lastIndexOf('.');
      if (dot < 0 || !_textExtensions.contains(name.substring(dot))) continue;
      yield entity;
    }
  }
  for (final name in _scannedRootFiles) {
    final file = File(name);
    if (file.existsSync()) yield file;
  }
  // Em config/ só os modelos são versionados; os demais são segredos locais
  // e NÃO devem ser lidos pelos testes.
  final config = Directory('config');
  if (config.existsSync()) {
    yield* config.listSync().whereType<File>().where(
      (f) => f.path.endsWith('.example.json'),
    );
  }
  final root = _repoRoot;
  if (root != null) {
    for (final dir in ['.github', '.githooks']) {
      final directory = Directory('${root.path}/$dir');
      if (directory.existsSync()) {
        yield* directory.listSync(recursive: true).whereType<File>();
      }
    }
  }
}

String _mask(String value) => '${value.substring(0, 6)}…';

Map<String, dynamic> _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// JSON com comentários de linha (formato do .vscode/launch.json).
/// Porta do servidor de desenvolvimento em `web_dev_config.yaml`.
String _devServerPort() {
  final yaml = File('web_dev_config.yaml').readAsStringSync();
  final match = RegExp(r'^\s+port:\s*(\d+)', multiLine: true).firstMatch(yaml);
  expect(match, isNotNull, reason: 'web_dev_config.yaml sem server.port');
  return match!.group(1)!;
}

Map<String, dynamic> _readJsonc(String path) {
  final lines = File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'));
  return jsonDecode(lines.join('\n')) as Map<String, dynamic>;
}

void main() {
  group('nenhum segredo no código versionado', () {
    test('não há chaves, tokens ou chaves privadas nos arquivos', () {
      final findings = <String>[];
      var scanned = 0;
      for (final file in _filesToScan()) {
        scanned++;
        final text = utf8.decode(file.readAsBytesSync(), allowMalformed: true);
        for (final MapEntry(key: kind, value: pattern)
            in _secretPatterns.entries) {
          for (final match in pattern.allMatches(text)) {
            // Só um pedaço do valor, para o próprio teste não vazar a chave.
            findings.add('${file.path}: $kind (${_mask(match.group(0)!)})');
          }
        }
      }

      expect(
        scanned,
        greaterThan(20),
        reason: 'a varredura não achou arquivos',
      );
      expect(findings, isEmpty, reason: findings.join('\n'));
    });

    test('firebase_options.dart não tem valores escritos no código', () {
      final source = File('lib/firebase_options.dart').readAsStringSync();

      expect(source, isNot(matches(RegExp(r"apiKey:\s*'[^']+'"))));
      expect(source, isNot(matches(RegExp(r"appId:\s*'[^']+'"))));
      expect(source, contains('FirebaseWebConfig.fromEnvironment'));
    });
  });

  group('arquivos de configuração local', () {
    test('o .gitignore ignora config/*.json, menos os modelos', () {
      final lines = File('.gitignore')
          .readAsLinesSync()
          .map((l) => l.trim())
          .toSet();

      expect(lines, containsAll(['config/*.json', '!config/*.example.json']));
      expect(lines, containsAll(['.env', '*.pem', '*.jks']));
    });

    test('o modelo tem exatamente as variáveis que o app lê', () {
      final example = _readJson('config/firebase.web.example.json');

      expect(example.keys.toSet(), FirebaseWebConfig.allKeys.toSet());
    });

    test('o modelo só tem valores fictícios', () {
      final example = _readJson('config/firebase.web.example.json');

      expect(
        example[FirebaseWebConfig.apiKeyName],
        isNot(matches(_secretPatterns['chave de API do Google/Firebase']!)),
      );
      expect(example[FirebaseWebConfig.projectIdName], 'seu-projeto');
    });

    test('o E2E com emulador tem todos os obrigatórios, com valores '
        'fictícios', () {
      final env = _readJson('patrol_test/e2e.emulator.env.json');

      for (final key in FirebaseWebConfig.requiredKeys) {
        expect(env[key], isA<String>().having((v) => v, key, isNotEmpty));
      }
      expect(
        env[FirebaseWebConfig.apiKeyName],
        isNot(matches(_secretPatterns['chave de API do Google/Firebase']!)),
      );
    });
  });

  group('execução local (VS Code)', () {
    test('o flutter run usa a porta liberada na chave', () {
      expect(_devServerPort(), '5050');
    });

    test('todas as configurações usam o arquivo local e a mesma porta do '
        'web_dev_config.yaml (a liberada na chave)', () {
      final launch = _readJsonc('.vscode/launch.json');
      final configurations = (launch['configurations'] as List)
          .cast<Map<String, dynamic>>();

      expect(configurations, isNotEmpty);
      for (final config in configurations) {
        final args = (config['args'] as List).cast<String>();
        expect(
          args,
          contains('--dart-define-from-file=config/firebase.web.json'),
          reason: config['name'] as String,
        );
        final port = args.indexOf('--web-port');
        expect(port, isNot(-1), reason: config['name'] as String);
        expect(
          args[port + 1],
          _devServerPort(),
          reason: config['name'] as String,
        );
      }
    });
  });

  group('checklist de restrição da chave', () {
    final doc = File('docs/seguranca/chaves-de-api.md').readAsStringSync();

    test('libera o site publicado pela origem, sem caminho', () {
      // O navegador envia só a origem em chamadas para outros domínios:
      // uma regra com /flutter_projects/ bloqueia o login (já aconteceu).
      expect(doc, contains('`https://flpbittencourt.github.io/*`'));
      expect(doc, isNot(contains('github.io/flutter_projects/*')));
    });

    test('libera na chave todas as APIs que o app chama', () {
      // Sem a App Check API, a troca de token falha com
      // API_KEY_SERVICE_BLOCKED (encontrado no teste com o navegador).
      for (final api in [
        'Identity Toolkit API',
        'Token Service API',
        'Firebase App Check API',
      ]) {
        expect(doc, contains('`$api`'), reason: api);
      }
    });

    test('libera o localhost na mesma porta do web_dev_config.yaml', () {
      expect(doc, contains('`http://localhost:${_devServerPort()}/*`'));
    });
  });

  group('CI', () {
    final root = _repoRoot;
    final workflow = root == null
        ? null
        : File('${root.path}/.github/workflows/shopflow.yml');
    final skip = workflow == null || !workflow.existsSync()
        ? 'workflow do GitHub não encontrado'
        : null;

    test('o build lê cada valor obrigatório dos secrets', () {
      final text = workflow!.readAsStringSync();

      for (final key in FirebaseWebConfig.allKeys) {
        expect(text, contains('$key: \${{ secrets.$key }}'));
      }
      expect(
        text,
        contains('--dart-define-from-file=config/firebase.web.json'),
      );
      expect(text, contains('rm -f config/firebase.web.json'));
    }, skip: skip);

    test('o build de produção exige a site key do App Check', () {
      final text = workflow!.readAsStringSync();
      final requiredLoop = RegExp(r'for name in ([A-Z_ ]+); do')
          .firstMatch(text);

      expect(requiredLoop, isNotNull);
      expect(
        requiredLoop!.group(1)!.split(' '),
        containsAll([
          ...FirebaseWebConfig.requiredKeys,
          FirebaseWebConfig.appCheckSiteKeyName,
        ]),
      );
    }, skip: skip);

    test('o teste de fumaça roda depois do deploy, no site publicado', () {
      final text = workflow!.readAsStringSync();
      final start = text.indexOf(RegExp(r'^  smoke:', multiLine: true));
      expect(start, isNot(-1), reason: 'job smoke ausente no workflow');
      final smoke = text.substring(start);

      expect(smoke, contains('needs: deploy'));
      expect(smoke, contains('needs.deploy.outputs.page_url'));
      expect(smoke, contains('tool/smoke/app_check_smoke.mjs'));
      expect(
        text,
        contains('page_url: \${{ steps.deployment.outputs.page_url }}'),
      );
    }, skip: skip);

    test('só o teste de fumaça recebe o token de debug do App Check', () {
      final text = workflow!.readAsStringSync();
      const secret = 'secrets.FIREBASE_APPCHECK_DEBUG_TOKEN';
      final smokeStart = text.indexOf(RegExp(r'^  smoke:', multiLine: true));

      expect(secret.allMatches(text), hasLength(1));
      expect(text.indexOf(secret), greaterThan(smokeStart));
    }, skip: skip);

    test('com o token de debug, o teste exige a troca de debug', () {
      final script = File('tool/smoke/app_check_smoke.mjs').readAsStringSync();

      expect(script, contains('process.env.FIREBASE_APPCHECK_DEBUG_TOKEN'));
      expect(script, contains('self.FIREBASE_APPCHECK_DEBUG_TOKEN = token'));
      expect(script, contains("'exchangeDebugToken'"));
      expect(script, contains('exchangeMethod === expectedExchange'));
    });

    test('o teste de fumaça confere a troca de token do App Check', () {
      final script = File('tool/smoke/app_check_smoke.mjs').readAsStringSync();

      // O cabeçalho X-Firebase-AppCheck vai mesmo quando a troca falha (o SDK
      // manda um token substituto): a verificação que importa é o HTTP 200.
      expect(script, contains('exchangeStatus === 200'));
      expect(script, contains('INVALID_LOGIN_CREDENTIALS'));
      // Enforcement: sem o cabeçalho, o login tem de ser recusado.
      expect(script, contains('bypassStatus === 401'));
    });

    test('o deploy depende da varredura de segredos', () {
      final text = workflow!.readAsStringSync();

      expect(text, contains('gitleaks dir'));
      expect(text, contains(RegExp(r'needs: \[secrets,')));
    }, skip: skip);
  });
}
