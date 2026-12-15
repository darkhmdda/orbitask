// Datos de demostración para las capturas del README.
//
// Todo es inventado: tareas, listas y nombres. Las fechas se calculan a partir
// del día en que se toman las capturas para que «Hoy» y «Próximas» se vean
// llenos. Las imágenes adjuntas se dibujan con <canvas> (ver capture.js).

const DAY = 24 * 60 * 60 * 1000;

function at(daysFromToday, hour, minute = 0) {
  const d = new Date();
  d.setHours(0, 0, 0, 0);
  d.setDate(d.getDate() + daysFromToday);
  d.setHours(hour, minute, 0, 0);
  return d.getTime();
}

// Prioridad: 0 ninguna, 1 baja, 2 media, 3 alta (índice de TaskPriority).
const TASKS = [
  { id: 'demo-ensayo', list: 'university', title: 'Entregar el ensayo de Historia del arte', description: 'Formato PDF, máximo 8 páginas. Incluir bibliografía en APA.', priority: 3, due: [1, 23, 59], subtasks: [['Elegir las tres obras', true], ['Escribir la introducción', true], ['Redactar el análisis', false], ['Revisar la bibliografía', false]], reminders: [[1, 9, 0, 899], [1, 21, 0, 179]] },
  { id: 'demo-calculo', list: 'university', title: 'Estudiar para el parcial de Cálculo', description: 'Temas: derivadas implícitas, regla de la cadena y optimización.', priority: 3, due: [3, 8, 0], subtasks: [['Resolver la guía 4', true], ['Repasar optimización', false], ['Simulacro con el grupo', false]], reminders: [[2, 20, 0, 720]] },
  { id: 'demo-biologia', list: 'university', title: 'Leer los capítulos 4 y 5 de Biología', description: '', priority: 2, due: [0, 20, 0], subtasks: [], reminders: [[0, 19, 30, 30]] },
  { id: 'demo-demo', list: 'projects', title: 'Preparar la demo del viernes', description: 'Mostrar el flujo nuevo de registro y las métricas de la semana.', priority: 3, due: [2, 16, 0], subtasks: [['Guion de 5 minutos', true], ['Datos de prueba', true], ['Ensayo con el equipo', false]], reminders: [[2, 15, 0, 60]], attachments: ['boceto'] },
  { id: 'demo-stats', list: 'projects', title: 'Diseñar la pantalla de estadísticas', description: 'Gráfico semanal, racha de días y tareas completadas por lista.', priority: 2, due: [5, 12, 0], subtasks: [['Bocetos en papel', true], ['Prototipo', false]], reminders: [], attachments: ['grafico'] },
  { id: 'demo-sprint', list: 'projects', title: 'Revisar el plan del sprint', description: '', priority: 1, due: [-1, 10, 0], completed: true, subtasks: [], reminders: [] },
  { id: 'demo-viaje', list: 'personal', title: 'Planear el viaje a la costa', description: 'Ruta, hospedaje y lista de equipaje.', priority: 2, due: [9, 9, 0], subtasks: [['Reservar hospedaje', true], ['Ruta en carretera', false], ['Lista de equipaje', false]], reminders: [[8, 18, 0, 900]], attachments: ['playa'] },
  { id: 'demo-dentista', list: 'personal', title: 'Cita con el dentista', description: 'Consultorio en la calle Olivos 120.', priority: 2, due: [6, 10, 30], subtasks: [], reminders: [[6, 9, 30, 60], [5, 20, 0, 870]] },
  { id: 'demo-llamar', list: 'personal', title: 'Llamar a la abuela', description: '', priority: 1, due: [0, 19, 0], subtasks: [], reminders: [] },
  { id: 'demo-correr', list: 'personal', title: 'Salir a correr 5 km', description: '', priority: 0, due: [0, 7, 0], completed: true, subtasks: [], reminders: [] },
  { id: 'demo-pasaporte', list: 'personal', title: 'Renovar el pasaporte', description: 'Llevar foto reciente y comprobante de pago.', priority: 3, due: [12, 11, 0], subtasks: [], reminders: [] },
  { id: 'demo-factura', list: 'inbox', title: 'Pagar la factura de internet', description: '', priority: 2, due: [-1, 18, 0], subtasks: [], reminders: [] },
  { id: 'demo-cafe', list: 'shopping', title: 'Café, avena y fruta', description: '', priority: 1, due: [0, 18, 30], subtasks: [['Café molido', false], ['Avena', true], ['Plátanos y manzanas', false]], reminders: [] },
  { id: 'demo-regalo', list: 'shopping', title: 'Regalo de cumpleaños para Sofía', description: 'Algo de dibujo: acuarelas o un cuaderno bonito.', priority: 2, due: [4, 17, 0], subtasks: [], reminders: [] },
  { id: 'demo-club', list: 'inbox', title: 'Responder al club de lectura', description: '', priority: 0, due: null, subtasks: [], reminders: [] },
  { id: 'demo-ideas', list: 'ideas', title: 'Ideas para el proyecto de fin de curso', description: 'Una app para compartir apuntes por materia.', priority: 0, due: null, subtasks: [], reminders: [] },
];

const LISTS = [
  ['inbox', 'Bandeja de entrada', 'inbox', true],
  ['university', 'Universidad', 'school', false],
  ['projects', 'Proyectos', 'computer', false],
  ['personal', 'Personal', 'home', false],
  ['shopping', 'Compras', 'shopping', false],
  ['ideas', 'Ideas', 'idea', false],
];

const ATTACHMENTS = {
  boceto: { name: 'boceto-registro.png' },
  grafico: { name: 'grafico-semanal.png' },
  playa: { name: 'ruta-costa.png' },
};

function buildState({ themeId, images }) {
  const created = Date.now() - 20 * DAY;
  const lists = LISTS.map(([id, name, icon, isSystem], i) => ({
    id, name, icon, is_system: isSystem, created_at: created + i, updated_at: created + i,
  }));
  const tasks = [];
  const subtasks = [];
  const reminders = [];
  const attachments = [];

  TASKS.forEach((t, i) => {
    const ts = created + i * 1000;
    tasks.push({
      id: t.id,
      title: t.title,
      description: t.description,
      priority: t.priority,
      due_date: t.due ? at(...t.due) : null,
      completed: Boolean(t.completed),
      list_id: t.list,
      trashed_at: null,
      created_at: ts,
      updated_at: ts,
    });
    t.subtasks.forEach(([title, done], position) => subtasks.push({
      id: `${t.id}-s${position}`, task_id: t.id, title, completed: done, position, created_at: ts, updated_at: ts,
    }));
    t.reminders.forEach(([d, h, m, offset], k) => reminders.push({
      id: `${t.id}-r${k}`, task_id: t.id, scheduled_at: at(d, h, m), offset_minutes: offset, enabled: true, created_at: ts, updated_at: ts,
    }));
    (t.attachments || []).forEach((key, k) => {
      const image = images[key];
      attachments.push({
        id: `${t.id}-a${k}`,
        task_id: t.id,
        name: ATTACHMENTS[key].name,
        mime_type: 'image/png',
        size_bytes: image ? Math.round(image.length * 0.75) : 0,
        data_base64: image || '',
        remote_path: null,
        created_at: ts,
        updated_at: ts,
      });
    });
  });

  // Una tarea en la papelera, para que la sección no salga vacía.
  tasks.push({
    id: 'demo-papelera', title: 'Borrador viejo de la presentación', description: '', priority: 0,
    due_date: null, completed: false, list_id: 'projects', trashed_at: Date.now() - 2 * DAY,
    created_at: created, updated_at: Date.now() - 2 * DAY,
  });

  const now = Date.now();
  return {
    settings: { theme_id: themeId, theme_updated_at: String(now) },
    task_lists: lists,
    tasks,
    subtasks,
    reminders,
    task_attachments: attachments,
    sync_deletions: [],
  };
}

module.exports = { buildState };
