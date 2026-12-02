#!/usr/bin/env node
/*
 * Draw the three Quick Settings tile specimens and the square bento tile.
 *
 * The source is a high-resolution HTML render, not an upscaled screenshot.
 * Playwright draws the frame at its final pixel size, then cwebp encodes WebP.
 *
 * Usage:
 *   node tools/hq-tiles/render.mjs
 */

import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const require = createRequire(import.meta.url);
const TOOLS = process.env.SHOWCASE_TOOLS || path.join(os.homedir(), '.agent-skills', 'tools', 'showcase-audit', 'node_modules');
const { chromium } = require(path.join(TOOLS, 'playwright-core'));

const here = path.dirname(fileURLToPath(import.meta.url));
const site = path.resolve(here, '..', '..');
const outDir = path.join(here, 'out');
const imgDir = path.join(site, 'assets', 'img');
const chrome = process.env.CHROME_BIN || '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

fs.mkdirSync(outDir, { recursive: true });
fs.mkdirSync(imgDir, { recursive: true });

const specs = [
  { name: 'tile-10s', width: 1440, height: 720, mode: 'pill', token: '10s', state: 'off' },
  { name: 'tile-1h', width: 1440, height: 720, mode: 'pill', token: '1h', state: 'on' },
  { name: 'tile-24h', width: 1440, height: 720, mode: 'pill', token: '24h', state: 'on' },
  { name: 'tile-bento', width: 960, height: 960, mode: 'square', token: '1h', state: 'on' },
];

const browser = await chromium.launch({ executablePath: chrome, headless: true });
const page = await browser.newPage({ deviceScaleFactor: 1 });

for (const spec of specs) {
  await page.setViewportSize({ width: spec.width, height: spec.height });
  const query = new URLSearchParams({
    w: String(spec.width),
    h: String(spec.height),
    mode: spec.mode,
    token: spec.token,
    state: spec.state,
  });
  await page.goto(`file://${path.join(here, 'specimen.html')}?${query.toString()}`);
  await page.waitForFunction(() => document.body.dataset.ready === 'true');
  await page.evaluate(() => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))));

  const png = path.join(outDir, `${spec.name}.png`);
  await page.locator('#frame').screenshot({ path: png });
  const webp = path.join(imgDir, `${spec.name}.webp`);
  execFileSync('cwebp', ['-quiet', '-q', '88', '-m', '6', '-sharp_yuv', png, '-o', webp]);
  const size = fs.statSync(webp).size;
  console.log(`${spec.name}: ${spec.width}x${spec.height} -> ${webp} (${size} bytes)`);
}

await browser.close();
