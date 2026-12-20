import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/store.dart';
import '../domain/plan.dart';

class MoreView extends StatefulWidget {
  const MoreView({super.key, required this.store});

  final AppStore store;

  @override
  State<MoreView> createState() => _MoreViewState();
}

class _MoreViewState extends State<MoreView> {
  String _dataStatus = '';

  Future<void> _exportJson() async {
    final json = widget.store.exportJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    setState(() => _dataStatus = 'Backup JSON copied to clipboard.');
  }

  Future<void> _importJsonDialog() async {
    final ctrl = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import JSON backup'),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste AMMISPACE / AmniSpace v1 JSON here…',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(ctrl.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (submitted == null || submitted.trim().isEmpty) return;
    final ok = await widget.store.importJson(submitted);
    if (!mounted) return;
    setState(() {
      _dataStatus = ok
          ? 'Backup imported.'
          : 'Import failed — not a valid AmniSpace v1 backup.';
    });
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all data?'),
        content: const Text('This clears all AmniSpace data on this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.store.reset();
      if (!mounted) return;
      setState(() => _dataStatus = 'All local data reset.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.store.state;
    final theme = Theme.of(context);
    final totalTasks = state.tasks.length;
    final doneTasks = state.tasks.values.where((v) => v).length;
    final openWeak = state.weakSpots.where((w) => !w.resolved).length;
    final recitedAjza = state.juz.values.where((v) => v >= 1).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'More',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  "$doneTasks of $totalTasks recorded tasks done · $openWeak open weak spots · $recitedAjza ajza' recited",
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
                  'Reminders',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                for (final item in reminderRhythm)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $item'),
                  ),
                const SizedBox(height: 6),
                Text(
                  'Tip: add flutter_local_notifications + timezone to schedule these natively on Android and iOS.',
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
                  'Your data',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Everything is stored only on this device using the same v1 JSON format as the web PWA.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: _exportJson,
                      child: const Text('Export JSON'),
                    ),
                    OutlinedButton(
                      onPressed: _importJsonDialog,
                      child: const Text('Import JSON'),
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB3261E),
                        side: const BorderSide(color: Color(0xFFB3261E)),
                      ),
                      onPressed: _confirmReset,
                      child: const Text('Reset all data'),
                    ),
                  ],
                ),
                if (_dataStatus.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_dataStatus, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
