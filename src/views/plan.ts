import { PLAN, effectiveDate } from '../plan';
import type { AppState } from '../store';
import { esc } from './today';

export function renderPlan(state: AppState, today: string): string {
  const cards = PLAN.map((d) => {
    const date = effectiveDate(d.day, state.missedDays);
    const missed = state.missedDays.includes(d.day);
    const done = d.tasks.filter((t) => state.tasks[t.key]).length;
    return `<section class="card ${date === today ? 'is-today' : ''}">
      <p class="eyebrow">Day ${d.day} · ${date}${missed ? ' · marked missed (later days shifted)' : ''}</p>
      <h3>${esc(d.title)} <span class="arabic" lang="ar">${esc(d.arabic)}</span></h3>
      <p>${esc(d.summary)}</p>
      <p class="muted">${done} of ${d.tasks.length} tasks done</p>
      <button class="btn" data-action="missed" data-id="${d.day}">${missed ? 'Unmark missed' : 'Mark day missed (shifts plan)'}</button>
    </section>`;
  }).join('');
  return `<h2 class="view-title">10-day plan</h2><p class="muted">A missed day shifts everything after it by one — never doubles up.</p>${cards}`;
}
