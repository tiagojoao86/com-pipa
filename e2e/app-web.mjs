// Teste de navegador: portal + app Flutter web dentro dele (docs/APP_WEB_PLANO.md).
// Precisa do stack rodando com o perfil dev (contas ana/bruno) e do Chrome:
//   cd e2e && npm ci && npm run app-web
//   E2E_URL=http://localhost:8088 E2E_CHROME=/usr/bin/google-chrome npm run app-web
import puppeteer from 'puppeteer-core';

const BASE = process.env.E2E_URL ?? 'http://localhost:8088';
const CHROME = process.env.E2E_CHROME ?? '/usr/bin/google-chrome';
const PASSWORD = 'senha1234';

const failures = [];
const check = (ok, what) => {
  console.log(`${ok ? '✓' : '✗'} ${what}`);
  if (!ok) failures.push(what);
};
const wait = (ms) => new Promise((r) => setTimeout(r, ms));

const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox'] });
try {
  const page = await browser.newPage();
  await page.setViewport({ width: 1440, height: 900 });

  const cspViolations = [];
  page.on('console', (m) => {
    if (m.text().includes('Content Security Policy')) cspViolations.push(m.text());
  });
  const responses = [];
  page.on('response', (r) => responses.push([r.request().method(), new URL(r.url()).pathname, r.status()]));
  // Privacidade: nada sai para outro servidor (fontes do Google passam pelo nginx)
  const external = new Set();
  page.on('request', (r) => {
    const url = new URL(r.url());
    if (url.protocol.startsWith('http') && url.origin !== new URL(BASE).origin) external.add(url.host);
  });
  // Registra as falas do app (o teste não tem som)
  await page.evaluateOnNewDocument(() => {
    if (!location.pathname.startsWith('/app/')) return;
    window.__falas = [];
    speechSynthesis.speak = (u) => window.__falas.push(u.text);
  });

  // ── Login no portal ─────────────────────────────────────────
  await page.goto(`${BASE}/entrar`, { waitUntil: 'networkidle0' });
  await page.type('input[type=email]', 'ana@pipa.dev');
  await page.type('input[formcontrolname=password]', PASSWORD);
  await page.click('button[type=submit]');
  await page.waitForSelector('.card', { timeout: 15000 });
  check(true, 'login no portal');

  // Uma prancha da Ana com botão na primeira posição, e uma em que ela é leitora
  const boards = await page.evaluate(async () => {
    const list = await (await fetch('/api/v1/boards')).json();
    const full = await Promise.all(list.map(async (b) => (await fetch(`/api/v1/boards/${b.id}`)).json()));
    return full;
  });
  const own = boards.find((c) => {
    if (c.board.role !== 'OWNER' || c.pages.length === 0) return false;
    const first = [...c.pages].sort((a, b) => a.sortOrder - b.sortOrder)[0];
    return c.buttons.some((b) => b.pageId === first.id && b.subPageIndex === 0 && b.gridRow === 0 && b.gridCol === 0 && b.actionVocalize);
  });
  const viewer = boards.find((c) => c.board.role === 'VIEWER');
  check(!!own, 'existe prancha da Ana com botão na 1ª posição (crie uma no app se faltar)');
  if (!own) throw new Error('sem prancha para testar');

  // ── App dentro da página da prancha ─────────────────────────
  await page.goto(`${BASE}/pranchas/${own.board.id}`, { waitUntil: 'networkidle0' });
  check((await page.$eval('h1', (h) => h.textContent.trim())) === own.board.title, 'título da prancha no portal');
  const frameEl = await page.waitForSelector('iframe.app-frame');
  const frame = await frameEl.contentFrame();
  await frame.waitForFunction(() => !document.getElementById('carregando'), { timeout: 60000 });
  check(true, 'app web carregou (primeiro quadro do Flutter)');
  await wait(3000); // sync inicial

  const ok = (method, path) => responses.some(([m, p, s]) => m === method && p === path && s < 300);
  check(ok('POST', '/api/v1/auth/session/token'), 'app entrou com a sessão do portal');
  check(ok('GET', '/api/v1/sync/changes'), 'sync do app respondeu');
  if (own.buttons.some((x) => (x.imageRef ?? '').startsWith('assets/image-bank/'))) {
    check(responses.some(([, p, s]) => p.startsWith('/image-bank/') && s < 400), 'pictogramas pelo nginx (WebP)');
  }
  check((await frame.evaluate(async () => (await navigator.serviceWorker.getRegistrations()).length)) === 0, 'sem service worker');

  // Toca no botão da 1ª posição, calculando o lugar como o app desenha a grade
  const box = await frameEl.boundingBox();
  const b = own.board;
  const first = [...own.pages].sort((x, y) => x.sortOrder - y.sortOrder)[0];
  const cols = first.layoutCols ?? b.defaultLayoutCols;
  const rows = first.layoutRows ?? b.defaultLayoutRows;
  const gridLeft = box.x;
  const gridWidth = b.showSidebar ? box.width - box.width / (cols + 1) : box.width;
  const gridTop = box.y + 48 + (b.showActivityBar ? 80 : 0); // barra do topo + barra de frase
  const gridHeight = box.y + box.height - gridTop;
  const target = own.buttons.find((x) => x.pageId === first.id && x.subPageIndex === 0 && x.gridRow === 0 && x.gridCol === 0);
  await page.mouse.click(gridLeft + gridWidth / cols / 2, gridTop + gridHeight / rows / 2);
  await wait(800);
  const spoken = await frame.evaluate(() => window.__falas);
  check(spoken.includes(target.textTts || target.textDisplay), `tocar em "${target.textDisplay}" fala o texto`);

  // ── Leitor ──────────────────────────────────────────────────
  if (viewer) {
    await page.goto(`${BASE}/pranchas/${viewer.board.id}`, { waitUntil: 'networkidle0' });
    check((await page.$eval('.hint', (h) => h.textContent)).includes('não editar'), 'leitor: aviso de que não edita');
  } else {
    console.log('- sem prancha compartilhada como leitor: pulando');
  }

  // ── Nova prancha pelo portal ────────────────────────────────
  await page.goto(`${BASE}/pranchas`, { waitUntil: 'networkidle0' });
  const [newButton] = await page.$$('xpath/.//button[contains(., "Nova prancha")]');
  await newButton.click();
  await page.waitForSelector('#board-title');
  const newTitle = `E2E ${Date.now()}`;
  await page.type('#board-title', newTitle);
  const before = responses.length;
  await page.keyboard.press('Enter');
  await page.waitForFunction(() => /^\/pranchas\/[0-9a-f-]{36}$/.test(location.pathname), { timeout: 15000 });
  const newId = page.url().split('/').pop();
  await page.waitForFunction((t) => document.querySelector('h1')?.textContent.trim() === t, { timeout: 15000 }, newTitle);
  check(true, 'nova prancha: criada e aberta na página dela');
  const newFrame = await (await page.waitForSelector('iframe.app-frame')).contentFrame();
  await newFrame.waitForFunction(() => !document.getElementById('carregando'), { timeout: 60000 });
  await wait(3000);
  check(responses.slice(before).some(([m, p, st]) => m === 'GET' && p === '/api/v1/sync/changes' && st < 300), 'nova prancha: o app sincronizou para abri-la');
  const removed = await page.evaluate(async (id) => {
    const xsrf = decodeURIComponent(document.cookie.split('; ').find((c) => c.startsWith('XSRF-TOKEN='))?.split('=')[1] ?? '');
    return (await fetch(`/api/v1/boards/${id}`, { method: 'DELETE', headers: { 'X-XSRF-TOKEN': xsrf } })).status;
  }, newId);
  check(removed === 204, 'nova prancha: excluída no fim do teste');

  // ── App sem sessão do portal ────────────────────────────────
  const anon = await browser.createBrowserContext();
  const anonPage = await anon.newPage();
  const anonResponses = [];
  anonPage.on('response', (r) => anonResponses.push(new URL(r.url()).pathname));
  await anonPage.goto(`${BASE}/app/?prancha=${own.board.id}`, { waitUntil: 'networkidle0' });
  await anonPage.waitForFunction(() => !document.getElementById('carregando'), { timeout: 60000 });
  await wait(1500);
  check(anonResponses.includes('/api/v1/auth/session/token'), 'sem sessão: o app tentou entrar pelo portal');
  check(!anonResponses.includes('/api/v1/sync/changes'), 'sem sessão: o app não sincroniza (mostra o aviso do portal)');
  await anon.close();

  check(external.size === 0, `nenhum acesso a outros servidores${external.size ? ': ' + [...external].join(', ') : ''}`);
  check(cspViolations.length === 0, `sem violações de CSP${cspViolations.length ? ': ' + cspViolations[0].slice(0, 160) : ''}`);
} catch (e) {
  failures.push(String(e));
  console.error(e);
} finally {
  await browser.close();
}

console.log(failures.length ? `\n${failures.length} falha(s)` : '\nTudo certo');
process.exit(failures.length ? 1 : 0);
