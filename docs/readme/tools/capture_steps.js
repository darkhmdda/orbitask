// Pasos de cada captura (ver capture.js). Los clics van en píxeles CSS; la rueda
// del ratón, en píxeles del dispositivo (por eso se multiplica por la escala).
const PHONE = { width: 390, height: 844, scale: 3, mobile: true };

module.exports = async function steps(browser, images, { open, shot }) {
  // Escritorio: Inicio.
  let s = await open(browser, images, { theme: 'veldora', width: 1440, height: 900, scale: 2 });
  await shot(s.page, 'escritorio-inicio');
  await s.context.close();

  // Teléfono: Hoy.
  s = await open(browser, images, { theme: 'emilia', ...PHONE });
  await s.page.mouse.click(146, 800);
  await s.page.waitForTimeout(1500);
  await shot(s.page, 'movil-hoy');
  await s.context.close();

  // Teléfono: detalle de una tarea con recordatorio, adjunto y subtareas.
  // Para no depender del desplazamiento de la lista, esa tarea pasa a ser la
  // primera (la factura vencida se oculta solo en esta captura).
  s = await open(browser, images, {
    theme: 'veldora',
    ...PHONE,
    tweak(state) {
      state.tasks = state.tasks.filter((t) => t.id !== 'demo-factura');
      const demo = state.tasks.find((t) => t.id === 'demo-demo');
      const d = new Date(); d.setHours(17, 0, 0, 0);
      demo.due_date = d.getTime();
    },
  });
  await s.page.mouse.click(180, 300);
  await s.page.waitForTimeout(2000);
  await s.page.mouse.move(200, 400);
  for (let i = 0; i < 8; i++) {
    await s.page.mouse.wheel(0, 60 * PHONE.scale);
    await s.page.waitForTimeout(350);
  }
  await s.page.waitForTimeout(1500);
  await shot(s.page, 'movil-detalle');
  await s.context.close();

  // La misma pantalla con varios temas.
  for (const theme of ['veldora', 'emilia', 'rimuru', 'marin', 'deku', 'itsuki', 'rem', 'gojo']) {
    s = await open(browser, images, { theme, ...PHONE });
    await shot(s.page, `tema-${theme}`);
    await s.context.close();
  }
};
