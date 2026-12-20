/** 10-day Qur'an plan (9–18 Dec 2026) merged with hifz review tracks. Pure date/task logic. */

export interface PlanTask {
  key: string;
  label: string;
  detail: string;
}

export interface PlanDay {
  day: number;
  title: string;
  arabic: string;
  summary: string;
  tasks: PlanTask[];
}

export const PLAN_START = '2026-12-09';
export const PLAN_DAYS = 10;

const khatmah = (day: number, range: string, span: string, extra: PlanTask[] = []): PlanDay => ({
  day,
  title: `Khatmah — Ajza' ${range}`,
  arabic: 'ختمة',
  summary: `Recite ajza' ${range} (${span}) from memory first, then check against the mushaf and log weak spots. Review tracks pause.`,
  tasks: [
    { key: `d${day}-recite`, label: `Recite ajza' ${range} from memory`, detail: span },
    {
      key: `d${day}-check`,
      label: 'Mushaf check',
      detail: 'Compare against the mushaf; mark every hesitation',
    },
    {
      key: `d${day}-weak`,
      label: 'Log weak spots',
      detail: 'Add hesitations and mutashabihat to the weak-spot log',
    },
    ...extra,
  ],
});

export const PLAN: PlanDay[] = [
  {
    day: 1,
    title: 'Surah Qaf',
    arabic: 'ق',
    summary:
      'Read Surah Qaf three times: recitation, then with tafsir, then slowly — pausing on the verses of death and resurrection (50:16–19, 50:31).',
    tasks: [
      {
        key: 'd1-qaf-recite',
        label: 'Surah Qaf — recitation',
        detail: 'First pass, following the Arabic',
      },
      {
        key: 'd1-qaf-tafsir',
        label: 'Surah Qaf — with tafsir',
        detail: 'Translation and a short tafsir (As-Sa‘di or Ibn Kathir abridged)',
      },
      {
        key: 'd1-qaf-reflect',
        label: 'Surah Qaf — slow reflection',
        detail: '50:16–19 and 50:31 — death, the recorders, Paradise brought near',
      },
      { key: 'd1-t1-hizb19', label: 'Track 1 review — Hizb 19', detail: 'At-Tawbah 1–93 — التوبة' },
      {
        key: 'd1-t2-juz3',
        label: 'Track 2 review — Juz 3',
        detail: 'From the start of Aal-e-Imran — آل عمران',
      },
    ],
  },
  {
    day: 2,
    title: 'Surah Yusuf',
    arabic: 'يوسف',
    summary: 'Read Surah Yusuf in full; write five lessons and do one forgiveness action.',
    tasks: [
      {
        key: 'd2-yusuf-read',
        label: 'Surah Yusuf — full reading',
        detail: 'The best of stories, start to finish',
      },
      {
        key: 'd2-yusuf-lessons',
        label: 'Five lessons',
        detail: 'Patience, dreams, forgiveness, trust in Allah',
      },
      {
        key: 'd2-yusuf-forgive',
        label: 'One forgiveness action',
        detail: 'Forgive someone, or ask forgiveness, today',
      },
      { key: 'd2-t1-hizb20', label: 'Track 1 review — Hizb 20', detail: 'At-Tawbah 94 – Hud 5' },
      { key: 'd2-t2-juz4', label: 'Track 2 review — Juz 4', detail: 'Aal-e-Imran 93 – An-Nisa 23' },
    ],
  },
  {
    day: 3,
    title: 'Surah Al-Furqan',
    arabic: 'الفرقان',
    summary:
      'Read Al-Furqan, slowing on the servants of the Most Merciful (25:63–76). Honest self-audit; choose two qualities to practise.',
    tasks: [
      {
        key: 'd3-furqan-read',
        label: 'Surah Al-Furqan — reading',
        detail: 'Slow down on 25:63–76',
      },
      {
        key: 'd3-furqan-audit',
        label: 'Self-audit against 25:63–76',
        detail: 'Where do I stand on each quality?',
      },
      {
        key: 'd3-furqan-two',
        label: 'Choose two qualities to practise',
        detail: 'Carry them into the khatmah week',
      },
      { key: 'd3-t1-hizb21', label: 'Track 1 review — Hizb 21', detail: 'Hud 6 – Yusuf 52' },
      { key: 'd3-t2-juz5', label: 'Track 2 review — Juz 5', detail: 'An-Nisa 24–147' },
    ],
  },
  khatmah(4, '1–4', 'Al-Fatihah → An-Nisa 23'),
  khatmah(5, '5–9', 'An-Nisa 24 → Al-Anfal 40'),
  khatmah(6, '10–14', 'Al-Anfal 41 → An-Nahl 128'),
  khatmah(7, '15–18', 'Al-Isra → Al-Furqan 20'),
  khatmah(8, '19–23', 'Al-Furqan 21 → Az-Zumar 31'),
  khatmah(9, '24–27', 'Az-Zumar 32 → Al-Hadid 29'),
  khatmah(10, '28–30', 'Al-Mujadila → An-Nas', [
    { key: 'd10-khatm-dua', label: "Khatm du'a", detail: 'Complete the khatmah with du‘a' },
    {
      key: 'd10-review',
      label: 'Review journal vs Day 3 audit',
      detail: 'Compare the 10 days against the Al-Furqan self-audit',
    },
  ]),
];

const DAY_MS = 86_400_000;

export function toISODate(d: Date): string {
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

export function parseISODate(iso: string): Date {
  const [y = 1970, m = 1, d = 1] = iso.split('-').map(Number);
  return new Date(y, m - 1, d);
}

export function addDays(iso: string, n: number): string {
  const d = parseISODate(iso);
  d.setDate(d.getDate() + n);
  return toISODate(d);
}

/** Effective calendar date of a plan day, after missed-day shifts (a missed day shifts, never doubles). */
export function effectiveDate(day: number, missedDays: readonly number[]): string {
  const shift = missedDays.filter((m) => m < day).length;
  return addDays(PLAN_START, day - 1 + shift);
}

export type PlanPhase = 'before' | 'plan' | 'manzil';

/** Which plan day (1–10) a date falls on, or its phase if outside the plan. */
export function planDayFor(
  iso: string,
  missedDays: readonly number[],
): { phase: PlanPhase; day: number } {
  if (iso < PLAN_START) return { phase: 'before', day: 0 };
  for (let d = 1; d <= PLAN_DAYS; d++) {
    if (effectiveDate(d, missedDays) === iso) return { phase: 'plan', day: d };
  }
  return { phase: 'manzil', day: 0 };
}

/** Manzil: one juz' per day cycling 1–30, starting the day after the (shifted) Day 10. */
export function manzilJuzFor(iso: string, missedDays: readonly number[]): number | null {
  const start = addDays(effectiveDate(PLAN_DAYS, missedDays), 1);
  if (iso < start) return null;
  const diff = Math.round((parseISODate(iso).getTime() - parseISODate(start).getTime()) / DAY_MS);
  return (diff % 30) + 1;
}

export function isFriday(iso: string): boolean {
  return parseISODate(iso).getDay() === 5;
}

/** Morning window label for a weekday, shaped by Habib's repeating college timetable. */
export function morningWindow(iso: string): string {
  const dow = parseISODate(iso).getDay();
  if (dow === 4)
    return 'Review first, finish before leaving for college (09:00 lesson); longer reading 10:00–11:30 and after 13:30';
  if (dow === 3 || dow === 5) return 'Morning window to 7:30am';
  return 'Morning window to 10:00am';
}

export const REMINDER_RHYTHM = [
  'Morning reminder about 5:15am, carrying the day’s reading, review portion and anchor quest',
  'Wed & Fri: morning window to 7:30am · Tue, Mon & weekends: to 10:00am · Thu: review-first before the 09:00 lesson',
  'Gentle checks after Asr at about 3:30pm, 6pm and 9pm while tasks remain',
  'Everything stops at sleep time, 9:30–10:00pm',
] as const;
