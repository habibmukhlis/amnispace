import {
  PLAN,
  effectiveDate,
  isFriday,
  manzilJuzFor,
  morningWindow,
  planDayFor,
  REMINDER_RHYTHM,
} from '../plan';
import type { AppState } from '../store';

export function esc(s: string): string {
  return s.replace(
    /[&<>"']/g,
    (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c] ?? c,
  );
}

export function renderToday(state: AppState, today: string): string {
  const { phase, day } = planDayFor(today, state.missedDays);
  let body = '';
  if (phase === 'before') {
    body = `<section class="card"><h2>The plan begins Wed 9 Dec 2026</h2>
      <p>Day 1: Surah Qaf with Track 1 Hizb 19 and Track 2 Juz 3. Morning reminder about 5:15am.</p></section>`;
  } else if (phase === 'plan') {
    const d = PLAN[day - 1];
    if (!d) return '';
    const doneCount = d.tasks.filter((t) => state.tasks[t.key]).length;
    body = `<section class="card">
      <p class="eyebrow">Day ${day} of 10 · ${effectiveDate(day, state.missedDays)}</p>
      <h2>${esc(d.title)} <span class="arabic" lang="ar">${esc(d.arabic)}</span></h2>
      <p>${esc(d.summary)}</p>
      <p class="muted">${esc(morningWindow(today))}</p>
      <p class="progress" data-testid="today-progress">${doneCount} of ${d.tasks.length} done today</p>
      <ul class="tasks">${d.tasks
        .map(
          (
            t,
          ) => `<li><button class="task ${state.tasks[t.key] ? 'is-done' : ''}" data-action="task" data-id="${t.key}" aria-pressed="${!!state.tasks[t.key]}">
            <span class="box">${state.tasks[t.key] ? '✓' : ''}</span>
            <span><strong>${esc(t.label)}</strong><small>${esc(t.detail)}</small></span></button></li>`,
        )
        .join('')}</ul></section>`;
  } else {
    const juz = manzilJuzFor(today, state.missedDays) ?? 1;
    const key = `manzil-${today}`;
    const qafKey = `manzil-qaf-${today}`;
    body = `<section class="card"><p class="eyebrow">Manzil · ${today}</p>
      <h2>Juz' ${juz} from memory</h2>
      <p>Recite today's juz' from memory, check against the mushaf, and drill open weak spots.</p>
      <ul class="tasks">
        <li><button class="task ${state.tasks[key] ? 'is-done' : ''}" data-action="task" data-id="${key}" aria-pressed="${!!state.tasks[key]}"><span class="box">${state.tasks[key] ? '✓' : ''}</span><span><strong>Recite Juz' ${juz} + mushaf check</strong><small>Log weak spots as you go</small></span></button></li>
        ${isFriday(today) ? `<li><button class="task ${state.tasks[qafKey] ? 'is-done' : ''}" data-action="task" data-id="${qafKey}" aria-pressed="${!!state.tasks[qafKey]}"><span class="box">${state.tasks[qafKey] ? '✓' : ''}</span><span><strong>Surah Qaf (Friday)</strong><small>ق — the Friday surah</small></span></button></li>` : ''}
      </ul></section>`;
  }
  const questToday = state.quests[today] ?? {};
  body += `<section class="card"><h3>Today's quests (AmniQuest mirror)</h3>
    <p>${questToday.anchor?.done ? '✓' : '○'} Qur'an Daily Anchor · ${questToday.journal?.done ? '✓' : '○'} Qur'an Journal</p>
    <p class="muted">Typed answers, stored only on this device. Open the Quests tab to write.</p></section>
    <section class="card"><h3>Reminder rhythm</h3><ul>${REMINDER_RHYTHM.map((r) => `<li>${esc(r)}</li>`).join('')}</ul></section>`;
  return body;
}
