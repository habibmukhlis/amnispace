import 'dart:convert';

import 'package:amnispace/data/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppStore', () {
    test('seeds initial state when storage is empty', () {
      final store = AppStore(MemoryStorageAdapter());
      expect(store.state.tasks['d1-t1-hizb19'], isTrue);
      expect(store.state.missedDays, isEmpty);
    });

    test('round-trips valid v1 JSON backups', () async {
      final source = AppStore(MemoryStorageAdapter());
      await source.update((s) {
        s.tasks['d1-qaf-recite'] = true;
        s.missedDays.add(2);
        s.juz['1'] = 2;
        s.weakSpots.add(
          WeakSpot(
            id: 'ws-1',
            ref: '3:142',
            kind: 'hesitation',
            note: 'Paused at verse ending',
            resolved: false,
            created: '2026-12-09',
          ),
        );
      });

      final target = AppStore(MemoryStorageAdapter());
      final ok = await target.importJson(source.exportJson());
      expect(ok, isTrue);
      expect(target.state.toJson(), source.state.toJson());
    });

    test('rejects malformed or schema-invalid JSON on import', () async {
      final store = AppStore(MemoryStorageAdapter());
      final before = store.exportJson();

      final bad = [
        'not-json',
        jsonEncode({'version': 2, 'tasks': {}}),
        jsonEncode({'version': 1, 'tasks': 'bad'}),
        jsonEncode({'version': 1, 'tasks': {}, 'missedDays': ['1']}),
        jsonEncode({'version': 1, 'tasks': {}, 'juz': {'1': 9}}),
        jsonEncode({'version': 1, 'tasks': {}, 'weakSpots': [{'id': 1}]}),
        jsonEncode({
          'version': 1,
          'tasks': {},
          'routines': {'2026-12-09': {'block': 'yes'}},
        }),
      ];

      for (final payload in bad) {
        expect(await store.importJson(payload), isFalse);
      }
      expect(store.exportJson(), before);
    });

    test('resets back to seed state', () async {
      final store = AppStore(MemoryStorageAdapter());
      await store.update((s) {
        s.tasks['extra'] = true;
        s.juz['3'] = 1;
      });
      await store.reset();
      expect(store.state.tasks.containsKey('extra'), isFalse);
      expect(store.state.juz, isEmpty);
    });
  });
}
