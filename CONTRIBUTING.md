# Contributing to AMMISPACE

AMMISPACE is Habib's personal app. Changes land through small, tested commits.

## Workflow

1. Branch from `main`.
2. Make the change; keep modules small and typed (`npm run typecheck`).
3. Run the full gate locally: `npm run lint && npm run test && npm run build && npm run budget && npm run test:e2e`.
4. Open a pull request — CI runs the same gate plus Lighthouse budgets.

## Adding a routine module

Create `src/modules/<name>.ts`, call `registerModule({...})`, and import it in
`src/main.ts`. See `src/modules/evening-block.ts` for the pattern. Module tick
state is stored per-date under `state.routines` — no core changes needed.

## Data rule

All user data stays on-device (localStorage). Never add analytics, trackers,
or network calls that carry user data.
