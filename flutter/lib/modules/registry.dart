import 'package:flutter/material.dart';

import '../data/store.dart';

/// Routine module registry — add a new tracker by registering a module here.
/// Per-date tick state is persisted automatically under `state.routines`.
class RoutineModule {
  const RoutineModule({
    required this.id,
    required this.title,
    required this.description,
    required this.builder,
  });

  final String id;
  final String title;
  final String description;
  final Widget Function(BuildContext context, bool done, VoidCallback onToggle)
      builder;
}

class RoutineRegistry {
  static final List<RoutineModule> _modules = [];

  static void register(RoutineModule module) {
    if (!_modules.any((m) => m.id == module.id)) {
      _modules.add(module);
    }
  }

  static List<RoutineModule> get modules => List.unmodifiable(_modules);

  static bool isDone(AppState state, String date, String moduleId) {
    return state.routines[date]?[moduleId] ?? false;
  }
}
