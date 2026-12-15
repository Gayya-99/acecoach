import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/plan_controller.dart';
import '../controllers/theme_controller.dart';
import '../widgets/ace_nav_bar.dart';
import '../widgets/responsive.dart';
import '../widgets/sync_status_banner.dart';
import 'dashboard/dashboard_screen.dart';
import 'drills/drill_library_screen.dart';
import 'plans/plan_list_screen.dart';
import 'practice/practice_log_screen.dart';
import 'profile_screen.dart';
import 'quiz/quiz_home_screen.dart';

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

class _HomeShellState extends State<HomeShell> with SingleTickerProviderStateMixin {
  int _index = 0;

  static const _tabs = [
    (label: 'Home', title: 'AceCoach', icon: Icons.space_dashboard_outlined, selected: Icons.space_dashboard_rounded),
    (label: 'Drills', title: 'Drill library', icon: Icons.sports_tennis_outlined, selected: Icons.sports_tennis_rounded),
    (label: 'Practice', title: 'Practice log', icon: Icons.timer_outlined, selected: Icons.timer_rounded),
    (label: 'Plans', title: 'Training plans', icon: Icons.event_note_outlined, selected: Icons.event_note_rounded),
    (label: 'Profile', title: 'Profile', icon: Icons.account_circle_outlined, selected: Icons.account_circle_rounded),
  ];

  // Page change animation: the new tab fades in and slides up slightly.
  late final AnimationController _pageAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final Animation<double> _fade = CurvedAnimation(parent: _pageAnim, curve: Curves.easeOut);
  late final Animation<Offset> _slide = Tween(begin: const Offset(0, 0.03), end: Offset.zero)
      .animate(CurvedAnimation(parent: _pageAnim, curve: Curves.easeOutCubic));

  void _open(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    _pageAnim.forward(from: 0);
  }

  @override
  void dispose() {
    _pageAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onOpenTab: _open),
      const DrillLibraryScreen(),
      const PracticeLogScreen(),
      const PlanListScreen(),
      const ProfileScreen(),
    ];
    final content = ResponsiveCenter(
      maxWidth: _index == 0 ? 960 : 720,
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          // IndexedStack keeps every tab alive, so scroll positions and
          // filters are kept when switching tabs.
          child: IndexedStack(index: _index, children: pages),
        ),
      ),
    );
    // Offline / syncing banner above every tab.
    final body = Column(
      children: [
        const SyncStatusBanner(),
        Expanded(child: content),
      ],
    );
    // Drills still to do today, shown as a badge on the Plans tab.
    final todo = context
        .watch<PlanController>()
        .todayItems
        .where((t) => !t.$1.items[t.$2].done)
        .length;
    final wide = Breakpoints.isExpanded(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_tabs[_index].title),
        actions: [
          IconButton(
            tooltip: 'Tennis quiz',
            icon: const Icon(Icons.quiz_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const QuizHomeScreen()),
            ),
          ),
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
                        icon: t.label == 'Plans' && todo > 0
                            ? Badge(label: Text('$todo'), child: Icon(t.icon))
                            : Icon(t.icon),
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
          : AceNavBar(
              selectedIndex: _index,
              onSelected: _open,
              items: [
                for (final (i, t) in _tabs.indexed)
                  AceNavItem(
                    label: t.label,
                    icon: t.icon,
                    selectedIcon: t.selected,
                    badge: i == 3 ? todo : 0,
                  ),
              ],
            ),
    );
  }
}
