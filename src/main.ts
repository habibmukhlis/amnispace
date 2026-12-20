import './styles.css';
import './modules/evening-block';
import { Store, type JuzState, type WeakSpotKind } from './store';
import { toISODate } from './plan';
import { QUESTS, questComplete } from './quests';
import { countWords } from './words';
import { renderToday } from './views/today';
import { renderPlan } from './views/plan';
import { renderAjza } from './views/ajza';
import { renderWeakSpots } from './views/weakspots';
import { renderQuests } from './views/quests';
import { renderRoutines } from './views/routines';
import { renderMore } from './views/more';

const store = new Store(window.localStorage);
const app = document.querySelector<HTMLElement>('#app');
if (!app) throw new Error('#app missing');

const ROUTES = [
  { id: 'today', label: 'Today' },
  { id: 'plan', label: 'Plan' },
  { id: 'ajza', label: "Ajza'" },
  { id: 'weak', label: 'Weak spots' },
  { id: 'quests', label: 'Quests' },
  { id: 'routines', label: 'Routines' },
  { id: 'more', label: 'More' },
] as const;
type Route = (typeof ROUTES)[number]['id'];

function route(): Route {
  const h = window.location.hash.replace('#/', '');
  return (ROUTES.some((r) => r.id === h) ? h : 'today') as Route;
}

function render(): void {
  const today = toISODate(new Date());
  const state = store.get();
  const r = route();
  const views: Record<Route, string> = {
    today: renderToday(state, today),
    plan: renderPlan(state, today),
    ajza: renderAjza(state),
    weak: renderWeakSpots(state),
    quests: renderQuests(state, today),
    routines: renderRoutines(state, today),
    more: renderMore(state),
  };
  app!.innerHTML = `
    <header class="top"><div class="brand"><span class="mark" aria-hidden="true">A</span>
      <div><h1>AMMISPACE</h1><p>Qur'an · hifz · quests · routines</p></div></div></header>
    <main>${views[r]}</main>
    <nav class="tabs" aria-label="Main">${ROUTES.map(
      (x) => `<a href="#/${x.id}" class="${x.id === r ? 'active' : ''}">${x.label}</a>`,
    ).join('')}</nav>`;
}

app.addEventListener('click', (ev) => {
  const el = (ev.target as HTMLElement).closest<HTMLElement>('[data-action]');
  if (!el) return;
  const action = el.dataset.action;
  const id = el.dataset.id ?? '';
  const today = toISODate(new Date());
  if (action === 'task') store.update((s) => (s.tasks[id] = !s.tasks[id]));
  else if (action === 'juz')
    store.update((s) => (s.juz[id] = (((s.juz[id] ?? 0) + 1) % 4) as JuzState));
  else if (action === 'missed')
    store.update((s) => {
      const d = Number(id);
      s.missedDays = s.missedDays.includes(d)
        ? s.missedDays.filter((m) => m !== d)
        : [...s.missedDays, d];
    });
  else if (action === 'weak-resolve')
    store.update((s) => {
      const w = s.weakSpots.find((x) => x.id === id);
      if (w) w.resolved = !w.resolved;
    });
  else if (action === 'weak-delete')
    store.update((s) => (s.weakSpots = s.weakSpots.filter((x) => x.id !== id)));
  else if (action === 'routine')
    store.update((s) => {
      s.routines[today] = {
        ...(s.routines[today] ?? {}),
        [id]: !(s.routines[today]?.[id] ?? false),
      };
    });
  else if (action === 'quest-save') {
    const def = QUESTS.find((q) => q.id === id);
    if (!def) return;
    const answers = def.questions.map(
      (_, i) =>
        app.querySelector<HTMLTextAreaElement>(`textarea[data-quest="${id}"][data-index="${i}"]`)
          ?.value ?? '',
    );
    const done = questComplete(def, answers);
    store.update((s) => {
      s.quests[today] = {
        ...(s.quests[today] ?? {}),
        [def.id]: { answers, done, updated: new Date().toISOString() },
      };
    });
    render();
    const status = app.querySelector(`[data-quest-status="${id}"]`);
    if (status)
      status.textContent = done
        ? 'Completed today ✓'
        : `Saved as draft — ${countWords(answers.join(' '))} words; answer every question and reach ${def.minWords} words to complete.`;
    return;
  } else if (action === 'export') {
    const blob = new Blob([store.exportJSON()], { type: 'application/json' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = `ammispace-backup-${today}.json`;
    a.click();
    URL.revokeObjectURL(a.href);
    return;
  } else if (action === 'reset') {
    if (window.confirm('Reset all AMMISPACE data on this device?')) store.reset();
  } else if (action === 'notify') {
    const statusEl = app.querySelector('#notify-status');
    if (typeof Notification === 'undefined') {
      if (statusEl) statusEl.textContent = 'Notifications are not supported in this browser.';
      return;
    }
    void Notification.requestPermission().then((p) => {
      if (statusEl)
        statusEl.textContent =
          p === 'granted'
            ? 'Notifications enabled on this device.'
            : `Notification permission: ${p}.`;
    });
    return;
  }
  render();
});

app.addEventListener('submit', (ev) => {
  const form = ev.target as HTMLFormElement;
  if (form.id !== 'weak-form') return;
  ev.preventDefault();
  const data = new FormData(form);
  store.update((s) =>
    s.weakSpots.push({
      id: crypto.randomUUID(),
      ref: String(data.get('ref') ?? '').trim(),
      kind: String(data.get('kind') ?? 'other') as WeakSpotKind,
      note: String(data.get('note') ?? '').trim(),
      resolved: false,
      created: toISODate(new Date()),
    }),
  );
  render();
});

app.addEventListener('change', (ev) => {
  const input = ev.target as HTMLInputElement;
  if (input.id !== 'import-file' || !input.files?.[0]) return;
  void input.files[0].text().then((text) => {
    const ok = store.importJSON(text);
    render();
    const el = app.querySelector('#data-status');
    if (el)
      el.textContent = ok ? 'Backup imported.' : 'Import failed — not a valid AMMISPACE backup.';
  });
});

app.addEventListener('input', (ev) => {
  const ta = ev.target as HTMLTextAreaElement;
  const qid = ta.dataset?.quest;
  if (!qid) return;
  const def = QUESTS.find((q) => q.id === qid);
  if (!def) return;
  const answers = def.questions.map(
    (_, i) =>
      app.querySelector<HTMLTextAreaElement>(`textarea[data-quest="${qid}"][data-index="${i}"]`)
        ?.value ?? '',
  );
  const counter = app.querySelector(`[data-words="${qid}"]`);
  if (counter) counter.textContent = `${countWords(answers.join(' '))} words`;
});

window.addEventListener('hashchange', render);
render();

if ('serviceWorker' in navigator) {
  window.addEventListener('load', () => {
    void navigator.serviceWorker
      .register(`${import.meta.env.BASE_URL}sw.js`)
      .catch(() => undefined);
  });
}
