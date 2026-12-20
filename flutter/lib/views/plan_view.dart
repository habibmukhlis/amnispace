import 'package:flutter/material.dart';

import '../data/store.dart';
import '../domain/plan.dart';

class PlanView extends StatelessWidget {
  const PlanView({super.key, required this.store, required this.today});

  final AppStore store;
  final String today;

  @override
  Widget build(BuildContext context) {
    final state = store.state;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '10-day plan',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'A missed day shifts everything after it by one — never doubles up.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        for (final d in planDays) ...[
          Builder(
            builder: (context) {
              final date = effectiveDate(d.day, state.missedDays);
              final missed = state.missedDays.contains(d.day);
              final done = d.tasks.where((t) => state.tasks[t.key] ?? false).length;
              final isToday = date == today;

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isToday
                        ? const Color(0xFFC9A227)
                        : theme.colorScheme.outlineVariant,
                    width: isToday ? 2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DAY ${d.day} · $date${missed ? ' · MARKED MISSED (LATER DAYS SHIFTED)' : ''}',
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
                        children: [
                          Text(
                            d.title,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            d.arabic,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(d.summary),
                      const SizedBox(height: 6),
                      Text(
                        '$done of ${d.tasks.length} tasks done',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => store.update((s) {
                          if (s.missedDays.contains(d.day)) {
                            s.missedDays.remove(d.day);
                          } else {
                            s.missedDays.add(d.day);
                          }
                        }),
                        child: Text(
                          missed ? 'Unmark missed' : 'Mark day missed (shifts plan)',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
