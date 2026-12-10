import type { AppState, JuzState } from '../store';

export const JUZ_LABELS: Record<JuzState, string> = {
  0: 'Not started',
  1: 'Recited',
  2: 'Checked',
  3: 'Weak spots',
};

export function renderAjza(state: AppState): string {
  const cells = Array.from({ length: 30 }, (_, i) => i + 1)
    .map((n) => {
      const s = (state.juz[String(n)] ?? 0) as JuzState;
      return `<button class="juz juz-${s}" data-action="juz" data-id="${n}" aria-label="Juz ${n}: ${JUZ_LABELS[s]}">
        <strong>${n}</strong><small>${JUZ_LABELS[s]}</small></button>`;
    })
    .join('');
  const recited = Object.values(state.juz).filter((v) => v >= 1).length;
  const checked = Object.values(state.juz).filter((v) => v >= 2).length;
  return `<h2 class="view-title">30 ajza' map</h2>
    <p class="muted" data-testid="ajza-summary">${recited} recited · ${checked} checked · tap a juz' to cycle: not started → recited → checked → weak spots logged</p>
    <div class="juz-grid">${cells}</div>`;
}
