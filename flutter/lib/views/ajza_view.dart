import 'package:flutter/material.dart';

import '../data/store.dart';

class AjzaView extends StatelessWidget {
  const AjzaView({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final state = store.state;
    final theme = Theme.of(context);
    final recited = state.juz.values.where((v) => v >= 1).length;
    final checked = state.juz.values.where((v) => v >= 2).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          "30 ajza' map",
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          "$recited recited · $checked checked · tap a juz' to cycle: not started → recited → checked → weak spots logged",
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 120,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.35,
          ),
          itemCount: 30,
          itemBuilder: (context, index) {
            final n = index + 1;
            final key = '$n';
            final status = state.juz[key] ?? 0;

            Color? bg;
            Color? fg;
            Color borderColor = theme.colorScheme.outlineVariant;
            if (status == 1) {
              borderColor = const Color(0xFFC9A227);
            } else if (status == 2) {
              bg = const Color(0xFF0B3D24);
              fg = const Color(0xFFF3EAD0);
              borderColor = const Color(0xFF0B3D24);
            } else if (status == 3) {
              borderColor = const Color(0xFFB3261E);
            }

            return OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
                side: BorderSide(color: borderColor, width: status > 0 ? 1.5 : 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              ),
              onPressed: () => store.update((s) {
                s.juz[key] = ((s.juz[key] ?? 0) + 1) % 4;
              }),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$n',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    juzLabels[status] ?? 'Not started',
                    style: TextStyle(
                      fontSize: 11,
                      color: status == 2
                          ? const Color(0xFFD9E6D5)
                          : theme.textTheme.bodySmall?.color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
