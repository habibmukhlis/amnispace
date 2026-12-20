import 'package:flutter/material.dart';

import '../data/store.dart';
import '../modules/registry.dart';

class RoutinesView extends StatelessWidget {
  const RoutinesView({super.key, required this.store, required this.today});

  final AppStore store;
  final String today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modules = RoutineRegistry.modules;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Routines',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'AmniSpace grows here — each routine is a small module. New trackers plug in without touching the core.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        for (final module in modules) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    module.title,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(module.description),
                  const SizedBox(height: 10),
                  module.builder(
                    context,
                    RoutineRegistry.isDone(store.state, today, module.id),
                    () => store.update((s) {
                      final dayMap = s.routines.putIfAbsent(today, () => {});
                      dayMap[module.id] = !(dayMap[module.id] ?? false);
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
