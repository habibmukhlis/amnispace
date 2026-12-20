import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String storageKey = 'ammispace-v1';

const List<String> weakSpotKinds = [
  'hesitation',
  'mutashabihat',
  'mistake',
  'other',
];

const Map<int, String> juzLabels = {
  0: 'Not started',
  1: 'Recited',
  2: 'Checked',
  3: 'Weak spots',
};

class WeakSpot {
  WeakSpot({
    required this.id,
    required this.ref,
    required this.kind,
    required this.note,
    required this.resolved,
    required this.created,
  });

  final String id;
  final String ref;
  final String kind;
  final String note;
  bool resolved;
  final String created;

  Map<String, dynamic> toJson() => {
        'id': id,
        'ref': ref,
        'kind': kind,
        'note': note,
        'resolved': resolved,
        'created': created,
      };

  static WeakSpot? fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final id = raw['id'];
    final ref = raw['ref'];
    final kind = raw['kind'];
    final note = raw['note'];
    final resolved = raw['resolved'];
    final created = raw['created'];
    if (id is! String ||
        ref is! String ||
        kind is! String ||
        !weakSpotKinds.contains(kind) ||
        note is! String ||
        resolved is! bool ||
        created is! String) {
      return null;
    }
    return WeakSpot(
      id: id,
      ref: ref,
      kind: kind,
      note: note,
      resolved: resolved,
      created: created,
    );
  }
}

class QuestEntry {
  QuestEntry({
    required this.answers,
    required this.done,
    required this.updated,
  });

  final List<String> answers;
  final bool done;
  final String updated;

  Map<String, dynamic> toJson() => {
        'answers': answers,
        'done': done,
        'updated': updated,
      };

  static QuestEntry? fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final answers = raw['answers'];
    final done = raw['done'];
    final updated = raw['updated'];
    if (answers is! List ||
        !answers.every((a) => a is String) ||
        done is! bool ||
        updated is! String) {
      return null;
    }
    return QuestEntry(
      answers: answers.cast<String>(),
      done: done,
      updated: updated,
    );
  }
}

class AppState {
  AppState({
    required this.tasks,
    required this.missedDays,
    required this.juz,
    required this.weakSpots,
    required this.quests,
    required this.routines,
  });

  final Map<String, bool> tasks;
  final List<int> missedDays;
  final Map<String, int> juz;
  final List<WeakSpot> weakSpots;
  final Map<String, Map<String, QuestEntry>> quests;
  final Map<String, Map<String, bool>> routines;

  factory AppState.seed() => AppState(
        tasks: {'d1-t1-hizb19': true}, // confirmed done 9 Dec 2026
        missedDays: [],
        juz: {},
        weakSpots: [],
        quests: {},
        routines: {},
      );

  Map<String, dynamic> toJson() => {
        'version': 1,
        'tasks': tasks,
        'missedDays': missedDays,
        'juz': juz,
        'weakSpots': weakSpots.map((w) => w.toJson()).toList(),
        'quests': quests.map(
          (date, entries) => MapEntry(
            date,
            entries.map((id, entry) => MapEntry(id, entry.toJson())),
          ),
        ),
        'routines': routines,
      };

  static AppState? parse(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic> || decoded['version'] != 1) {
        return null;
      }
      final tasksRaw = decoded['tasks'];
      if (tasksRaw is! Map<String, dynamic> ||
          !tasksRaw.values.every((v) => v is bool)) {
        return null;
      }
      final tasks = tasksRaw.map((k, v) => MapEntry(k, v as bool));

      final missedDays = <int>[];
      final missedRaw = decoded['missedDays'];
      if (missedRaw != null) {
        if (missedRaw is! List || !missedRaw.every((d) => d is int)) {
          return null;
        }
        missedDays.addAll(missedRaw.cast<int>());
      }

      final juz = <String, int>{};
      final juzRaw = decoded['juz'];
      if (juzRaw != null) {
        if (juzRaw is! Map<String, dynamic> ||
            !juzRaw.values.every((v) => v is int && v >= 0 && v <= 3)) {
          return null;
        }
        juzRaw.forEach((k, v) => juz[k] = v as int);
      }

      final weakSpots = <WeakSpot>[];
      final weakRaw = decoded['weakSpots'];
      if (weakRaw != null) {
        if (weakRaw is! List) return null;
        for (final item in weakRaw) {
          final parsed = WeakSpot.fromJson(item);
          if (parsed == null) return null;
          weakSpots.add(parsed);
        }
      }

      final quests = <String, Map<String, QuestEntry>>{};
      final questsRaw = decoded['quests'];
      if (questsRaw != null) {
        if (questsRaw is! Map<String, dynamic>) return null;
        for (final entry in questsRaw.entries) {
          final dayRaw = entry.value;
          if (dayRaw is! Map<String, dynamic>) return null;
          final dayMap = <String, QuestEntry>{};
          for (final q in dayRaw.entries) {
            if (q.key != 'anchor' && q.key != 'journal') return null;
            final parsed = QuestEntry.fromJson(q.value);
            if (parsed == null) return null;
            dayMap[q.key] = parsed;
          }
          quests[entry.key] = dayMap;
        }
      }

      final routines = <String, Map<String, bool>>{};
      final routinesRaw = decoded['routines'];
      if (routinesRaw != null) {
        if (routinesRaw is! Map<String, dynamic>) return null;
        for (final entry in routinesRaw.entries) {
          final dayRaw = entry.value;
          if (dayRaw is! Map<String, dynamic> ||
              !dayRaw.values.every((v) => v is bool)) {
            return null;
          }
          routines[entry.key] = dayRaw.map((k, v) => MapEntry(k, v as bool));
        }
      }

      return AppState(
        tasks: tasks,
        missedDays: missedDays,
        juz: juz,
        weakSpots: weakSpots,
        quests: quests,
        routines: routines,
      );
    } catch (_) {
      return null;
    }
  }
}

abstract class StorageAdapter {
  String? getItem(String key);
  Future<void> setItem(String key, String value);
  Future<void> removeItem(String key);
}

class MemoryStorageAdapter implements StorageAdapter {
  final Map<String, String> _data = {};

  @override
  String? getItem(String key) => _data[key];

  @override
  Future<void> setItem(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> removeItem(String key) async {
    _data.remove(key);
  }
}

class SharedPreferencesStorage implements StorageAdapter {
  SharedPreferencesStorage(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPreferencesStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPreferencesStorage(prefs);
  }

  @override
  String? getItem(String key) => _prefs.getString(key);

  @override
  Future<void> setItem(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> removeItem(String key) => _prefs.remove(key);
}

class AppStore extends ChangeNotifier {
  AppStore(this._storage) : _state = _load(_storage);

  final StorageAdapter _storage;
  AppState _state;

  AppState get state => _state;

  static AppState _load(StorageAdapter storage) {
    final raw = storage.getItem(storageKey);
    if (raw == null) return AppState.seed();
    return AppState.parse(raw) ?? AppState.seed();
  }

  Future<void> update(void Function(AppState state) mutator) async {
    mutator(_state);
    notifyListeners();
    await _storage.setItem(storageKey, jsonEncode(_state.toJson()));
  }

  String exportJson() =>
      const JsonEncoder.withIndent('  ').convert(_state.toJson());

  Future<bool> importJson(String json) async {
    final parsed = AppState.parse(json);
    if (parsed == null) return false;
    _state = parsed;
    notifyListeners();
    await _storage.setItem(storageKey, jsonEncode(_state.toJson()));
    return true;
  }

  Future<void> reset() async {
    _state = AppState.seed();
    notifyListeners();
    await _storage.removeItem(storageKey);
    await _storage.setItem(storageKey, jsonEncode(_state.toJson()));
  }
}
