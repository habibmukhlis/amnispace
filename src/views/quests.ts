import { QUESTS } from '../quests';
import { countWords } from '../words';
import type { AppState } from '../store';
import { esc } from './today';

export function renderQuests(state: AppState, today: string): string {
  const todayQ = state.quests[today] ?? {};
  const forms = QUESTS.map((q) => {
    const entry = todayQ[q.id];
    const answers = entry?.answers ?? q.questions.map(() => '');
    const words = countWords(answers.join(' '));
    return `<section class="card"><h3>${esc(q.title)} ${entry?.done ? '✓' : ''}</h3>
      <p class="muted">Window ${q.window} · minimum ${q.minWords} words · <span data-words="${q.id}">${words} words</span></p>
      ${q.questions
        .map(
          (question, i) => `<label class="q">${i + 1}. ${esc(question)}
            <textarea data-quest="${q.id}" data-index="${i}" rows="2" placeholder="Write here…">${esc(answers[i] ?? '')}</textarea></label>`,
        )
        .join('')}
      <button class="btn primary" data-action="quest-save" data-id="${q.id}">Save ${entry?.done ? '(completed ✓)' : ''}</button>
      <p class="muted" data-quest-status="${q.id}">${entry?.done ? 'Completed today.' : `Answer every question; ${q.minWords} words minimum to complete.`}</p>
    </section>`;
  }).join('');
  const history = Object.entries(state.quests)
    .sort(([a], [b]) => b.localeCompare(a))
    .slice(0, 14)
    .map(
      ([date, e]) =>
        `<li>${date} — anchor ${e.anchor?.done ? '✓' : '○'} · journal ${e.journal?.done ? '✓' : '○'}</li>`,
    )
    .join('');
  return `<h2 class="view-title">Quests</h2><p class="muted">Mirrors your AmniQuest quests. Typed answers stay on this device.</p>${forms}
    <section class="card"><h3>Recent days</h3><ul>${history || '<li class="muted">No entries yet.</li>'}</ul></section>`;
}
