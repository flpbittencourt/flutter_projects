# Chaves de API e segredos no ShopFlow

**Regra do projeto: nenhuma chave, token, senha ou credencial é versionada.**
Valores reais ficam em arquivos locais ignorados pelo git ou nos secrets do CI.

## 1. Incidente de 02/12/2026

A chave web do Firebase (`apiKey`) estava escrita em `lib/firebase_options.dart`
desde o commit `501b04b` e foi enviada ao GitHub. O arquivo agora lê os valores
de variáveis de compilação, mas **a chave antiga continua no histórico do git**.
Por isso ela precisa ser **substituída e revogada** (seções 2.A a 2.C).

## 2. Checklist do console

Siga na ordem. Revogar a chave antiga antes de publicar a nova derruba o login
do site.

### A. Criar uma chave nova e restrita (Google Cloud Console)

- [ ] Abra <https://console.cloud.google.com/apis/credentials> e selecione o projeto `shopflow-f6589`.
- [ ] *Criar credenciais → Chave de API*. Renomeie para `ShopFlow Web (restrita)`.
- [ ] Em **Restrições de aplicativo**, escolha *Sites (referenciadores HTTP)* e adicione só estes endereços:
  - `https://flpbittencourt.github.io/*` (site publicado; **sem o caminho**: em chamadas para outros domínios o navegador envia só a origem, sem `/flutter_projects/`, e uma regra com caminho bloqueia o login)
  - `https://shopflow-f6589.firebaseapp.com/*` (tela do login com Google, que usa a chave)
  - `http://localhost:5050/*` (desenvolvimento; a porta fica fixa no `web_dev_config.yaml`)
- [ ] Em **Restrições de API**, escolha *Restringir chave* e marque só:
  - `Identity Toolkit API`
  - `Token Service API`
  - `Firebase App Check API` (troca do token do App Check; sem ela, a troca falha com `API_KEY_SERVICE_BLOCKED`)

  Ao adotar outro serviço do Firebase, libere só a API dele (Firestore → `Cloud Firestore API`; Analytics → `Firebase Installations API`).
- [ ] Salve. As restrições levam até 5 minutos para valer.

### B. Trocar a chave em todos os lugares

- [ ] **Local:** atualize `FIREBASE_API_KEY` em `config/firebase.web.json`.
- [ ] **GitHub:** em *Settings → Secrets and variables → Actions → New repository secret*, crie:

  | Secret | Valor (Console do Firebase → Configurações do projeto → app web) |
  |---|---|
  | `FIREBASE_API_KEY` | a chave **nova** do passo A |
  | `FIREBASE_APP_ID` | `appId` |
  | `FIREBASE_MESSAGING_SENDER_ID` | `messagingSenderId` |
  | `FIREBASE_PROJECT_ID` | `projectId` |
  | `FIREBASE_AUTH_DOMAIN` | `authDomain` |
  | `FIREBASE_STORAGE_BUCKET` | `storageBucket` |
  | `FIREBASE_MEASUREMENT_ID` | `measurementId` (opcional) |

- [ ] **GitLab (se espelhar):** crie as mesmas variáveis em *Settings → CI/CD → Variables*, marcando *Masked* e *Protected*.
- [ ] Publique (push na `main`) e teste no site o login por e-mail e por Google.
- [ ] Teste localmente: `flutter run -d chrome --dart-define-from-file=config/firebase.web.json`.

### C. Revogar a chave exposta

- [ ] Em *APIs e serviços → Credenciais*, exclua a chave antiga (normalmente `Browser key (auto created by Firebase)`). Faça isso **só depois** de confirmar o passo B.
- [ ] Em *Security → Secret scanning* no GitHub, feche qualquer alerta da chave antiga como **Revoked**.

### D. Firebase Authentication

- [ ] *Authentication → Settings → Authorized domains*: mantenha só `localhost`, `shopflow-f6589.firebaseapp.com` e `flpbittencourt.github.io`. Remova o resto.
- [ ] *Sign-in method*: desative os provedores que o app não usa.
- [ ] *Settings → User actions*: ative a **proteção contra enumeração de e-mails**.

### E. App Check (bloqueia chamadas de fora do app)

Usa o reCAPTCHA Enterprise, que agora se chama **Google Cloud Fraud Defense**, no
nível **Essentials**. Ele é gratuito até 10 mil avaliações por mês, e sem conta de
faturamento as requisições acima disso falham, sem gerar cobrança. O reCAPTCHA v3
clássico não é mais aceito em cadastros novos do App Check.

- [ ] No Google Cloud, em *Security → reCAPTCHA*, crie uma chave do tipo **Website**, com integração por **pontuação**, para os domínios `flpbittencourt.github.io` e `localhost`. Não ative recursos pagos.
- [ ] A **site key** é pública. Coloque-a em `FIREBASE_APP_CHECK_SITE_KEY`, no `config/firebase.web.json` e no secret do CI. A **secret key** não é usada pelo App Check: não a coloque em lugar nenhum.
- [ ] *App Check → Apps → app web*: registre com **reCAPTCHA Enterprise** e a site key.
- [ ] Inclua a `Firebase App Check API` nas restrições da chave de API (passo A).
- [x] Observe as métricas por alguns dias e só então ative a **aplicação obrigatória** em *Authentication* (*APIs → Authentication → ⋮ → Enforce*). Ativada em 02/12/2026. A regra levou cerca de 10 minutos para valer em todos os servidores; durante esse tempo, parte das chamadas sem token ainda era aceita. Para desfazer: *⋮ → Unenforce*.

#### Token de debug do teste de fumaça (CI)

O reCAPTCHA dá nota de robô ao Chromium headless dos runners do GitHub (IP de
data center, sem GPU, `navigator.webdriver`) e a troca falha com
`App attestation failed`. O teste de fumaça usa então um **token de debug**, que
faz o App Check aceitar aquele navegador sem consultar o reCAPTCHA. Para os
visitantes do site nada muda.

- [x] *App Check → Apps → app web → ⋮ → Gerenciar tokens de debug*: token `CI smoke` criado em 07/12/2026.
- [x] Secret `FIREBASE_APPCHECK_DEBUG_TOKEN` no GitHub. Só o job `smoke` o recebe, e o script nunca o imprime.
- [ ] **O token é uma credencial**: quem o tem passa pelo App Check. Nunca o coloque em arquivo, chat ou log. Se vazar, apague-o na mesma tela do console (vale na hora), crie outro e atualize o secret.
- Para rodar o teste localmente com o token: defina `FIREBASE_APPCHECK_DEBUG_TOKEN` só na sessão do terminal. Sem a variável, o teste exercita o reCAPTCHA de verdade, que também pode recusar depois de muitas execuções seguidas.

### F. Custos e alertas

- [ ] No plano Blaze, crie um orçamento com alertas em *Faturamento → Orçamentos e alertas* (50 %, 90 % e 100 %). No plano Spark não há cobrança.

### G. GitHub

- [ ] *Settings → Advanced Security*: ative **Secret scanning** e **Push protection**. Pushes com chaves conhecidas passam a ser recusados pelo próprio GitHub.

### H. Opcional: limpar o histórico

Revogar a chave (passo C) já a torna inútil. Remover do histórico só deixa o
repositório limpo. Isso **reescreve todos os commits e exige force push**. Só
faça com o repositório sem outros colaboradores e com um backup:

```bash
pip install git-filter-repo
git filter-repo --replace-text <(echo 'CHAVE_ANTIGA==>REMOVIDA')
git push --force --all
```

## 3. Como o projeto trata chaves agora

| Camada | O que faz |
|---|---|
| `lib/firebase_options.dart` | Não tem valores. Lê `FIREBASE_*` com `String.fromEnvironment` e falha com mensagem clara se faltar algum. |
| `config/firebase.web.json` | Valores locais. **Ignorado pelo git.** O modelo é `config/firebase.web.example.json`. |
| Secrets do CI | O job de build gera o arquivo no runner, compila e apaga o arquivo. |
| `.gitignore` | Ignora `config/*.json`, `.env*`, `*.pem`, `*.jks`, contas de serviço, `google-services.json` etc. |
| `.githooks/pre-commit` | Bloqueia o commit se encontrar chaves (Google, AWS, GitHub, GitLab, Slack, OpenAI/Anthropic, Stripe, chaves privadas) ou arquivos de segredo. Usa o **gitleaks** quando instalado. |
| Gitleaks no CI | Varre os arquivos e os commits novos a cada push (seção 5). |
| E2E com emulador | Usa valores **fictícios** (`patrol_test/e2e.emulator.env.json`). Nenhuma chave real é necessária. |

### Configuração em cada clone

```bash
git config core.hooksPath .githooks          # ativa o bloqueio de segredos
cp config/firebase.web.example.json config/firebase.web.json   # e preencha
winget install Gitleaks.Gitleaks             # opcional: verificação completa
```

**Não rode `flutterfire configure`.** Ele reescreve `lib/firebase_options.dart`
com as chaves em texto puro. Se precisar rodar, copie os valores gerados para
`config/firebase.web.json` e restaure o arquivo com
`git restore lib/firebase_options.dart`.

### Sobre a chave web do Firebase

Num app web, toda configuração usada pelo navegador acaba no JavaScript
publicado. Tirar a chave do repositório impede vazamento pelo código-fonte, mas
**quem protege o projeto são as restrições da chave, as Security Rules e o App
Check** (seção 2).

Segredos de servidor nunca entram no app, nem por `--dart-define`. Isso vale
para contas de serviço, Admin SDK, chaves de APIs pagas e chaves de pagamento.
Eles ficam num backend (por exemplo, Cloud Functions lendo do Secret Manager), e
o app chama esse backend.

## 4. Regras para toda chave nova

1. Classifique a chave antes de usar:
   - **Pública por natureza** (Firebase web, site key do reCAPTCHA, chave de mapas no navegador): entra por `--dart-define` e **sempre com restrição** de domínio e de API no console.
   - **Secreta** (servidor, pagamento, admin, chave de API paga): **só no backend**, lida de um gerenciador de segredos.
2. Coloque o valor em `config/<nome>.json` (ignorado) e crie `config/<nome>.example.json` com valores fictícios.
3. No CI, use secrets **mascarados**. Nunca dê `echo` no valor e nunca o envie como artefato.
4. Use uma chave por ambiente (dev, produção), com o menor escopo possível.
5. Programe a troca periódica das chaves secretas.
6. Nunca use `git commit --no-verify` para passar pelo bloqueio. Se for falso positivo, ajuste o `.gitleaks.toml`.

## 5. Proteções no CI

**GitHub (`.github/workflows/shopflow.yml`)**
- Job `secrets`: instala o gitleaks (com o download conferido por checksum) e varre os arquivos do repositório e os commits novos do push ou do PR. O `deploy` depende dele.
- Job `build`: monta `config/firebase.web.json` a partir dos secrets `FIREBASE_*`, compila com `--dart-define-from-file` e apaga o arquivo. Se faltar um secret obrigatório, falha com mensagem clara.
- PRs vindos de forks não recebem secrets, então o build deles falha. Isso é esperado.

**GitLab (`.gitlab-ci.yml`)**
- Estágio `secrets` com o job `gitleaks`, na imagem oficial com versão fixa.
- `build_web` e `pages` conferem as variáveis `FIREBASE_*` e as passam como `--dart-define`. Cadastre-as como *Masked* e *Protected*.

**Exceções do gitleaks (`.gitleaks.toml`):** só os modelos `*.example.json` e o
usuário descartável do emulador (`patrol_test/e2e.emulator.env.json`). Nenhum
desses arquivos pode receber credenciais reais.

## 6. Testes que protegem esta política

Rodam com `bash tool/test_all.sh` (ou `.	ool	est_all.ps1`) e no job `test` do CI.

| Arquivo | O que garante |
|---|---|
| `test/app/config/firebase_web_config_test.dart` | Conversão para `FirebaseOptions`, ausência de cada valor obrigatório, valores com espaços e o `toString` sem a chave. |
| `test/app/bootstrap_test.dart` (mocktail) | Com config completa, o Firebase é inicializado uma vez antes do app. Sem config, nada de tela branca: aparece o motivo, e o Firebase e o app não são iniciados. Se o Firebase falhar, aparece uma tela de erro, e a chave não vai para a tela nem para os logs. |
| `test/app/pages/config_error_app_test.dart` | Tela de erro legível, copiável e sem overflow em telas estreitas. |
| `test/security/secrets_policy_test.dart` | Nenhuma chave, token ou chave privada nos arquivos versionados. Também confere o `.gitignore`, o modelo de config, o E2E com valores fictícios, o `launch.json` e o `web_dev_config.yaml` na porta liberada, a regra de site **sem caminho** no checklist e os secrets no CI. |
| `tool/smoke/app_check_smoke.mjs` (job `smoke` do CI, depois do deploy) | No site publicado, tenta um login com credenciais fictícias e confere a troca de token do App Check (HTTP 200), o cabeçalho na chamada de login, a resposta `INVALID_LOGIN_CREDENTIALS`, a mensagem na tela e, por fim, que o mesmo login **sem** o token é recusado com 401 (prova de que a aplicação obrigatória está ligada). No CI, usa o token de debug do App Check (`FIREBASE_APPCHECK_DEBUG_TOKEN`) e exige a troca `exchangeDebugToken`. O cabeçalho `X-Firebase-AppCheck` vai **mesmo quando a troca falha**, porque o SDK manda um token substituto: por isso o teste confere o HTTP 200 da troca. Para rodar localmente: `cd tool/smoke && npm ci && npx playwright install chromium && node app_check_smoke.mjs <url>`. |
| `tool/test_pre_commit.sh` | O hook bloqueia chaves, tokens, chaves privadas, `config/*.json`, `.env` e keystores, e permite os modelos e a remoção de chaves antigas. |

## 7. Se uma chave vazar

1. **Revogue ou troque a chave na hora**, no console do provedor. Apagar o commit não basta.
2. Atualize o arquivo local e os secrets do CI. Publique e confira.
3. Veja nos logs do provedor se houve uso indevido.
4. Feche os alertas (GitHub secret scanning) como *Revoked*.
5. Registre aqui o que aconteceu e o que mudou para não se repetir.
