# Cenários de teste: Login

Plano de testes automatizados da tela de login (`/entrar`, microfrontend
`features/auth`). Os cenários E2E rodam no app real, no Chrome, de duas
formas:

| Modo | Contra | Usuário | Comando |
|---|---|---|---|
| **Emulador** (recomendado, usado no dia a dia e no CI) | Firebase Auth Emulator local, descartável | gerado, em `patrol_test/e2e.emulator.env.json` | `.\tool\e2e_login_emulator.ps1` |
| **Firebase real** (validação final) | projeto `shopflow-f6589` | `email.teste@email.com`, em `patrol_test/e2e.env.json` | `.\tool\e2e_login.ps1` |

| Item | Onde fica |
|---|---|
| Cenários E2E (patrol) | `patrol_test/login_test.dart` |
| Page Object e preparação do app | `patrol_test/helpers/app_harness.dart` |
| Credenciais do usuário de teste (local, **fora do git**) | `patrol_test/e2e.env.json` |
| Modelo das credenciais | `patrol_test/e2e.env.example.json` |
| Script: emulador | `tool/e2e_login_emulator.ps1` ou `tool/e2e_login_emulator.sh` |
| Credenciais do usuário do emulador (versionadas: só valem no emulador) | `patrol_test/e2e.emulator.env.json` |
| Script: Firebase real | `tool/e2e_login.ps1` ou `tool/e2e_login.sh` |

## Modo emulador

O script sobe o **Firebase Auth Emulator** (`firebase.json` → `emulators`,
porta 9099), cria nele o usuário de `patrol_test/e2e.emulator.env.json`,
roda os 7 cenários e derruba o emulador. O app só usa o emulador quando
recebe `AUTH_EMULATOR_HOST` (definido nesse mesmo arquivo); sem ele, fala com
o Firebase real.

Pré-requisitos, uma vez por máquina: Node.js, `npm i -g firebase-tools`,
Java (exigido pelo emulador) e `dart pub global activate patrol_cli`. No
`.sh`, também `jq`.

Vantagens: não toca o projeto real, não sofre bloqueio por excesso de
tentativas, cada execução começa do zero e não precisa de segredo.

### No CI

- **GitHub Actions** (principal): job `e2e` de
  `.github/workflows/shopflow.yml`, em todo push e pull request. O deploy no
  GitHub Pages só acontece se ele passar. O relatório fica no artefato
  `e2e-report` por 7 dias, mesmo se o job falhar.
- **GitLab CI** (espelho opcional): job `e2e_login` do `.gitlab-ci.yml`.

Os dois rodam `bash tool/e2e_login_emulator.sh`, instalando antes Java 21,
Node.js, `firebase-tools`, `patrol_cli` e o Chromium do Playwright. O
navegador roda em modo headless (o script detecta `CI=true`).

## Usuário de teste (Firebase real)

- Conta de **e-mail e senha** cadastrada no Firebase, em
  **Authentication → Users**. O e-mail usado hoje é `email.teste@email.com`.
- A senha **não** fica no código nem neste documento: ela é lida de
  `patrol_test/e2e.env.json`, que o git ignora. Para configurar em outra
  máquina, copie o modelo e preencha:

  ```json
  { "E2E_EMAIL": "<e-mail do usuário de teste>", "E2E_PASSWORD": "<senha>" }
  ```

- Sem esse arquivo, os cenários 6 e 7 são **pulados** (não falham).
- O e-mail de teste do emulador (`e2e.usuario@example.com`) é outro usuário,
  que só existe no emulador.

## Cenários

Formato: **Dado** (pré-condição) / **Quando** (ação) / **Então** (resultado).
Todos começam com o app aberto e **sem sessão**, na tela de login.

### 1. Campos vazios mostram as validações
- **Quando** clico em **Entrar** sem preencher nada
- **Então** vejo "Informe seu e-mail." e "Informe sua senha." e continuo no login

### 2. E-mail com formato inválido é recusado
- **Quando** informo `nome-sem-arroba`, uma senha qualquer e clico em **Entrar**
- **Então** vejo "Informe um e-mail válido." e continuo no login

### 3. Mostrar/ocultar a senha
- **Dado** que digitei uma senha
- **Então** o valor aparece oculto
- **Quando** clico no ícone **Mostrar senha** → **então** o valor aparece
- **Quando** clico em **Ocultar senha** → **então** volta a ficar oculto

### 4. "Esqueceu sua senha?" sem e-mail
- **Quando** clico em **Esqueceu sua senha?** com o e-mail vazio
- **Então** vejo "Informe seu e-mail." e **não** vejo erro no campo de senha

### 5. "Esqueceu sua senha?" com e-mail
- **Dado** que informei `ninguem@example.com` (domínio reservado: nenhum
  e-mail real é enviado)
- **Quando** clico em **Esqueceu sua senha?**
- **Então** vejo a confirmação "…enviaremos um link para redefinir a senha."
  A mensagem é a mesma para contas existentes ou não, para não revelar quais
  e-mails estão cadastrados.

### 6. Senha incorreta *(usa o usuário de teste)*
- **Quando** entro com o e-mail do usuário de teste e uma senha errada
- **Então** vejo "E-mail ou senha incorretos." e continuo no login

### 7. Login com sucesso, tema e saída *(usa o usuário de teste)*
- **Quando** entro com o e-mail e a senha corretos
- **Então** vou para a home, que mostra "Você entrou com e-mail e senha" e
  "Tema aplicado: Ametista", e a cor de marca é a do tema **Ametista**
- **Quando** clico em **Sair**
- **Então** volto para a tela de login (tema base)

## Como executar

```powershell
.\tool\e2e_login_emulator.ps1     # emulador (Windows)
bash tool/e2e_login_emulator.sh   # emulador (Git Bash / Linux / macOS)
.\tool\e2e_login.ps1              # Firebase real (Windows)
bash tool/e2e_login.sh            # Firebase real (Git Bash / Linux / macOS)
```

Ou diretamente, contra o Firebase real:

```bash
patrol test --device chrome -t patrol_test/login_test.dart \
  --dart-define-from-file=patrol_test/e2e.env.json
```

O relatório é gerado em `playwright-report/` (ignorado pelo git).

### Dentro do fluxo de testes

O E2E (modo emulador) já faz parte de:

- `tool/test_all.ps1` / `tool/test_all.sh`: roda depois dos testes de unidade
  e widget; `-SkipE2E` / `--skip-e2e` pula (o CI usa isso no job `test`, pois
  o job `e2e` já o executa);
- hook `.githooks/pre-commit`: quando o commit toca código, roda o
  `test_all` completo (unidade + widget + E2E) e bloqueia o commit se falhar.
  `SHOPFLOW_SKIP_TESTS=1` pula só os testes (nunca a varredura de segredos).

## Cuidados

- **Firebase real:** muitas senhas erradas seguidas (cenário 6) fazem o Firebase bloquear
  temporariamente a conta: o login passa a responder "Muitas tentativas…".
  Aguarde alguns minutos antes de repetir.
- **Firebase real:** o cenário 7 depende de o login por **E-mail/senha**
  estar habilitado em **Authentication → Sign-in method**.
- O login pelo **Google** não tem cenário E2E: ele abre o pop-up do Google,
  que não pode ser automatizado de forma confiável. Ele é coberto pelos
  testes de widget e de unidade (ver abaixo).

## Testes complementares (sem navegador)

Rodam com `bash tool/test_all.sh` e não usam o Firebase real.

| Camada | Arquivo | O que cobre |
|---|---|---|
| Tela | `features/auth/test/presentation/pages/login_view_test.dart` | ordem dos elementos, validações, mostrar/ocultar senha, botão do Google, "Esqueceu sua senha?", SnackBar de erro, botões desabilitados durante o login |
| Cubit | `features/auth/test/presentation/cubits/login_cubit_test.dart` | estados de sucesso, falha, cancelamento do Google, redefinição e cliques repetidos |
| Repositório | `features/auth/test/data/repositories/firebase_auth_repository_test.dart` | tradução dos erros do Firebase para mensagens em pt-BR |
| Sessão | `features/auth/test/data/datasources/firebase_sign_in_method_source_test.dart` | forma de login lida do token (e-mail ou Google) |
| Rotas | `test/app/session/session_redirect_test.dart` | splash, proteção de rotas e destino preservado |
| Tema | `test/app/theme/theme_cubit_test.dart` | e-mail → Ametista, Google → Oceano |

## Histórico de execuções

| Data | Cenários | Resultado |
|---|---|---|
| 2026-12-01 | Firebase real, 1 a 5 (sem credenciais; 6 e 7 pulados) | ✅ 5 aprovados, 2 pulados |
| 2026-12-01 | Emulador, 1 a 7 | ✅ 7 aprovados |

## Verificação visual (teste de widget, não E2E)

Coberta por `features/auth/test/presentation/widgets/login_brand_header_test.dart`
e `login_view_test.dart`.

### A. Cabeçalho da marca
- **Dado** a tela de login
- **Então** acima do cartão, centralizados, vejo a logo SVG do ShopFlow e,
  8 px abaixo, o nome "ShopFlow" ("Shop" + "Flow" em `#74B816`); o antigo
  título "Entrar" não existe mais (só o botão)
- **Tema claro:** a logo fica sem fundo e "Shop" usa a cor do texto do tema
- **Tema escuro:** a logo ganha fundo branco e "Shop" fica branco

