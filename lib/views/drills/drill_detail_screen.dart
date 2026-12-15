import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/drill_controller.dart';
import '../../models/drill.dart';
import '../../widgets/responsive.dart';
import '../../widgets/skill_widgets.dart';
import '../plans/add_plan_item_screen.dart';
import '../practice/session_form_screen.dart';

/// Full drill: description, numbered steps, coaching tips and equipment.
class DrillDetailScreen extends StatelessWidget {
  const DrillDetailScreen({super.key, required this.drillId});

  final String drillId;

  /// Opens a form and shows the message it returns in a SnackBar.
  Future<void> _push(BuildContext context, Widget screen) async {
    final message = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => screen));
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final drill = context.watch<DrillController>().byId(drillId);
    if (drill == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.help_outline, title: 'Drill not found'),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(drill.skill.label)),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.playlist_add),
                label: const FittedBox(child: Text('Add to plan')),
                onPressed: () => _push(context, AddPlanItemScreen(drill: drill)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.edit_note),
                label: const FittedBox(child: Text('Log this drill')),
                onPressed: () => _push(context, SessionFormScreen(initialDrill: drill)),
              ),
            ),
          ],
        ),
      ),
      body: ResponsiveCenter(
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _Header(drill: drill),
          const SizedBox(height: 20),
          _Section(
            title: 'How to do it',
            child: Column(
              children: [
                for (var i = 0; i < drill.steps.length; i++) _Step(number: i + 1, text: drill.steps[i]),
              ],
            ),
          ),
          if (drill.tips.isNotEmpty) ...[
            const SizedBox(height: 20),
            _Section(
              title: 'Coaching tips',
              child: Column(
                children: [for (final tip in drill.tips) _Tip(text: tip)],
              ),
            ),
          ],
        ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.drill});

  final Drill drill;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final color = drill.skill.color;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkillIcon.skill(drill.skill, size: 52),
              const SizedBox(width: 14),
              Expanded(child: Text(drill.title, style: text.headlineSmall)),
            ],
          ),
          const SizedBox(height: 12),
          Text(drill.description, style: text.bodyLarge),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LevelBadge(level: drill.level),
              _Info(icon: Icons.timer_outlined, text: '${drill.durationMins} min'),
              _Info(icon: Icons.inventory_2_outlined, text: drill.equipment),
            ],
          ),
          Divider(height: 24, color: scheme.outlineVariant),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: Theme.of(context).textTheme.labelLarge)),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: scheme.primary,
            child: Text('$number', style: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.tertiary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
