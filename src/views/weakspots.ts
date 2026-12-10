import type { AppState } from '../store';
import { esc } from './today';

const KINDS = ['hesitation', 'mutashabihat', 'mistake', 'other'] as const;

export function renderWeakSpots(state: AppState): string {
  const sorted = [...state.weakSpots].sort((a, b) => Number(a.resolved) - Number(b.resolved));
  const items = sorted
    .map(
      (w) => `<li class="weak ${w.resolved ? 'is-resolved' : ''}">
        <div><strong>${esc(w.ref)}</strong> <span class="tag">${esc(w.kind)}</span>
        ${w.note ? `<p>${esc(w.note)}</p>` : ''}<small>${esc(w.created)}</small></div>
        <div class="row">
          <button class="btn" data-action="weak-resolve" data-id="${w.id}">${w.resolved ? 'Reopen' : 'Resolve'}</button>
          <button class="btn danger" data-action="weak-delete" data-id="${w.id}">Delete</button>
        </div></li>`,
    )
    .join('');
  return `<h2 class="view-title">Weak-spot log</h2>
    <form id="weak-form" class="card">
      <label>Reference <input name="ref" required placeholder="e.g. Aal-e-Imran 3:142 or page 58" /></label>
      <label>Kind <select name="kind">${KINDS.map((k) => `<option value="${k}">${k}</option>`).join('')}</select></label>
      <label>Note <input name="note" placeholder="What happens here?" /></label>
      <button class="btn primary" type="submit">Add weak spot</button>
    </form>
    <p class="muted">${state.weakSpots.filter((w) => !w.resolved).length} open</p>
    <ul class="weak-list">${items || '<li class="muted">No weak spots logged yet.</li>'}</ul>`;
}
