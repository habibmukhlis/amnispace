import 'package:flutter/material.dart';

import '../data/store.dart';

class WeakSpotsView extends StatefulWidget {
  const WeakSpotsView({super.key, required this.store, required this.today});

  final AppStore store;
  final String today;

  @override
  State<WeakSpotsView> createState() => _WeakSpotsViewState();
}

class _WeakSpotsViewState extends State<WeakSpotsView> {
  final _formKey = GlobalKey<FormState>();
  final _refCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _kind = weakSpotKinds.first;

  @override
  void dispose() {
    _refCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _addWeakSpot() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final id = 'ws-${DateTime.now().microsecondsSinceEpoch}';
    widget.store.update((s) {
      s.weakSpots.add(
        WeakSpot(
          id: id,
          ref: _refCtrl.text.trim(),
          kind: _kind,
          note: _noteCtrl.text.trim(),
          resolved: false,
          created: widget.today,
        ),
      );
    });
    _refCtrl.clear();
    _noteCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorted = [...widget.store.state.weakSpots]
      ..sort((a, b) => (a.resolved ? 1 : 0).compareTo(b.resolved ? 1 : 0));
    final openCount =
        widget.store.state.weakSpots.where((w) => !w.resolved).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Weak-spot log',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _refCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Reference',
                      hintText: 'e.g. Aal-e-Imran 3:142 or page 58',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Reference is required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _kind,
                    decoration: const InputDecoration(
                      labelText: 'Kind',
                      border: OutlineInputBorder(),
                    ),
                    items: weakSpotKinds
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _kind = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Note',
                      hintText: 'What happens here?',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _addWeakSpot,
                    child: const Text('Add weak spot'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('$openCount open', style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        if (sorted.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No weak spots logged yet.'),
          )
        else
          for (final w in sorted) ...[
            Opacity(
              opacity: w.resolved ? 0.6 : 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            w.ref,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Chip(
                            label: Text(
                              w.kind,
                              style: const TextStyle(
                                color: Color(0xFF1C2420),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            backgroundColor: const Color(0xFFC9A227),
                            visualDensity: VisualDensity.compact,
                            side: BorderSide.none,
                          ),
                        ],
                      ),
                      if (w.note.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(w.note),
                      ],
                      const SizedBox(height: 4),
                      Text(w.created, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () => widget.store.update((s) {
                              final item = s.weakSpots.firstWhere((x) => x.id == w.id);
                              item.resolved = !item.resolved;
                            }),
                            child: Text(w.resolved ? 'Reopen' : 'Resolve'),
                          ),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFB3261E),
                              side: const BorderSide(color: Color(0xFFB3261E)),
                            ),
                            onPressed: () => widget.store.update((s) {
                              s.weakSpots.removeWhere((x) => x.id == w.id);
                            }),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}
