# ShopFlow

Aplicação **Flutter Web** que simula a venda de produtos. É um projeto de
estudo que segue práticas de mercado: Clean Architecture, DDD, SOLID,
microfrontends, BLoC/Cubit, get_it, go_router, Either (dartz), Dio, Design
System, testes e CI/CD com GitHub Actions.

**App publicado:** https://flpbittencourt.github.io/flutter_projects/

## CI/CD

O pipeline fica na raiz do repositório, em
[`../.github/workflows/shopflow.yml`](../.github/workflows/shopflow.yml), e
roda em **todo push** (qualquer branch), em pull requests e manualmente
(aba *Actions* → *Run workflow*):

```
quality ─┐
test ────┼─► deploy (GitHub Pages, somente na main)
e2e ─────┤
build ───┘
```

| Job | O que garante |
|---|---|
| `secrets` | gitleaks: bloqueia chaves e tokens nos arquivos e nos commits novos |
| `quality` | formatação, `flutter analyze` sem avisos e `*.g.dart` atualizados |
| `test` | testes unitários/widget de todos os pacotes, com cobertura |
| `e2e` | os 7 cenários de login no Chromium, contra o Firebase Auth Emulator ([docs/testes/cenarios-login.md](docs/testes/cenarios-login.md)) |
| `build` | build web de release com `--base-href /flutter_projects/` |
| `deploy` | publica no GitHub Pages **apenas se todos os anteriores passarem** |

Configuração única no GitHub: *Settings → Pages → Source: GitHub Actions*.
Cadastre também os secrets `FIREBASE_*` em *Settings → Secrets and variables →
Actions* ([docs/seguranca/chaves-de-api.md](docs/seguranca/chaves-de-api.md)).
No Firebase, `flpbittencourt.github.io` precisa estar em *Authentication →
Settings → Authorized domains*. Para trocar a API de dados, crie a variável
`API_BASE_URL` em *Settings → Secrets and variables → Actions → Variables*.

O `.gitlab-ci.yml` continua disponível para quem espelhar o projeto no
GitLab; no GitHub ele é ignorado.

## Estrutura do monorepo

Usa [pub workspaces](https://dart.dev/tools/pub/workspaces): um único
`flutter pub get` na raiz resolve todos os pacotes com versões consistentes.

```
shopflow_flutter/
├── lib/                       ← APP SHELL (composition root)
│   ├── main.dart
│   └── app/
│       ├── bootstrap.dart     ← inicialização + createApp()
│       ├── modules.dart       ← lista de microfrontends plugados
│       ├── di/injector.dart   ← registra core + módulos no get_it
│       ├── router/            ← GoRouter + StatefulShellRoute montados a partir dos módulos
│       ├── shell/app_shell.dart   ← navegação responsiva (NavigationRail/NavigationBar)
│       ├── pages/             ← boas-vindas e 404
│       └── observers/         ← BlocObserver (logs em debug)
├── packages/
│   ├── core/                  ← shopflow_core: Either/Failure/safeCall, UseCase,
│   │                            Money (VO), Dio + interceptors (auth, refresh, retry),
│   │                            FeatureModule, DependencyScope
│   └── design_system/         ← shopflow_design_system: tokens, tema, componentes Ds*
├── assets/images/             ← imagens do app (ex.: shop-flow-logo.svg, usada no login)
├── features/                  ← microfrontends (veja features/README.md)
├── test/                      ← testes do app shell
├── patrol_test/               ← testes E2E (patrol)
├── docs/testes/              ← planos de teste (ex.: cenarios-login.md)
├── tool/                      ← scripts (testes do workspace, E2E do login)
├── analysis_options.yaml      ← lints compartilhados por todos os pacotes
└── .gitlab-ci.yml             ← pipeline: format → analyze → codegen → test → build → pages
```

### Dependências entre pacotes

```
app shell ──► features/* ──► design_system
    │              │
    └──────────────┴────────► core
```

As features não dependem umas das outras. O shell é o único que conhece todas.

## Comandos

> **Chaves e segredos não ficam no repositório.** Antes de rodar, copie
> `config/firebase.web.example.json` para `config/firebase.web.json` (ignorado
> pelo git) e preencha. Ative o hook de pre-commit uma vez por clone com
> `git config core.hooksPath .githooks`: ele bloqueia segredos e, quando o commit
> toca código, roda os testes de unidade/widget **e o E2E do login** (alguns
> minutos; `SHOPFLOW_SKIP_TESTS=1` pula só os testes, nunca a varredura). Guia completo e checklist do console:
> [docs/seguranca/chaves-de-api.md](docs/seguranca/chaves-de-api.md).

| Ação | Comando |
|---|---|
| Instalar dependências | `flutter pub get` |
| Rodar no navegador | `flutter run -d chrome --dart-define-from-file=config/firebase.web.json` (porta 5050, fixa no `web_dev_config.yaml`) |
| Trocar a API | acrescente `--dart-define=API_BASE_URL=https://...` ao comando acima |
| Analisar | `flutter analyze` |
| Formatar | `dart format .` |
| Testar tudo (unidade/widget + hook + **E2E do login**) | `bash tool/test_all.sh` ou `.\tool\test_all.ps1` (E2E exige firebase-tools, Java e patrol_cli) |
| Testar sem o E2E | `bash tool/test_all.sh --skip-e2e` ou `.\tool\test_all.ps1 -SkipE2E` |
| Testar com cobertura | `bash tool/test_all.sh --coverage` |
| Gerar código JSON (em uma feature) | `dart run build_runner build -d` |
| Testes E2E | `patrol test --device chrome` (requer `dart pub global activate patrol_cli`) |
| Testes E2E do login (emulador) | `.\tool\e2e_login_emulator.ps1` ou `bash tool/e2e_login_emulator.sh` |
| Testes E2E do login (Firebase real) | `.\tool\e2e_login.ps1` ou `bash tool/e2e_login.sh` (cenários e configuração do usuário de teste em [docs/testes/cenarios-login.md](docs/testes/cenarios-login.md)) |
| Build de produção | `flutter build web --release --dart-define-from-file=config/firebase.web.json` |

## Serviços externos

| Responsabilidade | Serviço | Observações |
|---|---|---|
| **Identidade** (login, sessão, token) | Firebase Authentication, projeto `shopflow-f6589` | E-mail/senha e Google. Valores injetados no build a partir de `config/firebase.web.json` (local) ou dos secrets `FIREBASE_*` (CI); veja [docs/seguranca/chaves-de-api.md](docs/seguranca/chaves-de-api.md) |
| **Dados da loja** (produtos, carrinhos) | [DummyJSON](https://dummyjson.com) | API pública e gratuita, sem cadastro. Escritas (POST/PUT) são simuladas e não persistem |

- O **login da DummyJSON (`/auth/*`) não é usado**. O Firebase é a única
  fonte de identidade, para evitar duas sessões concorrentes.
- Os endpoints de dados da DummyJSON são públicos e não precisam de token.
  O token do Firebase só deve ser enviado a APIs que saibam validá-lo, como um
  backend próprio ou Cloud Functions. Para isso, injete um `TokenStorage`
  e um `TokenRefresher` baseados no Firebase em `configureDependencies`.
- A URL da API de dados é configurável:
  `--dart-define=API_BASE_URL=...` (padrão: `https://dummyjson.com`).

## Infraestrutura de rede (core)

`DioFactory` monta o cliente com a cadeia de interceptors:

1. **AuthInterceptor** (`QueuedInterceptor`): anexa `Authorization: Bearer`.
   Em `401`, renova a sessão via `TokenRefresher` (uma renovação por vez,
   mesmo com requisições concorrentes) e refaz a requisição. Se a renovação
   falhar, limpa os tokens e chama `onSessionExpired`.
2. **RetryInterceptor**: refaz métodos idempotentes em timeout, queda de
   conexão ou 5xx, com backoff exponencial (até 3 tentativas).
3. **LogInterceptor**: apenas em debug.

O `TokenRefresher` e o `TokenStorage` são abstrações. O futuro microfrontend
de autenticação fornecerá as implementações.
