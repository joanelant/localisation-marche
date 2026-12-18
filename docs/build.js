// Génère Rapport-Localisation-Marche.pdf à partir de rapport/rapport.html.
// Les diagrammes Mermaid sont rendus dans Firefox (headless), puis la page est imprimée en PDF.
// Usage : npm install && npm run build   (Firefox doit être installé ; FIREFOX_PATH pour un autre chemin)
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import puppeteer from 'puppeteer-core';

const here = path.dirname(fileURLToPath(import.meta.url));
const source = path.join(here, 'rapport', 'rapport.html');
const output = path.join(here, 'Rapport-Localisation-Marche.pdf');
const profile = path.join(here, '.tmp', 'firefox-profile');
fs.mkdirSync(profile, { recursive: true });

const browser = await puppeteer.launch({
  browser: 'firefox',
  executablePath: process.env.FIREFOX_PATH ?? '/usr/bin/firefox',
  headless: true,
  userDataDir: profile,
});

try {
  const page = await browser.newPage();
  await page.setViewport({ width: 1000, height: 1400 });
  await page.goto(pathToFileURL(source).href, { waitUntil: 'load' });
  await page.waitForFunction('window.__ready === true', { timeout: 60_000 });
  const error = await page.evaluate('window.__error');
  if (error) throw new Error(`Mermaid : ${error}`);

  await page.pdf({
    path: output,
    format: 'A4',
    printBackground: true,
    preferCSSPageSize: true,
  });
  console.log(`PDF généré : ${path.relative(process.cwd(), output)}`);
} finally {
  await browser.close();
}
