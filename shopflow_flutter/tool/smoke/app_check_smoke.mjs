// Teste de fumaça do site publicado: login com App Check.
//
// Abre o site num Chromium headless, tenta entrar com credenciais FALSAS e
// confere, na ordem:
//   1. a tela de login aparece;
//   2. o App Check troca o token do reCAPTCHA Enterprise (HTTP 200);
//   3. a chamada de login ao Firebase leva o cabeçalho X-Firebase-AppCheck;
//   4. o Firebase responde INVALID_LOGIN_CREDENTIALS (chave e restrições OK);
//   5. o app mostra "E-mail ou senha incorretos.";
//   6. um login SEM token do App Check é recusado (enforcement ligado).
//
// Uso: node tool/smoke/app_check_smoke.mjs <url> [pasta-dos-prints]
// Sai com código 0 se tudo passar e 1 se algo falhar.
//
// Segurança: não imprime chaves nem tokens (só URLs sem query string, códigos
// HTTP e mensagens de erro do Firebase). As credenciais usadas são fictícias.
import { randomUUID } from 'node:crypto';
import { mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { chromium } from 'playwright';

const url = process.argv[2];
const outDir = process.argv[3] ?? 'smoke-output';
if (!url) {
  console.error('Uso: node app_check_smoke.mjs <url> [pasta-dos-prints]');
  process.exit(2);
}
mkdirSync(outDir, { recursive: true });

const FAKE_EMAIL = 'teste.fumaca@example.com';
// Gerada a cada execução: nenhuma senha (nem fictícia) fica escrita no código.
const fakePassword = randomUUID();
const EXPECTED_ERROR = 'E-mail ou senha incorretos.';

const strip = (u) => u.split('?')[0];
const results = [];
const check = (name, ok, detail = '') => {
  results.push({ name, ok });
  console.log(`${ok ? '✓' : '✗'} ${name}${detail ? ` (${detail})` : ''}`);
};

const browser = await chromium.launch({ headless: true });
const page = await browser.newPage({ viewport: { width: 1000, height: 700 } });

let exchangeStatus = null;
let exchangeError = '';
let loginHadAppCheck = null;
let loginUrl = null;
let loginStatus = null;
let loginError = '';

page.on('request', (req) => {
  if (req.url().includes('identitytoolkit.googleapis.com') && req.method() === 'POST') {
    loginHadAppCheck = Boolean(req.headers()['x-firebase-appcheck']);
    loginUrl = req.url(); // tem a chave na query: nunca é impresso
  }
});
page.on('response', async (res) => {
  const u = res.url();
  const readError = async () => {
    try {
      return (await res.json())?.error?.message ?? '';
    } catch {
      return '';
    }
  };
  if (u.includes('firebaseappcheck.googleapis.com') && u.includes(':exchange')) {
    exchangeStatus = res.status();
    if (res.status() >= 400) exchangeError = await readError();
    console.log(`  ← ${res.status()} ${strip(u).split('/').pop()}`);
  } else if (u.includes('identitytoolkit.googleapis.com')) {
    loginStatus = res.status();
    loginError = await readError();
    console.log(`  ← ${res.status()} ${strip(u).split('/').pop()} ${loginError}`);
  }
});

try {
  // 1. Tela de login. O Chromium headless às vezes demora a iniciar o WebGL
  //    por software: recarrega até 3 vezes.
  let ready = false;
  for (let attempt = 1; attempt <= 3 && !ready; attempt++) {
    const sep = url.includes('?') ? '&' : '?';
    await page.goto(`${url}${sep}fumaca=${Date.now()}`, { waitUntil: 'load' });
    try {
      await page.waitForSelector('flutter-view', { timeout: 30000 });
      await page.waitForTimeout(4000);
      // Liga a árvore de acessibilidade do Flutter: os campos viram elementos
      // com rótulo, e a busca não depende de coordenadas.
      await page.locator('flt-semantics-placeholder').dispatchEvent('click');
      await page.getByRole('textbox', { name: /E-mail/ }).waitFor({ timeout: 15000 });
      ready = true;
    } catch {
      console.log(`  tentativa ${attempt}: a tela de login não apareceu`);
    }
  }
  check('a tela de login aparece', ready);

  if (ready) {
    await page.getByRole('textbox', { name: /E-mail/ }).click();
    await page.keyboard.type(FAKE_EMAIL);
    await page.getByRole('textbox', { name: /Senha/ }).click();
    await page.keyboard.type(fakePassword);
    await page.getByRole('button', { name: 'Entrar', exact: true }).click();

    // 5. A mensagem (SnackBar, some em ~4 s) aparece depois das chamadas.
    let errorShown = false;
    try {
      // A camada de acessibilidade do Flutter é transparente sobre o canvas e
      // não conta como "visível" para os seletores do Playwright: procura o
      // texto direto no DOM.
      await page.waitForFunction(
        (text) => document.body.innerText.includes(text) ||
          [...document.querySelectorAll('span, flt-semantics')].some(
            (el) => el.textContent?.includes(text),
          ),
        EXPECTED_ERROR,
        { timeout: 30000, polling: 250 },
      );
      errorShown = true;
    } catch {
      /* avaliado abaixo */
    }
    await page.screenshot({ path: join(outDir, 'login.png') });

    check(
      'o App Check troca o token do reCAPTCHA Enterprise',
      exchangeStatus === 200,
      exchangeStatus === null ? 'nenhuma troca observada' : `HTTP ${exchangeStatus} ${exchangeError}`,
    );
    check(
      'o login leva o cabeçalho X-Firebase-AppCheck',
      loginHadAppCheck === true,
      loginHadAppCheck === null ? 'nenhuma chamada de login' : '',
    );
    check(
      'o Firebase responde INVALID_LOGIN_CREDENTIALS',
      loginStatus === 400 && loginError === 'INVALID_LOGIN_CREDENTIALS',
      `HTTP ${loginStatus} ${loginError}`,
    );
    check(`o app mostra "${EXPECTED_ERROR}"`, errorShown);

    // 6. A mesma chamada, mas sem o cabeçalho X-Firebase-AppCheck: com o
    //    enforcement ligado no console, o Firebase recusa com 401.
    let bypassStatus = null;
    let bypassError = '';
    if (loginUrl) {
      const res = await page.request.post(loginUrl, {
        headers: { Referer: `${new URL(url).origin}/` },
        data: { email: FAKE_EMAIL, password: randomUUID(), returnSecureToken: true },
      });
      bypassStatus = res.status();
      bypassError = (await res.json().catch(() => ({})))?.error?.message ?? '';
    }
    check(
      'um login sem token do App Check é recusado',
      bypassStatus === 401 && bypassError.includes('App Check'),
      `HTTP ${bypassStatus} ${bypassError}`,
    );
  }
} catch (error) {
  check('execução sem erros inesperados', false, error.message.slice(0, 200));
} finally {
  await page.screenshot({ path: join(outDir, 'final.png') }).catch(() => {});
  await browser.close();
}

const failed = results.filter((r) => !r.ok).length;
console.log(`\n${results.length - failed} passaram, ${failed} falharam`);
process.exit(failed === 0 ? 0 : 1);
