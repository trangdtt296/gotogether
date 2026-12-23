// Chụp màn hình Web admin cho SRS bằng Chrome headless (giao thức DevTools, không cần thư viện).
// Dùng: SHOTS_WEB=http://localhost:3001 SHOTS_OUT=<thư mục ảnh> node scripts/screenshots/web.mjs "ADM-02=/dashboard;ADM-03=/missions"
// Web admin phải trỏ tới backend dùng database dữ liệu mẫu (scripts/screenshots/seed.mjs).
import {spawn} from 'node:child_process';
import {mkdirSync, mkdtempSync, writeFileSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';

const WEB = process.env.SHOTS_WEB;
const OUT = process.env.SHOTS_OUT;
const CHROME = process.env.CHROME ?? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const EMAIL = process.env.SHOTS_ADMIN_EMAIL ?? 'admin@gotogether.local';
const PASSWORD = process.env.SHOTS_ADMIN_PASSWORD ?? 'Admin@123';
const WAIT = +(process.env.SHOTS_WAIT_MS ?? 2500);
// Các bộ giao diện cần chụp, vd "night,soda" (ADM-01 A5); mỗi ảnh thêm hậu tố tên bộ
const DESIGNS = (process.env.SHOTS_DESIGNS ?? '').split(',');
const [W, H] = (process.env.SHOTS_SIZE ?? '1440x900').split('x').map(Number);
if (!WEB || !OUT) throw new Error('Cần SHOTS_WEB, SHOTS_OUT');
const pages = (process.argv[2] ?? '').split(';').filter(p => p.includes('=')).map(p => {
  const i = p.indexOf('=');
  return [p.slice(0, i), p.slice(i + 1)];
});
const sleep = ms => new Promise(r => setTimeout(r, ms));

const port = 9300 + Math.floor(Math.random() * 500);
const profile = mkdtempSync(join(tmpdir(), 'shots-chrome-'));
const chrome = spawn(CHROME, ['--headless=new', `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`,
  `--window-size=${W},${H}`, '--hide-scrollbars', '--lang=vi-VN', 'about:blank'], {stdio: 'ignore'});

let ws, seq = 0;
const waiting = new Map();
function send(method, params = {}) {
  const id = ++seq;
  ws.send(JSON.stringify({id, method, params}));
  return new Promise((resolve, reject) => waiting.set(id, {resolve, reject}));
}
const evaluate = async (expression) =>
  (await send('Runtime.evaluate', {expression, awaitPromise: true, returnByValue: true})).result?.value;

async function open(path) {
  await send('Page.navigate', {url: WEB + path});
  await sleep(WAIT);
  // Chờ hết chữ "Đang tải" / khung xương (tối đa 10 giây)
  for (let i = 0; i < 20 && await evaluate(`!!document.querySelector('[aria-busy="true"]')`); i++) await sleep(500);
}

async function login() {
  await open('/login');
  await evaluate(`(() => {
    const set = (el, v) => { Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set.call(el, v); el.dispatchEvent(new Event('input', {bubbles: true})); };
    set(document.querySelector('input[type=email], input[name=email]'), ${JSON.stringify(EMAIL)});
    set(document.querySelector('input[type=password]'), ${JSON.stringify(PASSWORD)});
    document.querySelector('form button[type=submit]').click();
  })()`);
  await sleep(WAIT * 2);
}

async function main() {
  let targets;
  for (let i = 0; i < 40 && !targets; i++) {
    try { targets = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json(); } catch { await sleep(250); }
  }
  ws = new WebSocket(targets.find(t => t.type === 'page').webSocketDebuggerUrl);
  await new Promise(r => ws.addEventListener('open', r));
  ws.addEventListener('message', (e) => {
    const msg = JSON.parse(e.data);
    const w = waiting.get(msg.id);
    if (!w) return;
    waiting.delete(msg.id);
    msg.error ? w.reject(new Error(msg.error.message)) : w.resolve(msg.result);
  });
  await send('Page.enable');
  await send('Emulation.setDeviceMetricsOverride', {width: W, height: H, deviceScaleFactor: 1, mobile: false});
  mkdirSync(OUT, {recursive: true});

  // Trang không cần đăng nhập chụp trước (tên có hậu tố @public)
  for (const [name, path] of pages.filter(([n]) => n.endsWith('@public'))) {
    await open(path);
    await shot(name.replace('@public', ''));
  }
  await login();
  for (const design of DESIGNS) {
    if (design) await evaluate(`localStorage.setItem('gt-admin-design', ${JSON.stringify(design)})`);
    for (const [name, target] of pages.filter(([n]) => !n.endsWith('@public'))) {
      // Thao tác sau khi mở: "/dashboard!nhãn nút!nhãn mục" bấm lần lượt theo chữ hoặc aria-label
      const [path, ...taps] = target.split('!');
      await open(path);
      for (const label of taps) await tap(label);
      await shot(design ? `${name}-${design}` : name);
    }
  }
}

async function tap(label) {
  const at = await evaluate(`(() => {
    const el = [...document.querySelectorAll('button, a, [role=menuitem]')]
      .find(e => (e.getAttribute('aria-label') ?? e.textContent).trim().includes(${JSON.stringify(label)}));
    const b = el?.getBoundingClientRect();
    return b && {x: b.x + b.width / 2, y: b.y + b.height / 2};
  })()`);
  if (!at) throw new Error('Không thấy nút: ' + label);
  for (const type of ['mousePressed', 'mouseReleased'])
    await send('Input.dispatchMouseEvent', {type, ...at, button: 'left', clickCount: 1});
  await sleep(600);
}

async function shot(name) {
  const {data} = await send('Page.captureScreenshot', {format: 'png'});
  writeFileSync(join(OUT, name + '.png'), Buffer.from(data, 'base64'));
  console.log('Đã chụp', name);
}

main().then(() => { ws.close(); chrome.kill(); }, (e) => { console.error(e); chrome.kill(); process.exit(1); });
