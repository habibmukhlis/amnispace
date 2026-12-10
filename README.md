# AMMISPACE

Habib's personal tracker app — Qur'an plan, hifz review, daily quests and
routines in one calm, fast, installable web app. Built to grow: new routine
trackers plug in as small modules as life adds them.

**Live (once deployed):** https://habibmukhlis.github.io/amnispace/
**Repository:** https://github.com/habibmukhlis/amnispace (personal profile)

## What it tracks

- **Today** — the 10-day Qur'an plan (9–18 Dec 2026) merged with two hifz
  review tracks: Surah Qaf, Yusuf and Al-Furqan days, then a khatmah recited
  from memory with mushaf checks. After the plan, a daily **manzil** (one
  juz' a day, Surah Qaf on Fridays).
- **Plan** — all 10 days; marking a day missed shifts the rest (never doubles up).
- **Ajza' map** — all 30 ajza': not started → recited → checked → weak spots logged.
- **Weak spots** — hesitations, mutashabihat and mistakes, with resolve/delete.
- **Quests** — the AmniQuest _Qur'an Daily Anchor_ (40 words) and _Qur'an
  Journal_ (30 words) with their exact questions; typed answers, word-count gated.
- **Routines** — modular daily trackers (first module: the 20:15–20:40
  evening study/coding block).

## Install it (phone, desktop, web)

AMMISPACE is a PWA — one app everywhere, works offline after first load.

- **Android (Chrome):** open the site → menu → _Install app_.
- **Desktop (Chrome/Edge):** open the site → install icon in the address bar.
- **iPhone (Safari):** open the site → Share → _Add to Home Screen_.
- **Web:** just open the link; nothing to install.

## Privacy

Local-first by design: every tick, journal answer and weak spot is stored
only in your browser on your device (localStorage). No accounts, no
analytics, no servers. Use **More → Export JSON** for backups and
**Import JSON** to move between devices.

## Develop

```bash
npm install
npm run dev          # local dev server
npm run lint         # ESLint + Prettier
npm run typecheck    # TypeScript strict
npm test             # Vitest unit tests
npm run build        # production build
npm run budget       # bundle-size budget check (optimization)
npm run test:e2e     # Playwright smoke tests (builds + previews)
npm run lhci         # Lighthouse CI budgets
```

Stack: Vite + TypeScript (no UI framework), hand-written service worker,
Vitest, Playwright, ESLint/Prettier.

## Add a new routine module

1. Create `src/modules/<name>.ts` and call `registerModule({ id, title, description, renderCard })`.
2. Import it once in `src/main.ts`.
3. Done — it appears in the Routines tab with per-date tick storage.

See `src/modules/evening-block.ts` for a complete example.

## CI/CD

- **CI** (`.github/workflows/ci.yml`): lint, typecheck, unit tests with
  coverage, build, bundle budget, Playwright e2e, Lighthouse CI.
- **CD** (`.github/workflows/cd.yml`): on push to `main`, builds with the
  `/amnispace/` base path and deploys to GitHub Pages.
- **CodeQL** (`.github/workflows/codeql.yml`): weekly + per-PR analysis.

## License

MIT — see [LICENSE](LICENSE).
