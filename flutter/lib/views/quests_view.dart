import 'package:flutter/material.dart';

import '../data/store.dart';
import '../domain/quests.dart';
import '../domain/words.dart';

class QuestsView extends StatefulWidget {
  const QuestsView({super.key, required this.store, required this.today});

  final AppStore store;
  final String today;

  @override
  State<QuestsView> createState() => _QuestsViewState();
}

class _QuestsViewState extends State<QuestsView> {
  final Map<String, List<TextEditingController>> _controllers = {};
  final Map<String, String> _statusMessages = {};

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    final todayQuests = widget.store.state.quests[widget.today] ?? const {};
    for (final q in questsList) {
      final existing = todayQuests[q.id]?.answers;
      _controllers[q.id] = List.generate(q.questions.length, (i) {
        final text = (existing != null && i < existing.length) ? existing[i] : '';
        return TextEditingController(text: text);
      });
    }
  }

  @override
  void dispose() {
    for (final list in _controllers.values) {
      for (final c in list) {
        c.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _saveQuest(QuestDef def) async {
    final answers = _controllers[def.id]!.map((c) => c.text).toList();
    final done = questComplete(def, answers);
    await widget.store.update((s) {
      final dayMap = s.quests.putIfAbsent(widget.today, () => {});
      dayMap[def.id] = QuestEntry(
        answers: answers,
        done: done,
        updated: DateTime.now().toIso8601String(),
      );
    });
    if (!mounted) return;
    setState(() {
      final totalWords = countWords(answers.join(' '));
      _statusMessages[def.id] = done
          ? 'Completed today ✓'
          : 'Saved as draft — $totalWords words; answer every question and reach ${def.minWords} words to complete.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final todayQ = widget.store.state.quests[widget.today] ?? const {};
    final recentEntries = widget.store.state.quests.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    final recent = recentEntries.take(14).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Quests',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Mirrors your AmniQuest quests. Typed answers stay on this device.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        for (final q in questsList) ...[
          Builder(
            builder: (context) {
              final ctrls = _controllers[q.id]!;
              final words = countWords(ctrls.map((c) => c.text).join(' '));
              final done = todayQ[q.id]?.done ?? false;
              final status = _statusMessages[q.id] ??
                  (done
                      ? 'Completed today.'
                      : 'Answer every question; ${q.minWords} words minimum to complete.');

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${q.title}${done ? ' ✓' : ''}',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Window ${q.window} · minimum ${q.minWords} words · $words words',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < q.questions.length; i++) ...[
                        Text(
                          '${i + 1}. ${q.questions[i]}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: ctrls[i],
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'Write here…',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                      ],
                      FilledButton(
                        onPressed: () => _saveQuest(q),
                        child: Text(done ? 'Save (completed ✓)' : 'Save'),
                      ),
                      const SizedBox(height: 8),
                      Text(status, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recent days',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                if (recent.isEmpty)
                  Text('No entries yet.', style: theme.textTheme.bodySmall)
                else
                  for (final entry in recent)
                    Text(
                      "• ${entry.key} — anchor ${(entry.value['anchor']?.done ?? false) ? '✓' : '○'} · "
                      "journal ${(entry.value['journal']?.done ?? false) ? '✓' : '○'}",
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
