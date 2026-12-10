import { REMINDER_RHYTHM } from '../plan';
import type { AppState } from '../store';
import { esc } from './today';

export function renderMore(state: AppState): string {
  const totalTasks = Object.keys(state.tasks).length;
  const doneTasks = Object.values(state.tasks).filter(Boolean).length;
  return `<h2 class="view-title">More</h2>
  <section class="card"><h3>Progress</h3>
    <p>${doneTasks} of ${totalTasks} recorded tasks done · ${state.weakSpots.filter((w) => !w.resolved).length} open weak spots · ${Object.values(state.juz).filter((v) => v >= 1).length} ajza' recited</p></section>
  <section class="card"><h3>Reminders</h3><ul>${REMINDER_RHYTHM.map((r) => `<li>${esc(r)}</li>`).join('')}</ul>
    <button class="btn" data-action="notify">Enable browser notifications</button>
    <p class="muted" id="notify-status">Notifications are local-only (no push server); Bot's chat reminders remain the main channel.</p></section>
  <section class="card"><h3>Your data</h3>
    <p class="muted">Everything is stored only in this browser on this device. Export a backup before switching devices.</p>
    <div class="row">
      <button class="btn" data-action="export">Export JSON</button>
      <label class="btn file-btn">Import JSON<input type="file" id="import-file" accept="application/json" hidden /></label>
      <button class="btn danger" data-action="reset">Reset all data</button>
    </div><p class="muted" id="data-status"></p></section>
  <section class="card"><h3>Install AMMISPACE</h3>
    <p>Android/desktop Chrome or Edge: use “Install app” in the browser menu. iPhone Safari: Share → Add to Home Screen. Once installed it works offline.</p></section>`;
}
