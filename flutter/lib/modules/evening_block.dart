import 'package:flutter/material.dart';

import 'registry.dart';

/// Example module matching the web app's 20:15–20:40 evening study/coding block.
final RoutineModule eveningBlockModule = RoutineModule(
  id: 'evening-block',
  title: 'Evening study / coding block',
  description:
      'One focused 25-minute block, 20:15–20:40. Small and repeatable; a miss just moves on.',
  builder: (context, done, onToggle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '20:15–20:40 · study or coding, one small block.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        done
            ? FilledButton.icon(
                onPressed: onToggle,
                icon: const Icon(Icons.check),
                label: const Text('Done tonight'),
              )
            : OutlinedButton(
                onPressed: onToggle,
                child: const Text('Mark tonight done'),
              ),
      ],
    );
  },
);
