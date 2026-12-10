// Screenshots a page that exposes window.render(t) and window.END.
//   node capture.mjs <page.html> <outDir> --fps 12        every frame, f0000.png …
//   node capture.mjs <page.html> <outDir> --at 4.2,END    stills, t-4.2.png, t-END.png
import { chromium } from 'playwright-core';
import { existsSync, mkdirSync } from 'node:fs';
import { resolve } from 'node:path';

const [, , html, outDir, flag, value] = process.argv;
if (!html || !outDir) {
  console.error('usage: capture.mjs <page.html> <outDir> [--fps N | --at t1,t2,END]');
  process.exit(1);
}

const CHROME_CANDIDATES = [
  process.env.CHROME_PATH,
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/Applications/Chromium.app/Contents/MacOS/Chromium',
  '/usr/bin/google-chrome',
  '/usr/bin/chromium',
  '/usr/bin/chromium-browser',
].filter(Boolean);
const executablePath = CHROME_CANDIDATES.find((p) => existsSync(p));
if (!executablePath) {
  console.error('No Chrome found. Set CHROME_PATH to a Chrome/Chromium binary.');
  process.exit(1);
}

mkdirSync(outDir, { recursive: true });
const browser = await chromium.launch({ executablePath });
const page = await browser.newPage({
  viewport: { width: 1080, height: 1350 },
  deviceScaleFactor: 2,
});
const errors = [];
page.on('pageerror', (e) => errors.push(e.message));
await page.goto('file://' + resolve(html));
await page.evaluate(() => document.fonts.ready);

const end = await page.evaluate(() => window.END);
if (typeof end !== 'number' || !(await page.evaluate(() => typeof window.render === 'function'))) {
  console.error('Page must define window.render(t) and a numeric window.END.', errors);
  process.exit(1);
}

const shot = async (t, name) => {
  await page.evaluate((x) => window.render(x), t);
  await page.screenshot({ path: `${outDir}/${name}.png` });
};

if (flag === '--at') {
  for (const raw of (value ?? 'END').split(',')) {
    const t = raw === 'END' ? end : Number(raw);
    await shot(t, `t-${raw}`);
  }
  console.log(`stills in ${outDir}; END = ${end.toFixed(1)} s`);
} else {
  const fps = Number(flag === '--fps' ? value : 12);
  const n = Math.ceil(end * fps);
  for (let i = 0; i < n; i++) await shot(i / fps, `f${String(i).padStart(4, '0')}`);
  await shot(end, `f${String(n).padStart(4, '0')}`);
  console.log(`${n + 1} frames, ${end.toFixed(1)} s at ${fps} fps`);
}
if (errors.length) console.error('page errors:', errors);
await browser.close();
