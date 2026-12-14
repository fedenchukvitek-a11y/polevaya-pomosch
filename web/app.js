'use strict';

/* ============================================================
   Полевая помощь — офлайн PWA
   ============================================================ */

/* ---------- Утилиты ---------- */

const $ = (selector, root = document) => root.querySelector(selector);
const $$ = (selector, root = document) => Array.from(root.querySelectorAll(selector));

const esc = (value) => String(value ?? '').replace(/[&<>"']/g, (ch) => ({
  '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
}[ch]));

const icon = (name, cls = 'ico') => `<svg class="${cls}" aria-hidden="true"><use href="#i-${name}"></use></svg>`;

/* ---------- Хранилище ---------- */

const PKEY = 'pp.progress.v1';
const TKEY = 'pp.timer.v1';
const HKEY = 'pp.hintHidden.v1';

const APP_VERSION = '1.0.0';

function readJSON(key, fallback) {
  try {
    const raw = localStorage.getItem(key);
    return raw ? JSON.parse(raw) : fallback;
  } catch (error) {
    return fallback;
  }
}

function writeJSON(key, value) {
  try {
    localStorage.setItem(key, JSON.stringify(value));
  } catch (error) {
    /* приватный режим — молча игнорируем */
  }
}

const store = Object.assign(
  { completed: [], bookmarks: [], quizBest: null, textScale: 17, ifak: [] },
  readJSON(PKEY, {})
);

let timer = Object.assign({ start: null, site: 'Бедро' }, readJSON(TKEY, {}));

const saveStore = () => writeJSON(PKEY, store);
const saveTimer = () => writeJSON(TKEY, timer);

/* ---------- Контент ---------- */

let content = { modules: [], quiz: [] };
let bootError = '';

const allLessons = () => content.modules.flatMap((m) => m.lessons.map((l) => Object.assign({}, l, { moduleId: m.id })));
const findModule = (id) => content.modules.find((m) => m.id === id);
const findLesson = (id) => allLessons().find((l) => l.id === id);
const lessonModule = (id) => content.modules.find((m) => m.lessons.some((l) => l.id === id));

const totalLessons = () => content.modules.reduce((sum, m) => sum + m.lessons.length, 0);
const totalMinutes = () => content.modules.reduce((sum, m) => sum + m.lessons.reduce((s, l) => s + (l.minutes || 0), 0), 0);
const completedCount = () => store.completed.length;
const overallPercent = () => (totalLessons() ? Math.round((completedCount() / totalLessons()) * 100) : 0);
const moduleDone = (m) => m.lessons.filter((l) => store.completed.includes(l.id)).length;
const modulePercent = (m) => (m.lessons.length ? Math.round((moduleDone(m) / m.lessons.length) * 100) : 0);
const moduleMinutes = (m) => m.lessons.reduce((s, l) => s + (l.minutes || 0), 0);

const ACCENTS = {
  red: 'var(--danger)',
  orange: 'var(--warning)',
  blue: 'var(--calm)',
  green: 'var(--success)',
  purple: 'var(--purple)'
};

const tint = (m) => ACCENTS[m.accent] || 'var(--accent)';

const SYMBOLS = {
  'shield.lefthalf.filled': 'shield',
  'drop.fill': 'drop',
  'lungs.fill': 'lungs',
  'wind': 'wind',
  'thermometer.snowflake': 'thermo',
  'cross.case.fill': 'case'
};

const moduleIcon = (m) => SYMBOLS[m.symbol] || 'book';

/* ---------- Состояние ---------- */

const TABS = [
  { id: 'learn', label: 'Обучение', icon: 'book' },
  { id: 'algorithm', label: 'Алгоритм', icon: 'route' },
  { id: 'quiz', label: 'Проверка', icon: 'check-circle' },
  { id: 'tools', label: 'Инструменты', icon: 'tools' }
];

const state = {
  tab: 'learn',
  stack: [],
  query: '',
  site: timer.site || 'Бедро',
  alg: { step: 0, selected: null, finished: false },
  quiz: { index: 0, selected: null, score: 0, finished: false }
};

let toastHandle = null;

/* ---------- Данные алгоритма ---------- */

const ALGO = [
  {
    letter: 'К',
    title: 'Кровотечение',
    prompt: 'Раненый в сознании. Из раны на бедре обильно идёт кровь, одежда пропитана. С чего начнёте?',
    options: [
      { text: 'Остановлю кровотечение: жгут выше раны или тугая тампонада', ok: true, feedback: 'Верно. Кровотечение убивает быстрее всего. Пока кровь не остановлена, остальное ждёт.' },
      { text: 'Начну с осмотра головы и реакции зрачков', ok: false, feedback: 'Нет. Пока идёт кровотечение, каждая минута уменьшает шансы. Сначала остановите кровь.' },
      { text: 'Дам воды и обезболивающее', ok: false, feedback: 'Нет. Питьё при тяжёлой травме не дают, а обезболивание не заменяет остановку кровотечения.' }
    ]
  },
  {
    letter: 'У',
    title: 'Удушье',
    prompt: 'Кровотечение остановлено. Раненый без сознания, дышит с хрипом, во рту кровь. Что дальше?',
    options: [
      { text: 'Очищу рот, запрокину голову и поверну на бок — устойчивое боковое положение', ok: true, feedback: 'Верно. Удушье развивается за минуты. Проходимость дыхательных путей — следующий приоритет после крови.' },
      { text: 'Оставлю лежать на спине: так удобнее наблюдать', ok: false, feedback: 'Рискованно. На спине кровь и запавший язык перекрывают дыхание.' },
      { text: 'Сразу начну непрямой массаж сердца', ok: false, feedback: 'Нет. Раненый дышит — реанимация не показана.' }
    ]
  },
  {
    letter: 'Л',
    title: 'Лёгкие',
    prompt: 'Дыхание шумное, на груди сбоку видна рана, воздух свистит. Действия?',
    options: [
      { text: 'Осмотрю грудную клетку и закрою рану окклюзионной наклейкой', ok: true, feedback: 'Верно. Открытая рана груди требует герметичного закрытия, иначе воздух поступает в плевральную полость и лёгкое спадается.' },
      { text: 'Прижму рану рукой и продолжу движение', ok: false, feedback: 'Недостаточно. Нужна герметичная повязка, а состояние может ухудшиться быстро.' },
      { text: 'Не буду трогать рану до приезда медиков', ok: false, feedback: 'Опасно. Помощь при ранении груди оказывается немедленно, на месте.' }
    ]
  },
  {
    letter: 'А',
    title: 'Артерии',
    prompt: 'Раненый бледный, кожа холодная и липкая, пульс частый и слабый. Что сделаете?',
    options: [
      { text: 'Уложу, подниму ноги, укрою и организую срочную эвакуацию', ok: true, feedback: 'Верно. Это признаки шока: кровообращение истощено. Положение, тепло и быстрая эвакуация — ключевые действия.' },
      { text: 'Дам горячий сладкий чай', ok: false, feedback: 'Нет. При тяжёлой травме питьё опасно, а согревание изнутри не заменяет укрытия и эвакуации.' },
      { text: 'Усажу раненого, чтобы он не заснул', ok: false, feedback: 'Нет. При шоке нужен горизонтальный покой; усаживать опасно.' }
    ]
  },
  {
    letter: 'К',
    title: 'Колотун',
    prompt: 'На улице холодно, раненый лежит на бетоне, его бьёт дрожь. Что добавите к помощи?',
    options: [
      { text: 'Изолирую от земли, сниму мокрое, укрою термоодеялом вместе с головой', ok: true, feedback: 'Верно. Дрожь и потеря тепла усиливают шок и ухудшают свёртываемость крови. «Колотун» — это гипотермия.' },
      { text: 'Оставлю как есть: главное — быстрее уехать', ok: false, feedback: 'Нет. Профилактика гипотермии занимает секунды, но заметно влияет на исход.' },
      { text: 'Приложу горячую грелку прямо на кожу живота', ok: false, feedback: 'Нет. Грелку не прикладывают к голой коже — возможен ожог.' }
    ]
  },
  {
    letter: 'Б',
    title: 'Боль',
    prompt: 'Угроз жизни нет, раненый в сознании, жалуется на сильную боль в ноге. Что делаете?',
    options: [
      { text: 'Обезболю по протоколу и зафиксирую ногу — неподвижность уменьшает боль', ok: true, feedback: 'Верно. Это второй проход. Обезболивание и иммобилизация снижают страдание и риск ухудшения.' },
      { text: 'Дам таблетку из своей аптечки без инструкции', ok: false, feedback: 'Опасно. Препарат, доза и противопоказания — только по протоколу; чужие таблетки не дают.' },
      { text: 'Скажу терпеть: главное — быстрее доставить', ok: false, feedback: 'Нет. Сильная боль усиливает стресс и ухудшает состояние; обезболивание входит в помощь.' }
    ]
  },
  {
    letter: 'А',
    title: 'Антибиотик',
    prompt: 'Эвакуация задерживается на сутки, рана загрязнена землёй. Что предусмотрено алгоритмом?',
    options: [
      { text: 'Антибиотик по назначению медика и протоколу, с записью времени и дозы', ok: true, feedback: 'Верно. В длительной полевой помощи антибиотик применяют по протоколу, а не «на всякий случай». Это не первая помощь и не замена эвакуации.' },
      { text: 'Дам любой антибиотик из аптечки сразу', ok: false, feedback: 'Нет. Антибиотик без показаний и назначения вреден: аллергия, устойчивость микробов, неверная доза.' },
      { text: 'Ничего не нужно: рана заживёт сама', ok: false, feedback: 'Нет. Загрязнённая рана без обработки и профилактики по показаниям грозит инфекцией.' }
    ]
  },
  {
    letter: 'Р',
    title: 'Раны и ревизия',
    prompt: 'Кровотечение остановлено, раненый стабилен. Что делаете со всеми повреждениями?',
    options: [
      { text: 'Проведу ревизию: осмотрю всё тело, обработаю и закрою все раны', ok: true, feedback: 'Верно. Непроверенная рана на спине или в складке — частая причина пропущенного кровотечения. Ревизия — осмотр с головы до ног.' },
      { text: 'Обработаю только ту рану, на которую жалуется', ok: false, feedback: 'Недостаточно. Раненый может не чувствовать и не видеть другие повреждения.' },
      { text: 'Промою все раны водой из лужи', ok: false, feedback: 'Нет. Грязная вода добавляет инфекцию. Используйте чистый раствор и перевязочный материал.' }
    ]
  },
  {
    letter: 'И',
    title: 'Иммобилизация',
    prompt: 'Бедро деформировано, раненый стонет от боли. Что дальше?',
    options: [
      { text: 'Зафиксирую ногу шиной или к здоровой ноге, проверю пульс и чувствительность ниже', ok: true, feedback: 'Верно. Иммобилизация уменьшает боль и риск смещения отломков. Пульс и чувствительность ниже фиксации проверяют до и после.' },
      { text: 'Попробую выпрямить ногу и вправить', ok: false, feedback: 'Нельзя. Вправление — только в медицинском учреждении; попытка усилит повреждение.' },
      { text: 'Обойдусь без фиксации: до транспорта близко', ok: false, feedback: 'Рискованно. Каждое движение смещает отломки, усиливает боль и кровопотерю.' }
    ]
  },
  {
    letter: 'Н',
    title: 'Носилки',
    prompt: 'Раненого нужно переместить к транспорту. Как действуете?',
    options: [
      { text: 'На носилках, с фиксацией; в пути контролирую дыхание, жгут и сознание, передаю по MIST', ok: true, feedback: 'Верно. Носилки завершают второй проход. Передача по MIST: механизм, повреждения, признаки, помощь и время.' },
      { text: 'Понесу на плечах один, так быстрее', ok: false, feedback: 'Опасно. Один человек не удержит раненого; падение добавит травмы. Нужны носилки или помощь.' },
      { text: 'Посажу и поведу под руки', ok: false, feedback: 'Нет. При травме ног, шоке и кровопотере идти нельзя — только переноска.' }
    ]
  }
];

const ALGO_STAGES = [
  { name: 'КУЛАК', hint: 'угрожает жизни', from: 0, to: 4 },
  { name: 'БАРИН', hint: 'второй проход', from: 5, to: 9 }
];

/* Варианты ответов перемешиваются при загрузке, чтобы правильный ответ
   не оказывался всегда первым. Порядок стабилен до перезагрузки страницы. */
function prepareQuiz(questions) {
  return questions.map((question) => {
    const options = question.options.map((text, index) => ({ text, ok: index === question.correct }));
    for (let i = options.length - 1; i > 0; i -= 1) {
      const j = Math.floor(Math.random() * (i + 1));
      const tmp = options[i];
      options[i] = options[j];
      options[j] = tmp;
    }
    return Object.assign({}, question, {
      options: options.map((option) => option.text),
      correct: options.findIndex((option) => option.ok)
    });
  });
}

/* ---------- Общие фрагменты ---------- */

const ring = (percent, big) => `<div class="ring${big ? ' lg' : ''}" style="--p:${percent}"><span>${percent}%</span></div>`;

const pill = (text, iconName, color) =>
  `<span class="pill" style="--c:${color || 'var(--accent)'}">${icon(iconName)}${esc(text)}</span>`;

const disclaimerHTML = () => `
  <div class="disclaimer">${icon('info')}<div>Учебный материал. Не заменяет официальный курс первой помощи и не является медицинской рекомендацией. Действуйте по действующим протоколам и в пределах своей подготовки.</div></div>`;

function callout(kind, text) {
  const name = kind === 'warn' ? 'alert' : kind === 'ok' ? 'check-circle' : 'info';
  return `<div class="callout ${kind}">${icon(name)}<div>${esc(text)}</div></div>`;
}

function toast(message) {
  let element = document.getElementById('toast');
  if (!element) {
    element = document.createElement('div');
    element.id = 'toast';
    element.className = 'toast';
    element.setAttribute('role', 'status');
    document.body.appendChild(element);
  }
  element.textContent = message;
  requestAnimationFrame(() => element.classList.add('show'));
  clearTimeout(toastHandle);
  toastHandle = setTimeout(() => element.classList.remove('show'), 2300);
}

/* ---------- Обновления ---------- */

function showUpdateBar() {
  if (document.getElementById('update-bar')) return;
  const bar = document.createElement('div');
  bar.id = 'update-bar';
  bar.className = 'update-bar';
  bar.setAttribute('role', 'status');
  bar.innerHTML = `<span>Доступна новая версия</span><button class="btn primary" data-action="reload-app">Обновить</button>`;
  document.body.appendChild(bar);
}

async function checkForUpdates() {
  if (!('serviceWorker' in navigator)) return toast('Обновления недоступны в этом браузере');
  const registration = await navigator.serviceWorker.getRegistration();
  if (!registration) return toast('Обновления работают только на сайте по HTTPS');

  const before = (await caches.keys()).sort().join('|');
  try {
    await registration.update();
  } catch (error) {
    return toast('Не удалось проверить обновления');
  }
  await new Promise((resolve) => setTimeout(resolve, 1200));

  const after = (await caches.keys()).sort().join('|');
  if (after !== before) {
    showUpdateBar();
    toast('Загружена новая версия');
  } else {
    toast('У вас последняя версия');
  }
}

/* ---------- Иллюстрации ---------- */

const KULAK_ROWS = [
  ['К', 'Кровотечение', 'жгут или тампонада', 'var(--danger)'],
  ['У', 'Удушье', 'дыхательные пути', 'var(--warning)'],
  ['Л', 'Лёгкие', 'раны груди', 'var(--calm)'],
  ['А', 'Артерии', 'шок, пульс, сознание', 'var(--purple)'],
  ['К', 'Колотун', 'гипотермия: укрыть, согреть', 'var(--accent)']
];

const BARIN_ROWS = [
  ['Б', 'Боль', 'обезболивание по протоколу', 'var(--danger)'],
  ['А', 'Антибиотик', 'по назначению медика', 'var(--warning)'],
  ['Р', 'Раны', 'ревизия и повязки', 'var(--calm)'],
  ['И', 'Иммобилизация', 'шина или фиксация', 'var(--purple)'],
  ['Н', 'Носилки', 'эвакуация и передача', 'var(--accent)']
];

const algoRowHTML = ([letter, title, sub, color]) => `
  <div class="algo-row">
    <span class="algo-letter" style="--c:${color}">${letter}</span>
    <span><span class="algo-title">${esc(title)}</span><br><span class="algo-sub">${esc(sub)}</span></span>
  </div>`;

const TRIAGE_ROWS = [
  ['Немедленно', 'угроза жизни', 'var(--danger)'],
  ['Отсроченно', 'тяжёлые, стабильные', 'var(--warning)'],
  ['Минимально', 'лёгкие ранения', 'var(--success)'],
  ['Ожидание', 'крайне тяжёлые', 'var(--muted)']
];

function illustrationHTML(id, caption) {
  let inner = '';

  if (id === 'zones') {
    inner = `
      <div class="zones">
        <div class="zone z-cold"><span class="zone-label">ХОЛОДНАЯ<small>эвакуация, сортировка</small></span>
          <div class="zone z-warm"><span class="zone-label">ТЁПЛАЯ<small>основная помощь</small></span>
            <div class="zone z-hot"><span class="zone-label">ГОРЯЧАЯ<small>только остановка кровотечения</small></span></div>
          </div>
        </div>
      </div>`;
  } else if (id === 'kulak') {
    inner = `<div class="algo-list">
      <div class="algo-group-name">КУЛАК</div>
      ${KULAK_ROWS.map(algoRowHTML).join('')}
      <div class="algo-group-name">БАРИН</div>
      ${BARIN_ROWS.map(algoRowHTML).join('')}
    </div>`;
  } else if (id === 'triage') {
    inner = `<div class="triage">${TRIAGE_ROWS.map(([title, sub, color]) => `
      <div class="triage-row" style="--c:${color}">
        <span class="triage-bar"></span>
        <span><span class="triage-title">${esc(title)}</span><br><span class="triage-sub">${esc(sub)}</span></span>
      </div>`).join('')}</div>`;
  } else if (id === 'tourniquet') {
    inner = `
      <div class="tq">
        <div class="tq-limb" aria-hidden="true">
          <span class="tq-band"></span>
          <span class="tq-stick"></span>
          <span class="tq-wound"></span>
        </div>
        <ul class="legend">
          <li style="--c:var(--danger)"><span class="dot"></span><span><b>Жгут</b> — 5–7 см выше раны, не на сустав</span></li>
          <li style="--c:var(--muted)"><span class="dot"></span><span><b>Вороток</b> — затягивать до остановки крови</span></li>
          <li style="--c:var(--danger)"><span class="dot"></span><span><b>Рана</b> — источник кровотечения</span></li>
        </ul>
      </div>`;
  } else if (id === 'recovery') {
    inner = `<div class="chips">
      ${['голова запрокинута', 'колено согнуто', 'дышит самостоятельно', 'проверять дыхание каждые 1–2 мин'].map((t) => `<span class="chip">${icon('check')}${esc(t)}</span>`).join('')}
    </div>`;
  } else if (id === 'hypothermia') {
    inner = `<div class="chips">
      ${['изоляция от земли', 'снять мокрое', 'термоодеяло', 'укрыть голову', 'грелки: грудь, подмышки, пах'].map((t) => `<span class="chip">${icon('check')}${esc(t)}</span>`).join('')}
    </div>`;
  } else if (id === 'chestseal') {
    inner = `<div class="chips">
      ${['рана закрыта герметично', 'клапан выпускает воздух', 'следить за дыханием', 'ухудшение — срочная эвакуация'].map((t) => `<span class="chip">${icon('check')}${esc(t)}</span>`).join('')}
    </div>`;
  } else {
    inner = '<div class="empty">Иллюстрация недоступна</div>';
  }

  return `<div class="illus"><div class="illus-box">${inner}</div>${caption ? `<div class="caption">${esc(caption)}</div>` : ''}</div>`;
}

/* ---------- Блоки урока ---------- */

function blockHTML(block) {
  const items = block.items || [];
  switch (block.kind) {
    case 'heading':
      return `<div class="h">${esc(block.text)}</div>`;
    case 'bullets':
      return `<ul class="bullets">${items.map((t) => `<li>${esc(t)}</li>`).join('')}</ul>`;
    case 'numbered':
      return `<ol class="numbered">${items.map((t) => `<li>${esc(t)}</li>`).join('')}</ol>`;
    case 'warning':
      return callout('warn', block.text);
    case 'note':
      return callout('note', block.text);
    case 'checklist':
      return `<ul class="checklist">${items.map((t) => `<li>${icon('check')}<span>${esc(t)}</span></li>`).join('')}</ul>`;
    case 'illustration':
      return illustrationHTML(block.illustration, block.caption);
    default:
      return `<p class="p">${esc(block.text || '')}</p>`;
  }
}

/* ---------- Экраны: обучение ---------- */

function matchesQuery(text, query) {
  const haystack = String(text || '').toLowerCase();
  const words = String(query || '').toLowerCase().split(/\s+/).filter(Boolean);
  if (!words.length) return true;

  return words.every((word) => {
    if (haystack.includes(word)) return true;
    const stem = word.replace(/(ами|ями|ов|ев|ые|ая|ое|ий|ый|ия|ие|ть|ит|ат|ят|ах|ях|ом|ем|ой|ей|ую|юю|а|я|ы|и|у|ю|е|о)$/u, '');
    if (stem.length >= 3 && haystack.includes(stem)) return true;
    const short = word.slice(0, Math.min(4, word.length));
    return short.length >= 4 && haystack.includes(short);
  });
}

function filteredModules() {
  const query = state.query.trim();
  if (!query) return content.modules;
  return content.modules.filter((m) =>
    matchesQuery(m.title, query) ||
    matchesQuery(m.subtitle, query) ||
    m.lessons.some((l) => matchesQuery(l.title, query) || matchesQuery(l.summary, query))
  );
}

function modulesRegionHTML(modules) {
  if (!modules.length) {
    return `<div class="card tight"><div class="strong small">Ничего не найдено</div><div class="tiny muted">Попробуйте другое слово: «жгут», «дыхание», «шок».</div></div>`;
  }
  return modules.map((m) => {
    const done = moduleDone(m);
    return `<button class="module" data-action="open-module" data-id="${esc(m.id)}">
      <span class="module-icon" style="--c:${tint(m)}">${icon(moduleIcon(m))}</span>
      <span class="module-main">
        <span class="module-title">${esc(m.title)}</span>
        <span class="module-sub">${esc(m.subtitle)}</span>
        <span class="module-meta">
          ${pill(`${done}/${m.lessons.length}`, 'check', done === m.lessons.length ? 'var(--success)' : tint(m))}
          ${pill(`${moduleMinutes(m)} мин`, 'clock', 'var(--muted)')}
        </span>
        <span class="bar" style="margin-top:5px"><i style="width:${modulePercent(m)}%;background:${tint(m)}"></i></span>
      </span>
      <span class="module-chev">${icon('chevron')}</span>
    </button>`;
  }).join('');
}

function learnScreen() {
  const modules = filteredModules();
  const bookmarked = allLessons().filter((l) => store.bookmarks.includes(l.id));

  return {
    title: 'Полевая помощь',
    action: `<button class="icon-btn" data-action="settings" aria-label="Настройки">${icon('gear')}</button>`,
    html: `<div class="screen">
      <div class="card hero">
        <div class="hero-top">
          <span class="hero-icon">${icon('case')}</span>
          <div>
            <div class="hero-title">Полевая помощь</div>
            <div class="hero-sub">Первый ответ до эвакуации</div>
          </div>
        </div>
        <p class="hero-text">Короткие уроки, интерактивный алгоритм и проверка знаний. Всё работает офлайн.</p>
      </div>

      ${installHintHTML()}

      <div class="search">
        ${icon('search')}
        <input id="search" type="text" placeholder="Поиск по темам" value="${esc(state.query)}" autocomplete="off" autocapitalize="off" spellcheck="false" aria-label="Поиск по темам">
        <button class="search-clear" data-action="clear-search" aria-label="Очистить поиск" ${state.query ? '' : 'hidden'}>${icon('x')}</button>
      </div>

      ${bootError ? callout('warn', bootError) : ''}

      ${state.query ? '' : `<div class="card row">
        ${ring(overallPercent())}
        <div class="stack" style="gap:2px">
          <div class="strong small">Изучено ${completedCount()} из ${totalLessons()} уроков</div>
          <div class="tiny muted">${content.modules.length} модулей · ${totalMinutes()} мин материала</div>
          ${store.quizBest != null ? `<div class="tiny muted">Лучший результат проверки: ${store.quizBest}%</div>` : ''}
        </div>
      </div>`}

      <div class="stack">
        <div class="section-title" id="modules-title">${state.query ? 'Результаты поиска' : 'Модули'}</div>
        <div id="modules-region" class="stack">${modulesRegionHTML(modules)}</div>
      </div>

      ${state.query ? '' : bookmarksHTML(bookmarked)}

      ${disclaimerHTML()}
    </div>`
  };
}

function installHintHTML() {
  const hidden = localStorage.getItem(HKEY) === '1';
  const standalone = window.matchMedia('(display-mode: standalone)').matches || window.navigator.standalone === true;
  if (hidden || standalone) return '';
  return `<div class="card tight stack" style="gap:8px">
    <div class="strong small">Установить на iPhone</div>
    <div class="tiny muted">Safari → «Поделиться» → «На экран "Домой"». Тогда приложение откроется на весь экран и будет работать без интернета.</div>
    <button class="btn ghost slim" data-action="hide-hint" style="align-self:flex-start">Понятно</button>
  </div>`;
}

function bookmarksHTML(lessons) {
  if (!lessons.length) return '';
  return `<div class="stack">
    <div class="section-title">Закладки</div>
    ${lessons.map((l) => `<button class="lesson" data-action="open-lesson" data-id="${esc(l.id)}">
      <span class="lesson-num">${icon('bookmark')}</span>
      <span class="lesson-main">
        <span class="lesson-title">${esc(l.title)}</span>
        <span class="lesson-sub">${l.minutes} мин</span>
      </span>
      ${icon('chevron')}
    </button>`).join('')}
  </div>`;
}

function moduleScreen(id) {
  const module = findModule(id);
  if (!module) return notFoundScreen();
  return {
    title: module.title,
    sub: module.subtitle,
    back: true,
    html: `<div class="screen">
      <div class="card">
        <div class="row" style="align-items:flex-start">
          <span class="module-icon" style="--c:${tint(module)}">${icon(moduleIcon(module))}</span>
          <div class="stack" style="gap:2px;flex:1">
            <div class="hero-title" style="font-size:1.08rem">${esc(module.title)}</div>
            <div class="small muted">${esc(module.subtitle)}</div>
          </div>
        </div>
        <div class="row" style="margin-top:12px;gap:10px">
          <div class="bar" style="flex:1"><i style="width:${modulePercent(module)}%;background:${tint(module)}"></i></div>
          <span class="tiny muted">${moduleDone(module)} из ${module.lessons.length}</span>
        </div>
      </div>

      <div class="section-title">Уроки</div>
      <div class="list">${module.lessons.map((lesson, index) => lessonRow(lesson, index + 1)).join('')}</div>
      ${disclaimerHTML()}
    </div>`
  };
}

function lessonRow(lesson, index) {
  const done = store.completed.includes(lesson.id);
  const marked = store.bookmarks.includes(lesson.id);
  return `<button class="lesson" data-action="open-lesson" data-id="${esc(lesson.id)}">
    <span class="lesson-num ${done ? 'done' : ''}">${done ? icon('check') : index}</span>
    <span class="lesson-main">
      <span class="lesson-title">${esc(lesson.title)}</span>
      <span class="lesson-sub">${esc(lesson.summary)}</span>
      <span class="lesson-meta">
        ${pill(`${lesson.minutes} мин`, 'clock', 'var(--muted)')}
        ${marked ? `<span class="pill" style="--c:var(--accent)">${icon('bookmark')}в закладках</span>` : ''}
      </span>
    </span>
    ${icon('chevron')}
  </button>`;
}

function lessonScreen(id) {
  const lesson = findLesson(id);
  if (!lesson) return notFoundScreen();
  const module = lessonModule(id);
  const done = store.completed.includes(lesson.id);
  const marked = store.bookmarks.includes(lesson.id);

  return {
    title: lesson.title,
    sub: module ? module.title : '',
    back: true,
    action: `<button class="icon-btn bookmark ${marked ? 'active' : ''}" data-action="toggle-bookmark" data-id="${esc(lesson.id)}" aria-label="${marked ? 'Убрать из закладок' : 'Добавить в закладки'}" aria-pressed="${marked}">${icon(marked ? 'bookmark-fill' : 'bookmark')}</button>`,
    html: `<div class="screen">
      <div class="row wrap">
        ${pill(`${lesson.minutes} мин`, 'clock', 'var(--accent)')}
        ${module ? pill(module.title, moduleIcon(module), tint(module)) : ''}
      </div>
      <p class="small muted">${esc(lesson.summary)}</p>

      <div class="prose">${lesson.blocks.map(blockHTML).join('')}</div>

      <div class="card tight stack">
        <div class="small strong">${done ? 'Урок изучен' : 'Отметьте, когда разберётесь с темой'}</div>
        <button class="btn ${done ? '' : 'primary'}" data-action="toggle-complete" data-id="${esc(lesson.id)}">
          ${icon(done ? 'reset' : 'check')} ${done ? 'Снять отметку' : 'Отметить как изученное'}
        </button>
      </div>

      ${disclaimerHTML()}
    </div>`
  };
}

/* ---------- Экран: алгоритм ---------- */

function algorithmScreen() {
  if (state.alg.finished) {
    return {
      title: 'Алгоритм КУЛАК и БАРИН',
      html: `<div class="screen">
        <div class="card stack">
          <div class="row">
            <span class="hero-icon" style="width:44px;height:44px;border-radius:12px;background:color-mix(in srgb, var(--success) 16%, transparent);color:var(--success)">${icon('check-circle')}</span>
            <div class="stack" style="gap:1px">
              <div class="strong">Алгоритм пройден</div>
              <div class="tiny muted">КУЛАК → БАРИН · ${ALGO.length} шагов</div>
            </div>
          </div>
          <p class="small muted">Сначала «КУЛАК» — то, что убивает в первые минуты. Затем «БАРИН» — боль, раны, иммобилизация и эвакуация. Если состояние ухудшилось, возвращайтесь к «КУЛАК».</p>
          <button class="btn primary" data-action="alg-restart">${icon('reset')} Пройти заново</button>
        </div>

        <div class="card tight row" style="align-items:flex-start">
          ${icon('timer')}
          <div><div class="strong small">Наложили жгут?</div><div class="tiny muted">Запустите таймер в «Инструментах» и запишите время наложения.</div></div>
        </div>

        ${store.quizBest != null ? `<div class="tiny muted">Лучший результат проверки: ${store.quizBest}%</div>` : ''}
        ${disclaimerHTML()}
      </div>`
    };
  }

  const step = ALGO[state.alg.step];
  const selected = state.alg.selected;
  const answered = selected !== null;

  const letterRow = (group) => {
    const chips = [];
    for (let index = group.from; index <= group.to; index += 1) {
      const cls = index === state.alg.step ? 'active' : index < state.alg.step ? 'done' : '';
      chips.push(`<span class="letter ${cls}">${ALGO[index].letter}</span>`);
      if (index < group.to) chips.push(`<span class="letter-line ${index < state.alg.step ? 'done' : ''}"></span>`);
    }
    return chips.join('');
  };

  const stage = ALGO_STAGES.find((group) => state.alg.step >= group.from && state.alg.step <= group.to) || ALGO_STAGES[0];

  const options = step.options.map((option, index) => {
    let cls = '';
    if (answered) {
      if (option.ok) cls = 'correct';
      else if (index === selected) cls = 'wrong';
    }
    const mark = answered ? (option.ok ? 'check-circle' : index === selected ? 'x' : 'circle') : 'circle';
    return `<button class="option ${cls}" data-action="alg-option" data-index="${index}" ${answered ? 'disabled' : ''}>
      ${icon(mark)}<span>${esc(option.text)}</span>
    </button>`;
  }).join('');

  const chosen = answered ? step.options[selected] : null;

  return {
    title: 'Алгоритм КУЛАК и БАРИН',
    html: `<div class="screen">
      <div class="letters-block">${ALGO_STAGES.map((group) => `
        <div class="letters-stage">
          <span class="stage-name">${esc(group.name)} <span class="stage-hint">${esc(group.hint)}</span></span>
          <div class="letters">${letterRow(group)}</div>
        </div>`).join('')}</div>

      <div class="card stack">
        <div class="row">
          <span class="hero-icon" style="width:42px;height:42px;border-radius:12px;font-size:1.1rem">${step.letter}</span>
          <div class="stack" style="gap:1px">
            <div class="strong">${esc(step.title)}</div>
            <div class="tiny muted">${esc(stage.name)} · шаг ${state.alg.step + 1} из ${ALGO.length}</div>
          </div>
        </div>
        <p class="small">${esc(step.prompt)}</p>
        <div class="options">${options}</div>
      </div>

      ${chosen ? `<div id="feedback">${callout(chosen.ok ? 'ok' : 'warn', chosen.feedback)}</div>
        <button class="btn primary" data-action="alg-next">${state.alg.step + 1 < ALGO.length ? 'Следующий шаг' : 'Завершить'}</button>` : ''}

      ${disclaimerHTML()}
    </div>`
  };
}

/* ---------- Экран: проверка ---------- */

function quizScreen() {
  const questions = content.quiz || [];

  if (!questions.length) {
    return { title: 'Проверка знаний', html: `<div class="screen"><div class="card"><div class="empty">Нет вопросов. Проверьте content.json.</div></div></div>` };
  }

  if (state.quiz.finished) {
    const total = questions.length;
    const percent = Math.round((state.quiz.score / total) * 100);
    let verdict = { title: 'Нужно повторить', text: 'Начните с модуля «Основы» и алгоритма «КУЛАК», затем вернитесь к проверке.', color: 'var(--danger)' };
    if (percent >= 90) verdict = { title: 'Отличный результат', text: 'Материал усвоен. Повторите алгоритм через несколько дней, чтобы навык закрепился.', color: 'var(--success)' };
    else if (percent >= 70) verdict = { title: 'Хороший результат', text: 'Основа есть. Пробегитесь по темам, где были ошибки, и пройдите проверку ещё раз.', color: 'var(--accent)' };
    else if (percent >= 50) verdict = { title: 'Есть над чем поработать', text: 'Перечитайте модули про кровотечения и дыхание — это ключевые темы.', color: 'var(--warning)' };

    return {
      title: 'Проверка знаний',
      html: `<div class="screen">
        <div class="card result">
          ${ring(percent, true)}
          <div class="result-title">${esc(verdict.title)}</div>
          <div class="small muted">Верных ответов: ${state.quiz.score} из ${total}</div>
          <div class="small muted">${esc(verdict.text)}</div>
        </div>
        ${store.quizBest != null ? `<div class="trophy">${icon('trophy')} Лучший результат: ${store.quizBest}%</div>` : ''}
        <button class="btn primary" data-action="quiz-restart">${icon('reset')} Пройти ещё раз</button>
        ${disclaimerHTML()}
      </div>`
    };
  }

  const current = questions[state.quiz.index];
  const answered = state.quiz.selected !== null;

  const options = current.options.map((text, index) => {
    let cls = '';
    if (answered) {
      if (index === current.correct) cls = 'correct';
      else if (index === state.quiz.selected) cls = 'wrong';
    }
    const mark = answered ? (index === current.correct ? 'check-circle' : index === state.quiz.selected ? 'x' : 'circle') : 'circle';
    return `<button class="option ${cls}" data-action="quiz-option" data-index="${index}" ${answered ? 'disabled' : ''}>
      ${icon(mark)}<span>${esc(text)}</span>
    </button>`;
  }).join('');

  return {
    title: 'Проверка знаний',
    html: `<div class="screen">
      <div class="qhead">
        <div class="qmeta"><span>Вопрос ${state.quiz.index + 1} из ${questions.length}</span><span class="score-ok">${state.quiz.score} верно</span></div>
        <div class="bar"><i style="width:${(state.quiz.index / questions.length) * 100}%"></i></div>
      </div>

      <h2 style="font-size:1.12rem">${esc(current.question)}</h2>
      <div class="options">${options}</div>

      ${answered ? `<div id="feedback">${callout(state.quiz.selected === current.correct ? 'ok' : 'warn', current.explanation)}</div>
        <button class="btn primary" data-action="quiz-next">${state.quiz.index + 1 < questions.length ? 'Следующий вопрос' : 'Показать результат'}</button>` : ''}

      ${disclaimerHTML()}
    </div>`
  };
}

/* ---------- Экран: инструменты ---------- */

function toolRow(action, id, title, sub, iconName, color) {
  return `<button class="tool-row" data-action="${action}" data-id="${id}">
    <span class="tool-icon" style="--c:${color}">${icon(iconName)}</span>
    <span class="tool-main"><span class="tool-title">${title}</span><br><span class="tool-sub">${sub}</span></span>
    ${icon('chevron')}
  </button>`;
}

function toolsScreen() {
  return {
    title: 'Инструменты',
    html: `<div class="screen">
      <div class="section-title">На месте</div>
      <div class="stack">
        ${toolRow('open-tool', 'timer', 'Таймер жгута', 'Время наложения и напоминание', 'timer', 'var(--danger)')}
        ${toolRow('open-tool', 'mist', 'Карточка MIST', 'Короткая передача пострадавшего', 'doc', 'var(--calm)')}
        ${toolRow('open-tool', 'ifak', 'Аптечка', 'Проверка комплектации', 'case', 'var(--success)')}
      </div>

      <div class="section-title">Справочник</div>
      <div class="stack">
        ${toolRow('open-tool', 'reference', 'Шпаргалки', 'Ключевые действия по темам', 'book', 'var(--accent)')}
        ${toolRow('open-tool', 'about', 'О приложении', 'Источники и дисклеймер', 'info', 'var(--muted)')}
      </div>

      ${disclaimerHTML()}
    </div>`
  };
}

function toolScreen(id) {
  switch (id) {
    case 'timer': return timerScreen();
    case 'mist': return mistScreen();
    case 'ifak': return ifakScreen();
    case 'reference': return referenceScreen();
    case 'about': return aboutScreen();
    default: return notFoundScreen();
  }
}

/* ---------- Таймер ---------- */

function formatDuration(ms) {
  const total = Math.max(0, Math.floor(ms / 1000));
  const h = Math.floor(total / 3600);
  const m = Math.floor((total % 3600) / 60);
  const s = total % 60;
  const mm = String(m).padStart(2, '0');
  const ss = String(s).padStart(2, '0');
  return h > 0 ? `${h}:${mm}:${ss}` : `${mm}:${ss}`;
}

function timerScreen() {
  const sites = ['Бедро', 'Плечо', 'Предплечье', 'Голень', 'Другое'];

  if (timer.start) {
    const startTime = new Date(timer.start);
    const clock = startTime.toLocaleTimeString('ru-RU', { hour: '2-digit', minute: '2-digit', second: '2-digit' });
    return {
      title: 'Таймер жгута',
      back: true,
      html: `<div class="screen">
        <div class="card stack">
          <div class="row"><span class="pill" style="--c:var(--danger)">${icon('timer')}жгут наложен</span><span style="flex:1"></span><span class="tiny muted">${esc(timer.site)}</span></div>
          <div class="timer-big" data-timer>${formatDuration(Date.now() - timer.start)}</div>
          <div class="timer-site">Начало: ${clock}</div>
          <button class="btn danger" data-action="timer-stop">${icon('reset')} Сбросить таймер</button>
        </div>

        <div class="card stack">
          <div class="strong small">Памятка</div>
          <ul class="bullets">
            <li>Запишите время наложения на жгуте, коже или в карточке.</li>
            <li>Сообщите это время при передаче пострадавшего.</li>
            <li>Не ослабляйте и не снимайте жгут без медицинских показаний.</li>
            <li>Таймер — подсказка для памяти, а не замена записи.</li>
          </ul>
        </div>
        ${disclaimerHTML()}
      </div>`
    };
  }

  return {
    title: 'Таймер жгута',
    back: true,
    html: `<div class="screen">
      <div class="card stack">
        <div class="strong small">Где наложен жгут?</div>
        <div class="chips">
          ${sites.map((site) => `<button class="chip" data-action="site" data-site="${esc(site)}" style="${state.site === site ? 'background:var(--accent);color:var(--on-accent)' : ''}">${esc(site)}</button>`).join('')}
        </div>
        <button class="btn primary" data-action="timer-start">${icon('timer')} Запустить таймер</button>
      </div>

      <div class="card stack">
        <div class="strong small">Памятка</div>
        <ul class="bullets">
          <li>Запишите время наложения на жгуте, коже или в карточке.</li>
          <li>Сообщите это время при передаче пострадавшего.</li>
          <li>Не ослабляйте и не снимайте жгут без медицинских показаний.</li>
          <li>Таймер — подсказка для памяти, а не замена записи.</li>
        </ul>
      </div>
      ${disclaimerHTML()}
    </div>`
  };
}

/* ---------- MIST ---------- */

function mistScreen() {
  return {
    title: 'Карточка MIST',
    back: true,
    html: `<div class="screen">
      <div class="card stack">
        <div class="field">
          <label for="mist-m">M — механизм и время</label>
          <textarea id="mist-m" rows="2" placeholder="Например: ДТП, 14:20"></textarea>
        </div>
        <div class="field">
          <label for="mist-i">I — повреждения</label>
          <textarea id="mist-i" rows="2" placeholder="Например: рана бедра, жгут"></textarea>
        </div>
        <div class="field">
          <label for="mist-s">S — признаки</label>
          <textarea id="mist-s" rows="2" placeholder="Дыхание, пульс, сознание"></textarea>
        </div>
        <div class="field">
          <label for="mist-t">T — помощь и время</label>
          <textarea id="mist-t" rows="2" placeholder="Что сделано и во сколько"></textarea>
        </div>
        <button class="btn primary" data-action="share-mist">${icon('share')} Отправить карточку</button>
        <div class="tiny muted">Пустые поля помечаются прочерком. На iPhone откроется системное меню «Поделиться».</div>
      </div>
      ${disclaimerHTML()}
    </div>`
  };
}

function mistText() {
  const value = (id) => {
    const field = document.getElementById(id);
    const text = field ? field.value.trim() : '';
    return text || '—';
  };
  return [
    'ПЕРЕДАЧА ПОСТРАДАВШЕГО (MIST)',
    '',
    `M — механизм и время: ${value('mist-m')}`,
    `I — повреждения: ${value('mist-i')}`,
    `S — признаки: ${value('mist-s')}`,
    `T — помощь и время: ${value('mist-t')}`,
    '',
    'Подготовлено в приложении «Полевая помощь».'
  ].join('\n');
}

async function shareMist() {
  const text = mistText();
  if (navigator.share) {
    try {
      await navigator.share({ title: 'Передача пострадавшего (MIST)', text });
      return;
    } catch (error) {
      if (error && error.name === 'AbortError') return;
    }
  }
  try {
    await navigator.clipboard.writeText(text);
    toast('Карточка скопирована');
  } catch (error) {
    toast('Не удалось скопировать');
  }
}

/* ---------- Аптечка ---------- */

const IFAK_ITEMS = [
  'Турникет (жгут) — минимум один',
  'Гемостатическое средство',
  'Окклюзионная наклейка или герметичная повязка',
  'Бинты и давящая повязка',
  'Ножницы',
  'Термоодеяло',
  'Перчатки и защитные очки',
  'Маркер и карточка для записи времени',
  'Пластырь и антисептик',
  'Фонарь'
];

function ifakScreen() {
  const checked = IFAK_ITEMS.filter((item) => store.ifak.includes(item)).length;
  const percent = Math.round((checked / IFAK_ITEMS.length) * 100);

  return {
    title: 'Аптечка',
    back: true,
    html: `<div class="screen">
      <div class="card row">
        ${ring(percent)}
        <div class="stack" style="gap:2px">
          <div class="strong small">Проверено ${checked} из ${IFAK_ITEMS.length}</div>
          <div class="tiny muted">Отметьте, что есть в наличии. Отметки сохраняются.</div>
        </div>
      </div>

      <div class="card tight">
        <ul class="checklist">
          ${IFAK_ITEMS.map((item) => {
            const on = store.ifak.includes(item);
            return `<li>
              <button class="btn ghost slim" data-action="ifak-toggle" data-item="${esc(item)}" style="padding:0;min-width:28px;width:auto" aria-pressed="${on}">
                ${icon(on ? 'check-circle' : 'circle')}
              </button>
              <span style="${on ? 'opacity:.6;text-decoration:line-through' : ''}">${esc(item)}</span>
            </li>`;
          }).join('')}
        </ul>
      </div>

      <div class="card tight"><div class="tiny muted">Состав зависит от задачи и уровня подготовки. Проверяйте сроки годности и целостность упаковки.</div></div>
      ${disclaimerHTML()}
    </div>`
  };
}

/* ---------- Шпаргалки ---------- */

const REFERENCE = [
  { title: 'КУЛАК', icon: 'book', color: 'var(--danger)', points: ['К — кровотечение: жгут или тампонада', 'У — удушье: проходимость дыхательных путей', 'Л — лёгкие: раны груди, пневмоторакс', 'А — артерии: шок, пульс, сознание', 'К — колотун: гипотермия, укрыть и согреть'] },
  { title: 'БАРИН', icon: 'shield', color: 'var(--accent)', points: ['Б — боль: обезболивание по протоколу', 'А — антибиотик: по назначению медика', 'Р — раны: ревизия всего тела и повязки', 'И — иммобилизация: шина или фиксация', 'Н — носилки: эвакуация и передача по MIST'] },
  { title: 'Жгут', icon: 'drop', color: 'var(--danger)', points: ['5–7 см выше раны, не на сустав', 'Затягивать до полной остановки крови', 'Не помогает — второй жгут рядом или выше', 'Время наложения — записать и передать', 'Не ослаблять без медицинских показаний'] },
  { title: 'Тампонада раны', icon: 'shield', color: 'var(--danger)', points: ['Плотно заполнить рану до дна', 'Давить обеими руками не менее 3 минут', 'Наложить давящую повязку', 'Пропиталась — добавить слой, не снимая старый'] },
  { title: 'Грудная клетка', icon: 'lungs', color: 'var(--calm)', points: ['Осмотреть грудь спереди и сзади', 'Закрыть рану герметично', 'Следить за дыханием и сознанием', 'Ухудшение — срочная эвакуация'] },
  { title: 'Гипотермия', icon: 'thermo', color: 'var(--calm)', points: ['Изолировать от земли', 'Снять мокрую одежду', 'Укрыть, включая голову', 'Согревать грудь, подмышки, пах'] },
  { title: 'Передача MIST', icon: 'doc', color: 'var(--purple)', points: ['M — механизм и время', 'I — повреждения', 'S — признаки', 'T — помощь и время'] },
  { title: 'Вызов помощи', icon: 'phone', color: 'var(--warning)', points: ['Единый номер: 112', 'Адрес и ориентиры', 'Что случилось и сколько пострадавших', 'Угрозы на месте и подходы'] }
];

function referenceScreen() {
  return {
    title: 'Шпаргалки',
    back: true,
    html: `<div class="screen">
      ${REFERENCE.map((card) => `<div class="card stack">
        <div class="row">
          <span class="tool-icon" style="--c:${card.color}">${icon(card.icon)}</span>
          <div class="strong">${esc(card.title)}</div>
        </div>
        <ul class="bullets">${card.points.map((point) => `<li>${esc(point)}</li>`).join('')}</ul>
      </div>`).join('')}
      ${disclaimerHTML()}
    </div>`
  };
}

/* ---------- О приложении ---------- */

const SOURCES = [
  ['Stop the Bleed', 'https://www.stopthebleed.org'],
  ['TCCC / Deployed Medicine', 'https://deployedmedicine.com'],
  ['Международный Комитет Красного Креста', 'https://www.icrc.org/ru']
];

function aboutScreen() {
  return {
    title: 'О приложении',
    back: true,
    html: `<div class="screen">
      <div class="card stack">
        <div class="hero-title" style="font-size:1.1rem">Полевая помощь</div>
        <div class="small muted">Учебное приложение по основам первой помощи в полевых условиях. Версия 1.0. Устанавливается на iPhone как веб-приложение и работает офлайн.</div>
      </div>

      <div class="card stack">
        <div class="strong">Статус проекта</div>
        <div class="small muted">Это самостоятельный учебный проект, не связанный с какой-либо организацией или ведомством. Тексты и иллюстрации подготовлены специально для приложения и обобщают открытые рекомендации по первой помощи.</div>
      </div>

      <div class="card stack">
        <div class="strong">Важно</div>
        <div class="small muted">Материалы не заменяют очный курс и не являются медицинской рекомендацией. Приёмы выполняйте только в пределах своей подготовки и по действующим протоколам.</div>
      </div>

      <div class="section-title">Источники для сверки</div>
      <div class="card tight">
        ${SOURCES.map(([title, url]) => `<a class="list-row" href="${url}" target="_blank" rel="noopener noreferrer" style="text-decoration:none;color:inherit;justify-content:space-between">
          <span>${esc(title)}</span>${icon('share')}
        </a>`).join('')}
      </div>

      <div class="tiny muted">© 2026. Учебный проект.</div>
      ${disclaimerHTML()}
    </div>`
  };
}

/* ---------- Настройки ---------- */

function settingsScreen() {
  return {
    title: 'Настройки',
    back: true,
    html: `<div class="screen">
      <div class="card stack">
        <div class="strong small">Размер текста</div>
        <div class="segmented">
          ${[[15, 'Мелкий'], [17, 'Обычный'], [19, 'Крупный']].map(([size, label]) =>
            `<button class="${store.textScale === size ? 'active' : ''}" data-action="text-scale" data-value="${size}">${label}</button>`).join('')}
        </div>
      </div>

      <div class="card stack">
        <div class="row between"><span class="small">Изучено уроков</span><span class="small strong">${completedCount()} из ${totalLessons()}</span></div>
        ${store.quizBest != null ? `<div class="row between"><span class="small">Лучший результат</span><span class="small strong">${store.quizBest}%</span></div>` : ''}
        <button class="btn danger" data-action="reset-progress">${icon('reset')} Сбросить прогресс</button>
      </div>

      <div class="card stack">
        <button class="btn" data-action="open-tool" data-id="about">${icon('info')} Источники и дисклеймер</button>
        <a class="btn" href="support.html" target="_blank" rel="noopener">${icon('doc')} Поддержка</a>
        <a class="btn" href="privacy.html" target="_blank" rel="noopener">${icon('shield')} Конфиденциальность</a>
      </div>

      <div class="card stack">
        <div class="row between"><span class="small">Версия</span><span class="small strong">${APP_VERSION}</span></div>
        <button class="btn" data-action="check-updates">${icon('reset')} Проверить обновления</button>
      </div>

      ${disclaimerHTML()}
      <div class="tiny muted" style="text-align:center">Версия ${APP_VERSION} · PWA</div>
    </div>`
  };
}

/* ---------- Оболочка ---------- */

function notFoundScreen() {
  return {
    title: 'Не найдено',
    back: true,
    html: `<div class="screen">${callout('warn', 'Раздел не найден. Вернитесь назад.')}</div>`
  };
}

function currentScreen() {
  const top = state.stack[state.stack.length - 1];
  if (top) {
    if (top.type === 'module') return moduleScreen(top.id);
    if (top.type === 'lesson') return lessonScreen(top.id);
    if (top.type === 'tool') return toolScreen(top.id);
    if (top.type === 'settings') return settingsScreen();
  }
  if (state.tab === 'algorithm') return algorithmScreen();
  if (state.tab === 'quiz') return quizScreen();
  if (state.tab === 'tools') return toolsScreen();
  return learnScreen();
}

function headerHTML(screen) {
  return `<header class="header">
    ${screen.back ? `<button class="icon-btn" data-action="back" aria-label="Назад">${icon('back')}</button>` : ''}
    <h1 class="header-title">${esc(screen.title)}${screen.sub ? `<span class="header-sub">${esc(screen.sub)}</span>` : ''}</h1>
    ${screen.action || ''}
  </header>`;
}

function tabbarHTML() {
  const root = state.stack.length === 0;
  return `<nav class="tabbar" aria-label="Разделы">
    <div class="tabbar-inner">
      ${TABS.map((tab) => `<button class="tab ${root && state.tab === tab.id ? 'active' : ''}" data-action="tab" data-tab="${tab.id}">
        ${icon(tab.icon)}<span>${tab.label}</span>
      </button>`).join('')}
    </div>
  </nav>`;
}

function render(options) {
  const opts = options || {};
  const screen = currentScreen();
  const app = document.getElementById('app');
  if (!app) return;
  app.innerHTML = `${headerHTML(screen)}<main class="main">${screen.html}</main>${tabbarHTML()}`;
  if (opts.top) {
    window.scrollTo({ top: 0, behavior: 'auto' });
  }
  if (opts.focusFeedback) {
    const feedback = document.getElementById('feedback');
    if (feedback) feedback.scrollIntoView({ behavior: 'smooth', block: 'center' });
  }
}

/* ---------- Действия ---------- */

function setTab(tabId) {
  state.tab = tabId;
  state.stack = [];
  state.query = '';
  render({ top: true });
}

function openModule(id) {
  state.stack.push({ type: 'module', id });
  render({ top: true });
}

function openLesson(id) {
  state.stack.push({ type: 'lesson', id });
  render({ top: true });
}

function openTool(id) {
  state.stack.push({ type: 'tool', id });
  render({ top: true });
}

function toggleComplete(id) {
  const index = store.completed.indexOf(id);
  if (index >= 0) store.completed.splice(index, 1);
  else store.completed.push(id);
  saveStore();
  render();
}

function toggleBookmark(id) {
  const index = store.bookmarks.indexOf(id);
  if (index >= 0) store.bookmarks.splice(index, 1);
  else store.bookmarks.push(id);
  saveStore();
  render();
}

function algorithmOption(index) {
  if (state.alg.selected !== null) return;
  state.alg.selected = Number(index);
  render({ focusFeedback: true });
}

function algorithmNext() {
  if (state.alg.step + 1 < ALGO.length) {
    state.alg.step += 1;
    state.alg.selected = null;
  } else {
    state.alg.finished = true;
  }
  render({ top: true });
}

function algorithmRestart() {
  state.alg = { step: 0, selected: null, finished: false };
  render({ top: true });
}

function quizOption(index) {
  const questions = content.quiz || [];
  const current = questions[state.quiz.index];
  if (!current || state.quiz.selected !== null) return;
  const value = Number(index);
  state.quiz.selected = value;
  if (value === current.correct) state.quiz.score += 1;
  render({ focusFeedback: true });
}

function quizNext() {
  const questions = content.quiz || [];
  if (state.quiz.index + 1 < questions.length) {
    state.quiz.index += 1;
    state.quiz.selected = null;
  } else {
    state.quiz.finished = true;
    const percent = Math.round((state.quiz.score / questions.length) * 100);
    if (store.quizBest == null || percent > store.quizBest) {
      store.quizBest = percent;
      saveStore();
    }
  }
  render({ top: true });
}

function quizRestart() {
  state.quiz = { index: 0, selected: null, score: 0, finished: false };
  render({ top: true });
}

function applyTextScale() {
  const allowed = [15, 17, 19];
  const size = allowed.includes(store.textScale) ? store.textScale : 17;
  document.documentElement.style.fontSize = `${size}px`;
}

function resetProgress() {
  if (!window.confirm('Сбросить прогресс? Отметки об изученных уроках и закладки будут удалены.')) return;
  store.completed = [];
  store.bookmarks = [];
  store.quizBest = null;
  saveStore();
  render();
  toast('Прогресс сброшен');
}

function ifakToggle(item) {
  const index = store.ifak.indexOf(item);
  if (index >= 0) store.ifak.splice(index, 1);
  else store.ifak.push(item);
  saveStore();
  render();
}

function handleAction(action, element) {
  const id = element.dataset.id;
  const value = element.dataset.value;

  switch (action) {
    case 'tab': return setTab(element.dataset.tab);
    case 'back':
      state.stack.pop();
      return render({ top: true });
    case 'open-module': return openModule(id);
    case 'open-lesson': return openLesson(id);
    case 'open-tool': return openTool(id);
    case 'settings':
      state.stack.push({ type: 'settings' });
      return render({ top: true });
    case 'toggle-complete': return toggleComplete(id);
    case 'toggle-bookmark': return toggleBookmark(id);
    case 'clear-search':
      state.query = '';
      return render();
    case 'hide-hint':
      localStorage.setItem(HKEY, '1');
      return render();
    case 'alg-option': return algorithmOption(element.dataset.index);
    case 'alg-next': return algorithmNext();
    case 'alg-restart': return algorithmRestart();
    case 'quiz-option': return quizOption(element.dataset.index);
    case 'quiz-next': return quizNext();
    case 'quiz-restart': return quizRestart();
    case 'site':
      state.site = element.dataset.site;
      return render();
    case 'timer-start':
      timer = { start: Date.now(), site: state.site || 'Бедро' };
      saveTimer();
      render({ top: true });
      return toast('Таймер запущен');
    case 'timer-stop':
      timer = { start: null, site: state.site || 'Бедро' };
      saveTimer();
      return render({ top: true });
    case 'share-mist': return shareMist();
    case 'ifak-toggle': return ifakToggle(element.dataset.item);
    case 'text-scale':
      store.textScale = Number(value);
      saveStore();
      applyTextScale();
      return render();
    case 'reset-progress': return resetProgress();
    case 'check-updates':
      checkForUpdates();
      return undefined;
    case 'reload-app':
      location.reload();
      return undefined;
    default:
      return undefined;
  }
}

/* ---------- События ---------- */

document.addEventListener('click', (event) => {
  const element = event.target.closest('[data-action]');
  if (!element) return;
  if (element.tagName === 'A') return;
  handleAction(element.dataset.action, element);
});

document.addEventListener('input', (event) => {
  if (event.target.id !== 'search') return;
  state.query = event.target.value;
  const caret = event.target.selectionStart;
  render();
  const input = document.getElementById('search');
  if (input) {
    input.focus();
    try { input.setSelectionRange(caret, caret); } catch (error) { /* ignore */ }
  }
});

/* ---------- Инициализация ---------- */

function tickTimer() {
  $$('[data-timer]').forEach((element) => {
    if (timer.start) {
      element.textContent = formatDuration(Date.now() - timer.start);
    }
  });
}

async function boot() {
  applyTextScale();

  try {
    const response = await fetch('content.json', { cache: 'no-cache' });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const data = await response.json();
    if (!Array.isArray(data.modules) || !Array.isArray(data.quiz)) throw new Error('bad content');
    data.quiz = prepareQuiz(data.quiz);
    content = data;
  } catch (error) {
    bootError = 'Не удалось загрузить content.json. Откройте приложение через локальный сервер или проверьте файл.';
  }

  render();
  setInterval(tickTimer, 1000);
  tickTimer();

  const localHost = location.hostname === 'localhost' || location.hostname === '127.0.0.1';
  if ('serviceWorker' in navigator && (location.protocol === 'https:' || localHost)) {
    const hadController = Boolean(navigator.serviceWorker.controller);

    navigator.serviceWorker.addEventListener('controllerchange', () => {
      // Первая установка не считается обновлением — перезагружать нечего.
      if (hadController) showUpdateBar();
    });

    navigator.serviceWorker.register('sw.js').then((registration) => {
      // Тихая проверка обновлений при каждом запуске и возврате в приложение.
      registration.update().catch(() => {});
      document.addEventListener('visibilitychange', () => {
        if (!document.hidden) registration.update().catch(() => {});
      });
    }).catch(() => {});
  }
}

boot();
