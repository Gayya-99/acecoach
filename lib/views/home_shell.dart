import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../widgets/responsive.dart';
import 'dashboard/dashboard_screen.dart';
import 'drills/drill_library_screen.dart';
import 'plans/plan_list_screen.dart';
import 'practice/practice_log_screen.dart';
import 'profile_screen.dart';

/// Main app frame.
///
/// RESPONSIVE: phones get a bottom navigation bar; tablets and desktop
/// browsers (840 px and wider) get a side navigation rail, and the content
/// keeps a readable width in the centre.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _tabs = [
    (label: 'Home', title: 'AceCoach', icon: Icons.dashboard_outlined, selected: Icons.dashboard),
    (label: 'Drills', title: 'Drill library', icon: Icons.menu_book_outlined, selected: Icons.menu_book),
    (label: 'Practice', title: 'Practice log', icon: Icons.edit_note_outlined, selected: Icons.edit_note),
    (label: 'Plans', title: 'Training plans', icon: Icons.calendar_month_outlined, selected: Icons.calendar_month),
    (label: 'Profile', title: 'Profile', icon: Icons.person_outline, selected: Icons.person),
  ];

  void _open(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onOpenTab: _open),
      const DrillLibraryScreen(),
      const PracticeLogScreen(),
      const PlanListScreen(),
      const ProfileScreen(),
    ];
    final body = ResponsiveCenter(
      maxWidth: _index == 0 ? 960 : 720,
      child: IndexedStack(index: _index, children: pages),
    );
    final wide = Breakpoints.isExpanded(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_tabs[_index].title),
        actions: [
          IconButton(
            tooltip: context.watch<ThemeController>().isDark(context) ? 'Light mode' : 'Dark mode',
            icon: Icon(context.watch<ThemeController>().isDark(context)
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: () => context.read<ThemeController>().toggle(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _open,
                  extended: MediaQuery.sizeOf(context).width >= 1200,
                  labelType: MediaQuery.sizeOf(context).width >= 1200
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  destinations: [
                    for (final t in _tabs)
                      NavigationRailDestination(
                        icon: Icon(t.icon),
                        selectedIcon: Icon(t.selected),
                        label: Text(t.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _open,
              destinations: [
                for (final t in _tabs)
                  NavigationDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: t.label),
              ],
            ),
    );
  }
}
