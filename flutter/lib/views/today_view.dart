import 'package:flutter/material.dart';

import '../data/store.dart';
import '../domain/plan.dart';

class TodayView extends StatelessWidget {
  const TodayView({super.key, required this.store, required this.today});

  final AppStore store;
  final String today;

  @override
  Widget build(BuildContext context) {
    final state = store.state;
    final match = planDayFor(today, state.missedDays);
    final theme = Theme.of(context);
    final questToday = state.quests[today] ?? const {};

    Widget mainCard;
    if (match.phase == PlanPhase.before) {
      mainCard = const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'The plan begins Wed 9 Dec 2026',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8),
              Text(
                'Day 1: Surah Qaf with Track 1 Hizb 19 and Track 2 Juz 3. Morning reminder about 5:15am.',
              ),
            ],
          ),
        ),
      );
    } else if (match.phase == PlanPhase.plan) {
      final d = planDays[match.day - 1];
      final doneCount = d.tasks.where((t) => state.tasks[t.key] ?? false).length;
      mainCard = Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DAY ${match.day} OF 10 · ${effectiveDate(match.day, state.missedDays)}',
                style: const TextStyle(
                  color: Color(0xFFC9A227),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    d.title,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    d.arabic,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(d.summary),
              const SizedBox(height: 6),
              Text(morningWindow(today), style: theme.textTheme.bodySmall),
              const SizedBox(height: 10),
              Text(
                '$doneCount of ${d.tasks.length} done today',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              for (final task in d.tasks)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: state.tasks[task.key] ?? false,
                  title: Text(
                    task.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(task.detail),
                  onChanged: (_) => store.update(
                    (s) => s.tasks[task.key] = !(s.tasks[task.key] ?? false),
                  ),
                ),
            ],
          ),
        ),
      );
    } else {
      final juz = manzilJuzFor(today, state.missedDays) ?? 1;
      final key = 'manzil-$today';
      final qafKey = 'manzil-qaf-$today';
      mainCard = Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MANZIL · $today',
                style: const TextStyle(
                  color: Color(0xFFC9A227),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Juz' $juz from memory",
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                "Recite today's juz' from memory, check against the mushaf, and drill open weak spots.",
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: state.tasks[key] ?? false,
                title: Text(
                  "Recite Juz' $juz + mushaf check",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Log weak spots as you go'),
                onChanged: (_) =>
                    store.update((s) => s.tasks[key] = !(s.tasks[key] ?? false)),
              ),
              if (isFriday(today))
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: state.tasks[qafKey] ?? false,
                  title: const Text(
                    'Surah Qaf (Friday)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('ق — the Friday surah'),
                  onChanged: (_) => store
                      .update((s) => s.tasks[qafKey] = !(s.tasks[qafKey] ?? false)),
                ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        mainCard,
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's quests (AmniQuest mirror)",
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  "${(questToday['anchor']?.done ?? false) ? '✓' : '○'} Qur'an Daily Anchor · "
                  "${(questToday['journal']?.done ?? false) ? '✓' : '○'} Qur'an Journal",
                ),
                const SizedBox(height: 4),
                Text(
                  'Typed answers, stored only on this device. Open the Quests tab to write.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reminder rhythm',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                for (final item in reminderRhythm)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $item'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
