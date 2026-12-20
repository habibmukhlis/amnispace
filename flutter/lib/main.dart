import 'package:flutter/material.dart';

import 'data/store.dart';
import 'domain/plan.dart';
import 'modules/evening_block.dart';
import 'modules/registry.dart';
import 'views/ajza_view.dart';
import 'views/more_view.dart';
import 'views/plan_view.dart';
import 'views/quests_view.dart';
import 'views/routines_view.dart';
import 'views/today_view.dart';
import 'views/weak_spots_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  RoutineRegistry.register(eveningBlockModule);
  final storage = await SharedPreferencesStorage.create();
  final store = AppStore(storage);
  runApp(AmniSpaceApp(store: store));
}

ThemeData _buildTheme(Brightness brightness) {
  const green = Color(0xFF0B3D24);
  const gold = Color(0xFFC9A227);
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: green,
    brightness: brightness,
    primary: isDark ? gold : green,
    secondary: gold,
    surface: isDark ? const Color(0xFF16211B) : Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        isDark ? const Color(0xFF0E1512) : const Color(0xFFF7F5EE),
    appBarTheme: const AppBarTheme(
      backgroundColor: green,
      foregroundColor: Color(0xFFF3EAD0),
      elevation: 0,
    ),
    cardTheme: CardTheme(
      elevation: 0,
      color: isDark ? const Color(0xFF16211B) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark ? const Color(0xFF2A3A30) : const Color(0xFFDDD8C8),
        ),
      ),
    ),
  );
}

class AmniSpaceApp extends StatelessWidget {
  const AmniSpaceApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AmniSpace',
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: AppShell(store: store),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});

  final AppStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    NavigationDestination(icon: Icon(Icons.today_outlined), label: 'Today'),
    NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Plan'),
    NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: "Ajza'"),
    NavigationDestination(icon: Icon(Icons.flag_outlined), label: 'Weak'),
    NavigationDestination(icon: Icon(Icons.edit_note_outlined), label: 'Quests'),
    NavigationDestination(icon: Icon(Icons.repeat_outlined), label: 'Routines'),
    NavigationDestination(icon: Icon(Icons.more_horiz_outlined), label: 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    final today = toIsoDate(DateTime.now());
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final views = [
          TodayView(store: widget.store, today: today),
          PlanView(store: widget.store, today: today),
          AjzaView(store: widget.store),
          WeakSpotsView(store: widget.store, today: today),
          QuestsView(store: widget.store, today: today),
          RoutinesView(store: widget.store, today: today),
          MoreView(store: widget.store),
        ];

        final content = Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: views[_selectedIndex],
          ),
        );

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xFF0B3D24),
                  foregroundColor: Color(0xFFC9A227),
                  child: Text(
                    'A',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AMNISPACE',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      "Qur'an · hifz · quests · routines",
                      style: TextStyle(fontSize: 11, color: Color(0xFFD9E6D5)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          body: isWide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (i) =>
                          setState(() => _selectedIndex = i),
                      labelType: NavigationRailLabelType.all,
                      destinations: _destinations
                          .map(
                            (d) => NavigationRailDestination(
                              icon: d.icon,
                              label: Text(d.label),
                            ),
                          )
                          .toList(),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: content),
                  ],
                )
              : content,
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  destinations: _destinations,
                ),
        );
      },
    );
  }
}
