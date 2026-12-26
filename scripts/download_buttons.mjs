// Botões "Baixe aqui" dos READMEs (docs/img/baixar-<lang>.png): node scripts/download_buttons.mjs (com o playwright).
// Imagem porque o README do GitHub não aceita botão nem estilo; o link fica no README.
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.cwd() + '/')(process.env.PLAYWRIGHT ?? 'playwright');

const texts = {
  pt: ['Baixe aqui', 'Kara-o-que? para Windows · grátis'],
  en: ['Download here', 'Kara-o-que? for Windows · free'],
  de: ['Hier herunterladen', 'Kara-o-que? für Windows · kostenlos'],
  es: ['Descargar aquí', 'Kara-o-que? para Windows · gratis'],
  fr: ['Télécharger ici', 'Kara-o-que? pour Windows · gratuit'],
  it: ['Scarica qui', 'Kara-o-que? per Windows · gratis'],
  nl: ['Hier downloaden', 'Kara-o-que? voor Windows · gratis'],
  pl: ['Pobierz tutaj', 'Kara-o-que? dla Windows · za darmo'],
  ru: ['Скачать здесь', 'Kara-o-que? для Windows · бесплатно'],
  uk: ['Завантажити тут', 'Kara-o-que? для Windows · безкоштовно'],
};
const font = readFileSync('app/assets/fonts/Inter.ttf').toString('base64');
const browser = await chromium.launch();
const page = await browser.newPage({ deviceScaleFactor: 2 });
for (const [lang, [title, detail]] of Object.entries(texts)) {
  await page.setContent(`<style>
    @font-face { font-family: Inter; src: url(data:font/ttf;base64,${font}); font-weight: 100 900 }
    body { margin: 0; background: transparent; font-family: Inter; color: #0E1424 }
    #b { width: 560px; height: 128px; box-sizing: border-box; border-radius: 28px; display: flex; gap: 24px;
      align-items: center; justify-content: center; background: linear-gradient(#FF8365, #FF6B4A);
      border-bottom: 6px solid #C9452A }
    h1 { margin: 0; font-size: 42px; font-weight: 800; letter-spacing: -.02em; line-height: 1.1; white-space: nowrap }
    p { margin: 6px 0 0; font-size: 18px; font-weight: 600; white-space: nowrap }
  </style><div id=b>
    <svg width=60 height=60 viewBox="0 0 24 24" fill=none stroke="#0E1424" stroke-width=2.6 stroke-linecap=round
      stroke-linejoin=round><path d="M12 3v12M6.5 10 12 15.5 17.5 10M4 20.5h16"/></svg>
    <div><h1>${title}</h1><p>${detail}</p></div></div>`);
  await page.evaluate(() => document.fonts.ready);
  await page.locator('#b').screenshot({ path: `docs/img/baixar-${lang}.png`, omitBackground: true });
}
await browser.close();
