// Toma las capturas del README con Playwright sobre la web compilada.
//
// 1. flutter build web --release --no-web-resources-cdn
// 2. python3 -m http.server 8766 --bind 127.0.0.1   (desde build/web)
// 3. node docs/readme/tools/capture.js SALIDA/
//
// Carga los datos de demostración (demo_data.js) en el localStorage de la web,
// sin cuenta ni Supabase (modo local), y guarda PNG en SALIDA/.

const path = require('path');
const { chromium } = require('playwright');
const { buildState } = require('./demo_data');

const URL = process.env.ORBITASK_URL || 'http://127.0.0.1:8766/';
const OUT = process.argv[2] || '.';

// Imágenes adjuntas inventadas, dibujadas con canvas.
async function drawImages(browser) {
  const page = await browser.newPage();
  const images = await page.evaluate(() => {
    function canvas(w, h, draw) {
      const c = document.createElement('canvas');
      c.width = w; c.height = h;
      draw(c.getContext('2d'), w, h);
      return c.toDataURL('image/png').split(',')[1];
    }
    const boceto = canvas(640, 420, (g, w, h) => {
      g.fillStyle = '#F4F1FF'; g.fillRect(0, 0, w, h);
      g.fillStyle = '#7A5CFF'; g.fillRect(0, 0, w, 64);
      g.fillStyle = '#fff'; g.font = '600 26px sans-serif'; g.fillText('Crear cuenta', 28, 42);
      const field = (y, label) => {
        g.fillStyle = '#6B6290'; g.font = '16px sans-serif'; g.fillText(label, 40, y - 10);
        g.strokeStyle = '#C9C0F2'; g.lineWidth = 2; g.beginPath(); g.roundRect(40, y, w - 80, 44, 10); g.stroke();
      };
      field(120, 'Nombre'); field(210, 'Correo'); field(300, 'Contraseña');
      const grad = g.createLinearGradient(40, 0, w - 40, 0);
      grad.addColorStop(0, '#4F7BFF'); grad.addColorStop(1, '#FF5A5F');
      g.fillStyle = grad; g.beginPath(); g.roundRect(40, 362, w - 80, 44, 22); g.fill();
    });
    const grafico = canvas(640, 420, (g, w, h) => {
      g.fillStyle = '#12101F'; g.fillRect(0, 0, w, h);
      g.fillStyle = '#E8E3FF'; g.font = '600 24px sans-serif'; g.fillText('Completadas esta semana', 32, 48);
      const vals = [4, 7, 5, 9, 6, 11, 8];
      const days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
      vals.forEach((v, i) => {
        const x = 50 + i * 82, bh = v * 26;
        const grad = g.createLinearGradient(0, 370 - bh, 0, 370);
        grad.addColorStop(0, '#FF8F7A'); grad.addColorStop(1, '#4F7BFF');
        g.fillStyle = grad; g.beginPath(); g.roundRect(x, 370 - bh, 50, bh, 10); g.fill();
        g.fillStyle = '#9C94C8'; g.font = '18px sans-serif'; g.fillText(days[i], x + 18, 400);
      });
    });
    const playa = canvas(640, 420, (g, w, h) => {
      const sky = g.createLinearGradient(0, 0, 0, h * 0.55);
      sky.addColorStop(0, '#5B8CFF'); sky.addColorStop(1, '#FFB38A');
      g.fillStyle = sky; g.fillRect(0, 0, w, h);
      g.fillStyle = '#FFD27A'; g.beginPath(); g.arc(470, 200, 60, 0, Math.PI * 2); g.fill();
      const sea = g.createLinearGradient(0, h * 0.55, 0, h);
      sea.addColorStop(0, '#2C6BD6'); sea.addColorStop(1, '#46E0FF');
      g.fillStyle = sea; g.fillRect(0, h * 0.55, w, h);
      g.fillStyle = '#F2D9A6'; g.beginPath(); g.moveTo(0, h); g.quadraticCurveTo(w * 0.4, h * 0.7, w, h * 0.92); g.lineTo(w, h); g.fill();
      g.strokeStyle = 'rgba(255,255,255,.55)'; g.lineWidth = 3;
      for (let i = 0; i < 4; i++) { g.beginPath(); g.moveTo(40 + i * 140, 270 + i * 12); g.lineTo(120 + i * 140, 270 + i * 12); g.stroke(); }
    });
    return { boceto, grafico, playa };
  });
  await page.close();
  return images;
}

async function open(browser, images, { theme, width, height, scale = 2, mobile = false, tweak }) {
  const context = await browser.newContext({
    viewport: { width, height },
    deviceScaleFactor: scale,
    isMobile: mobile,
    hasTouch: mobile,
    locale: 'es-ES',
  });
  const state = buildState({ themeId: theme, images });
  if (tweak) tweak(state);
  await context.addInitScript((json) => {
    window.localStorage.setItem('orbitask.web.store.v1', json);
  }, JSON.stringify(state));
  const page = await context.newPage();
  await page.goto(URL);
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(3500);
  return { context, page };
}

async function shot(page, name) {
  const file = path.join(OUT, `${name}.png`);
  await page.screenshot({ path: file });
  console.log('captura', file);
}

module.exports = { drawImages, open, shot };

if (require.main === module) {
  (async () => {
    const browser = await chromium.launch();
    const images = await drawImages(browser);
    const steps = require('./capture_steps');
    await steps(browser, images, { open, shot });
    await browser.close();
  })().catch((e) => { console.error(e); process.exit(1); });
}
