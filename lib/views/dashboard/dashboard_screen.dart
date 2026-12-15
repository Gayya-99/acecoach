import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/drill_controller.dart';
import '../../controllers/plan_controller.dart';
import '../../controllers/quiz_controller.dart';
import '../../controllers/session_controller.dart';
import '../../models/drill.dart';
import '../../models/progress_stats.dart';
import '../../models/skill.dart';
import '../../utils/app_images.dart';
import '../../utils/app_theme.dart';
import '../../widgets/drill_card.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/session_tile.dart';
import '../../widgets/skill_radar_chart.dart';
import '../../widgets/skill_widgets.dart';
import '../../widgets/week_bars.dart';
import '../quiz/quiz_home_screen.dart';
import '../drills/drill_detail_screen.dart';
import '../practice/session_form_screen.dart';

/// Home dashboard: weekly goal, streak, this week's minutes, skill balance,
/// a suggested next drill and the latest sessions.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenTab});

  /// Lets "See all" buttons switch to another tab of the home screen.
  final ValueChanged<int> onOpenTab;

  /// Weekly practice goal in minutes, based on the player's level.
  static int weeklyGoal(Level level) => switch (level) {
        Level.beginner => 90,
        Level.intermediate => 150,
        Level.advanced => 240,
      };

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AuthController>().profile;
    final sessions = context.watch<SessionController>();
    final drills = context.watch<DrillController>();
    final stats = ProgressStats(sessions.items);
    final level = profile?.level ?? Level.beginner;
    final goal = weeklyGoal(level);
    final focus = stats.weakestSkill;
    final suggestion = _suggestDrill(drills, focus, level);
    final recent = sessions.filteredRecent(3);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        final weekCard = _WeekGoalCard(stats: stats, goal: goal);
        final streakCard = _StreakCard(stats: stats);
        final barsCard = _Panel(
          title: 'This week',
          trailing: Text('${stats.weekMinutes} min', style: Theme.of(context).textTheme.titleMedium),
          child: WeekBars(minutes: stats.dayMinutes, todayIndex: stats.today.weekday - 1),
        );
        final radarCard = _Panel(
          title: 'Skill balance',
          subtitle: 'Minutes per skill, last 30 days',
          child: Center(child: SkillRadarChart(minutes: stats.skillMinutes30)),
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _Greeting(name: profile?.firstName ?? '', level: level),
            const SizedBox(height: 16),
            if (wide)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 3, child: weekCard),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: streakCard),
                  ],
                ),
              )
            else ...[
              weekCard,
              const SizedBox(height: 12),
              streakCard,
            ],
            const SizedBox(height: 12),
            _TodayPlanCard(onOpenPlans: () => onOpenTab(3)),
            const SizedBox(height: 12),
            const _QuizCard(),
            const SizedBox(height: 12),
            _FocusCard(skill: focus, drill: suggestion),
            const SizedBox(height: 12),
            if (wide)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: barsCard),
                    const SizedBox(width: 12),
                    Expanded(child: radarCard),
                  ],
                ),
              )
            else ...[
              barsCard,
              const SizedBox(height: 12),
              radarCard,
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Text('Recent practice', style: Theme.of(context).textTheme.titleLarge)),
                TextButton(onPressed: () => onOpenTab(2), child: const Text('See all')),
              ],
            ),
            const SizedBox(height: 4),
            if (recent.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('No sessions yet. Log your first practice to see your progress here.',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SessionFormScreen()),
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text('Log practice'),
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final s in recent)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SessionTile(
                    session: s,
                    pendingSync: sessions.pendingIds.contains(s.id),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SessionFormScreen(session: s)),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }

  /// A drill for the least-practised skill, at the player's level if possible.
  static Drill? _suggestDrill(DrillController drills, Skill skill, Level level) {
    final options = drills.forSkill(skill);
    if (options.isEmpty) return null;
    return options.firstWhere((d) => d.level == level, orElse: () => options.first);
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name, required this.level});

  final String name;
  final Level level;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final hello = hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening');
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        constraints: const BoxConstraints(minHeight: 170),
        decoration: BoxDecoration(
          color: AppTheme.navy,
          image: DecorationImage(
            image: const AssetImage(AppImages.heroClay),
            fit: BoxFit.cover,
            alignment: const Alignment(0.4, -0.3), // keep the player and ball in view
            // If the photo cannot be loaded, the navy card is shown without it.
            onError: (_, __) {},
          ),
        ),
        // Dark brand gradient over the photo so the white text stays readable.
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppTheme.navy.withValues(alpha: 0.95),
                const Color(0xFF0B5D4B).withValues(alpha: 0.75),
                Colors.transparent,
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Text(
                  '$hello${name.isEmpty ? '' : ', $name'}',
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, height: 1.15),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.ballYellow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${level.label.toUpperCase()} PLAYER',
                  style: const TextStyle(color: AppTheme.navy, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Every session builds your game.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekGoalCard extends StatelessWidget {
  const _WeekGoalCard({required this.stats, required this.goal});

  final ProgressStats stats;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final progress = stats.weekMinutes / goal;
    final left = goal - stats.weekMinutes;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ProgressRing(
              progress: progress,
              size: 104,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${(progress * 100).clamp(0, 999).round()}%', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text('of goal', style: text.labelSmall),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weekly goal', style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text('${stats.weekMinutes} / $goal min', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    left > 0 ? '$left min to go this week' : 'Goal reached. Great work!',
                    style: text.bodyMedium?.copyWith(color: left > 0 ? scheme.onSurfaceVariant : scheme.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.stats});

  final ProgressStats stats;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _Stat(
                icon: Icons.local_fire_department,
                color: const Color(0xFFEF6C00),
                value: '${stats.streakDays}',
                label: 'day streak',
              ),
            ),
            Container(width: 1, height: 48, color: scheme.outlineVariant),
            Expanded(
              child: _Stat(
                icon: Icons.event_available,
                color: scheme.primary,
                value: '${stats.weekSessions}',
                label: stats.weekSessions == 1 ? 'session this week' : 'sessions this week',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.color, required this.value, required this.label});

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(value, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        Text(label, style: text.labelMedium, textAlign: TextAlign.center),
      ],
    );
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({required this.skill, required this.drill});

  final Skill skill;
  final Drill? drill;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      color: skill.color.withValues(alpha: 0.10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkillIcon.skill(skill, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Suggested focus: ${skill.label}', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('You have practised ${skill.label.toLowerCase()} the least in the last 30 days. Try this drill next:'),
            const SizedBox(height: 12),
            if (drill != null)
              DrillCard(
                drill: drill!,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => DrillDetailScreen(drillId: drill!.id)),
                ),
              )
            else
              const Text('Connect to the internet once to download the drill library.'),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      if (subtitle != null)
                        Text(subtitle!, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// Today's drills from the current training plans, with tick boxes.
class _TodayPlanCard extends StatelessWidget {
  const _TodayPlanCard({required this.onOpenPlans});

  final VoidCallback onOpenPlans;

  @override
  Widget build(BuildContext context) {
    final plans = context.watch<PlanController>();
    final today = plans.todayItems;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final done = today.where((t) => t.$1.items[t.$2].done).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.today, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text("Today's plan", style: text.titleMedium)),
                if (today.isNotEmpty) Text('$done/${today.length} done', style: text.labelLarge),
                TextButton(onPressed: onOpenPlans, child: const Text('Plans')),
              ],
            ),
            if (today.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 8, 8),
                child: Text(
                  plans.current.isEmpty
                      ? 'No plan for this week yet. Make one in the Plans tab.'
                      : 'Nothing planned for today. Rest or practise freely.',
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              )
            else
              for (final (plan, i) in today)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: plan.items[i].done,
                  onChanged: (_) => plans.toggleItem(plan, i),
                  title: Text(plan.items[i].drillTitle),
                  subtitle: Text('${plan.items[i].minutes} min · ${plan.title}'),
                ),
          ],
        ),
      ),
    );
  }
}

/// Invites the player to test their knowledge; shows the latest score.
class _QuizCard extends StatelessWidget {
  const _QuizCard();

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizController>();
    final last = quiz.results.isEmpty ? null : quiz.results.first;
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QuizHomeScreen())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(gradient: AppTheme.heroGradient, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.quiz_rounded, color: AppTheme.ballYellow),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tennis quiz', style: text.titleMedium),
                    Text(
                      last == null
                          ? 'Test what you know about rules and technique'
                          : 'Last score: ${last.percent}% (${last.score}/${last.total})',
                      style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
