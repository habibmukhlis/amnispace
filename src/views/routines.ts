import { listModules, routineDone } from '../modules/registry';
import type { AppState } from '../store';
import { esc } from './today';

export function renderRoutines(state: AppState, today: string): string {
  const cards = listModules()
    .map(
      (m) =>
        `<section class="card"><h3>${esc(m.title)}</h3><p>${esc(m.description)}</p>${m.renderCard(routineDone(state, today, m.id))}</section>`,
    )
    .join('');
  return `<h2 class="view-title">Routines</h2><p class="muted">AMMISPACE grows here — each routine is a small module. New trackers plug in without touching the core.</p>${cards}`;
}
