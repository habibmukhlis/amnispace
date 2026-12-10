import { registerModule } from './registry';

/** Example module proving the pattern: Habib's 20:15–20:40 evening study/coding block. */
registerModule({
  id: 'evening-block',
  title: 'Evening study / coding block',
  description:
    'One focused 25-minute block, 20:15–20:40. Small and repeatable; a miss just moves on.',
  renderCard: (done) => `
    <p class="muted">20:15–20:40 · study or coding, one small block.</p>
    <button class="tick ${done ? 'is-done' : ''}" data-action="routine" data-id="evening-block" aria-pressed="${done}">
      ${done ? '✓ Done tonight' : 'Mark tonight done'}
    </button>`,
});
