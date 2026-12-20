/// 10-day Qur'an plan (9–18 Dec 2026) merged with hifz review tracks.
/// Pure calendar-safe date and task logic.
class PlanTask {
  const PlanTask({
    required this.key,
    required this.label,
    required this.detail,
  });

  final String key;
  final String label;
  final String detail;
}

class PlanDay {
  const PlanDay({
    required this.day,
    required this.title,
    required this.arabic,
    required this.summary,
    required this.tasks,
  });

  final int day;
  final String title;
  final String arabic;
  final String summary;
  final List<PlanTask> tasks;
}

const String planStart = '2026-12-09';
const int planDaysCount = 10;

PlanDay _khatmah(
  int day,
  String range,
  String span, [
  List<PlanTask> extra = const [],
]) {
  return PlanDay(
    day: day,
    title: "Khatmah — Ajza' $range",
    arabic: 'ختمة',
    summary:
        "Recite ajza' $range ($span) from memory first, then check against the mushaf and log weak spots. Review tracks pause.",
    tasks: [
      PlanTask(
        key: 'd$day-recite',
        label: "Recite ajza' $range from memory",
        detail: span,
      ),
      PlanTask(
        key: 'd$day-check',
        label: 'Mushaf check',
        detail: 'Compare against the mushaf; mark every hesitation',
      ),
      PlanTask(
        key: 'd$day-weak',
        label: 'Log weak spots',
        detail: 'Add hesitations and mutashabihat to the weak-spot log',
      ),
      ...extra,
    ],
  );
}

final List<PlanDay> planDays = [
  const PlanDay(
    day: 1,
    title: 'Surah Qaf',
    arabic: 'ق',
    summary:
        'Read Surah Qaf three times: recitation, then with tafsir, then slowly — pausing on the verses of death and resurrection (50:16–19, 50:31).',
    tasks: [
      PlanTask(
        key: 'd1-qaf-recite',
        label: 'Surah Qaf — recitation',
        detail: 'First pass, following the Arabic',
      ),
      PlanTask(
        key: 'd1-qaf-tafsir',
        label: 'Surah Qaf — with tafsir',
        detail: 'Translation and a short tafsir (As-Sa‘di or Ibn Kathir abridged)',
      ),
      PlanTask(
        key: 'd1-qaf-reflect',
        label: 'Surah Qaf — slow reflection',
        detail: '50:16–19 and 50:31 — death, the recorders, Paradise brought near',
      ),
      PlanTask(
        key: 'd1-t1-hizb19',
        label: 'Track 1 review — Hizb 19',
        detail: 'At-Tawbah 1–93 — التوبة',
      ),
      PlanTask(
        key: 'd1-t2-juz3',
        label: 'Track 2 review — Juz 3',
        detail: 'From the start of Aal-e-Imran — آل عمران',
      ),
    ],
  ),
  const PlanDay(
    day: 2,
    title: 'Surah Yusuf',
    arabic: 'يوسف',
    summary: 'Read Surah Yusuf in full; write five lessons and do one forgiveness action.',
    tasks: [
      PlanTask(
        key: 'd2-yusuf-read',
        label: 'Surah Yusuf — full reading',
        detail: 'The best of stories, start to finish',
      ),
      PlanTask(
        key: 'd2-yusuf-lessons',
        label: 'Five lessons',
        detail: 'Patience, dreams, forgiveness, trust in Allah',
      ),
      PlanTask(
        key: 'd2-yusuf-forgive',
        label: 'One forgiveness action',
        detail: 'Forgive someone, or ask forgiveness, today',
      ),
      PlanTask(
        key: 'd2-t1-hizb20',
        label: 'Track 1 review — Hizb 20',
        detail: 'At-Tawbah 94 – Hud 5',
      ),
      PlanTask(
        key: 'd2-t2-juz4',
        label: 'Track 2 review — Juz 4',
        detail: 'Aal-e-Imran 93 – An-Nisa 23',
      ),
    ],
  ),
  const PlanDay(
    day: 3,
    title: 'Surah Al-Furqan',
    arabic: 'الفرقان',
    summary:
        'Read Al-Furqan, slowing on the servants of the Most Merciful (25:63–76). Honest self-audit; choose two qualities to practise.',
    tasks: [
      PlanTask(
        key: 'd3-furqan-read',
        label: 'Surah Al-Furqan — reading',
        detail: 'Slow down on 25:63–76',
      ),
      PlanTask(
        key: 'd3-furqan-audit',
        label: 'Self-audit against 25:63–76',
        detail: 'Where do I stand on each quality?',
      ),
      PlanTask(
        key: 'd3-furqan-two',
        label: 'Choose two qualities to practise',
        detail: 'Carry them into the khatmah week',
      ),
      PlanTask(
        key: 'd3-t1-hizb21',
        label: 'Track 1 review — Hizb 21',
        detail: 'Hud 6 – Yusuf 52',
      ),
      PlanTask(
        key: 'd3-t2-juz5',
        label: 'Track 2 review — Juz 5',
        detail: 'An-Nisa 24–147',
      ),
    ],
  ),
  _khatmah(4, '1–4', 'Al-Fatihah → An-Nisa 23'),
  _khatmah(5, '5–9', 'An-Nisa 24 → Al-Anfal 40'),
  _khatmah(6, '10–14', 'Al-Anfal 41 → An-Nahl 128'),
  _khatmah(7, '15–18', 'Al-Isra → Al-Furqan 20'),
  _khatmah(8, '19–23', 'Al-Furqan 21 → Az-Zumar 31'),
  _khatmah(9, '24–27', 'Az-Zumar 32 → Al-Hadid 29'),
  _khatmah(10, '28–30', 'Al-Mujadila → An-Nas', const [
    PlanTask(
      key: 'd10-khatm-dua',
      label: "Khatm du'a",
      detail: 'Complete the khatmah with du‘a',
    ),
    PlanTask(
      key: 'd10-review',
      label: 'Review journal vs Day 3 audit',
      detail: 'Compare the 10 days against the Al-Furqan self-audit',
    ),
  ]),
];

String toIsoDate(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime parseIsoDate(String iso) {
  final parts = iso.split('-');
  final y = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 1970 : 1970;
  final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
  final d = parts.length > 2 ? int.tryParse(parts[2]) ?? 1 : 1;
  return DateTime(y, m, d);
}

/// Calendar-safe date addition (immune to DST fall-back/spring-forward drift).
String addDays(String iso, int n) {
  final d = parseIsoDate(iso);
  return toIsoDate(DateTime(d.year, d.month, d.day + n));
}

/// Effective calendar date of a plan day after missed-day shifts.
String effectiveDate(int day, List<int> missedDays) {
  final shift = missedDays.where((m) => m < day).length;
  return addDays(planStart, day - 1 + shift);
}

enum PlanPhase { before, plan, manzil }

class PlanDayMatch {
  const PlanDayMatch({required this.phase, required this.day});

  final PlanPhase phase;
  final int day;
}

/// Which plan day (1–10) a date falls on, or its phase if outside the plan.
PlanDayMatch planDayFor(String iso, List<int> missedDays) {
  if (iso.compareTo(planStart) < 0) {
    return const PlanDayMatch(phase: PlanPhase.before, day: 0);
  }
  for (var d = 1; d <= planDaysCount; d++) {
    if (effectiveDate(d, missedDays) == iso) {
      return PlanDayMatch(phase: PlanPhase.plan, day: d);
    }
  }
  return const PlanDayMatch(phase: PlanPhase.manzil, day: 0);
}

/// Manzil: one juz' per day cycling 1–30, starting the day after (shifted) Day 10.
int? manzilJuzFor(String iso, List<int> missedDays) {
  final start = addDays(effectiveDate(planDaysCount, missedDays), 1);
  if (iso.compareTo(start) < 0) return null;
  final a = parseIsoDate(iso);
  final b = parseIsoDate(start);
  final diff = DateTime.utc(a.year, a.month, a.day)
      .difference(DateTime.utc(b.year, b.month, b.day))
      .inDays;
  return (diff % 30) + 1;
}

bool isFriday(String iso) => parseIsoDate(iso).weekday == DateTime.friday;

/// Morning window label for a weekday, shaped by Habib's college timetable.
String morningWindow(String iso) {
  final dow = parseIsoDate(iso).weekday;
  if (dow == DateTime.thursday) {
    return 'Review first, finish before leaving for college (09:00 lesson); longer reading 10:00–11:30 and after 13:30';
  }
  if (dow == DateTime.wednesday || dow == DateTime.friday) {
    return 'Morning window to 7:30am';
  }
  return 'Morning window to 10:00am';
}

const List<String> reminderRhythm = [
  'Morning reminder about 5:15am, carrying the day’s reading, review portion and anchor quest',
  'Wed & Fri: morning window to 7:30am · Tue, Mon & weekends: to 10:00am · Thu: review-first before the 09:00 lesson',
  'Gentle checks after Asr at about 3:30pm, 6pm and 9pm while tasks remain',
  'Everything stops at sleep time, 9:30–10:00pm',
];
