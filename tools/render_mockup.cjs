// Render reproducible references from the supplied mockup, not Flutter goldens.
const { chromium } = require('playwright');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const { pathToFileURL } = require('node:url');

async function main() {
  const root = path.resolve(__dirname, '..');
  const out = path.join(root, 'mockup-references');
  fs.mkdirSync(out, { recursive: true });
  const font = name => fs.readFileSync(path.join(root, 'assets/fonts', name)).toString('base64');
  const browser = await chromium.launch({ headless: true });
  const context = await browser.newContext({
    viewport: { width: 1440, height: 1000 },
    deviceScaleFactor: 1,
    reducedMotion: 'reduce',
    colorScheme: 'dark',
  });
  await context.route('https://**/*', route => route.abort());
  await context.addInitScript(() => {
    // Freeze the mockup's demo clock, so it cannot fabricate changing progress.
    window.setInterval = () => 0;
    try { localStorage.clear(); } catch (_) { /* file origins may restrict storage */ }
  });
  const page = await context.newPage();
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));
  await page.goto(pathToFileURL(path.join(root, 'docs/reference/term.html')).href, { waitUntil: 'load' });
  await page.addStyleTag({ content: `
    @font-face { font-family:'Space Grotesk'; src:url(data:font/ttf;base64,${font('SpaceGrotesk.ttf')}); font-weight:100 900; }
    @font-face { font-family:'JetBrains Mono'; src:url(data:font/ttf;base64,${font('JetBrainsMono.ttf')}); font-weight:100 900; }
    *, *::before, *::after { animation:none !important; transition:none !important; }
    .rv { opacity:1 !important; transform:none !important; }
    .phone { transform:none !important; }
    .scr { border:0 !important; border-radius:0 !important; }
    .island, .sbar, .gbar { display:none !important; }
    .scr::after { display:none !important; }
  ` });
  await page.evaluate(async () => {
    await Promise.all([
      document.fonts.load('400 14px "Space Grotesk"'),
      document.fonts.load('700 14px "Space Grotesk"'),
      document.fonts.load('400 14px "JetBrains Mono"'),
      document.fonts.load('700 14px "JetBrains Mono"'),
    ]);
    await document.fonts.ready;
  });
  const entries = [];
  for (const theme of ['fosforo', 'ambar', 'plasma', 'hielo']) {
    for (const scale of [1, 1.25]) {
      await page.evaluate(({ theme, scale }) => {
        document.querySelector(`[data-theme="${theme}"]`).click();
        const input = document.querySelector('[data-key="font"]');
        input.value = String(scale);
        input.dispatchEvent(new Event('input', { bubbles: true }));
      }, { theme, scale });
      for (let n = 1; n <= 8; n++) {
        const id = `s${String(n).padStart(2, '0')}`;
        const screen = page.locator(`#${id} .scr`);
        if (await screen.count() !== 1) throw new Error(`Pantalla ${id} ausente o duplicada`);
        // Chromium rounds a screenshot clip outward at fractional CSS positions.
        // Align the screen to the pixel grid before taking its 360×760 crop.
        await screen.scrollIntoViewIfNeeded();
        await screen.evaluate(el => {
          const phone = el.closest('.phone');
          phone.style.setProperty('transform', 'none', 'important');
          const rect = el.getBoundingClientRect();
          const dx = Math.round(rect.left) - rect.left;
          const dy = Math.round(rect.top) - rect.top;
          phone.style.setProperty('transform', `translate(${dx}px, ${dy}px)`, 'important');
        });
        const box = await screen.boundingBox();
        if (!box || Math.abs(box.width - 360) > .01 || Math.abs(box.height - 760) > .01) {
          throw new Error(`Tamaño incorrecto de ${id}: ${JSON.stringify(box)}`);
        }
        const name = `${id}-${theme}-${scale.toFixed(2)}.png`;
        const bytes = await screen.screenshot({ path: path.join(out, name), animations: 'disabled' });
        if (bytes.readUInt32BE(16) !== 360 || bytes.readUInt32BE(20) !== 760) {
          throw new Error(`PNG de tamaño incorrecto: ${name}`);
        }
        entries.push({ file: name, screen: id, theme, scale, width: 360, height: 760,
          sha256: crypto.createHash('sha256').update(bytes).digest('hex') });
      }
    }
  }
  if (pageErrors.length) throw new Error(`Errores del mockup: ${pageErrors.join('; ')}`);
  fs.writeFileSync(path.join(out, 'manifest.json'), JSON.stringify({
    description: 'Referencias HTML sin chrome. Datos del mockup simulados; no son goldens Flutter.',
    browser: browser.version(), files: entries,
  }, null, 2) + '\n');
  console.log(`Generadas ${entries.length} referencias HTML 360×760`);
  await browser.close();
}
main().catch(error => { console.error(error); process.exitCode = 1; });
