import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/plan_controller.dart';
import '../../models/training_plan.dart';
import '../../utils/date_util.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/responsive.dart';
import '../../widgets/skill_widgets.dart';
import '../drills/drill_detail_screen.dart';
import 'add_plan_item_screen.dart';
import 'plan_form_screen.dart';

/// One plan: progress, then the drills for each weekday with tick boxes.
class PlanDetailScreen extends StatelessWidget {
  const PlanDetailScreen({super.key, required this.planId});

  final String planId;

  Future<void> _addDrill(BuildContext context, TrainingPlan plan) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => AddPlanItemScreen(plan: plan)),
    );
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _delete(BuildContext context, TrainingPlan plan) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this plan?'),
        content: Text('"${plan.title}" and its ${plan.items.length} planned drills will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final plans = context.read<PlanController>();
    final messenger = ScaffoldMessenger.of(context);
    final removed = plans.delete(plan);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(
      content: const Text('Plan deleted'),
      action: SnackBarAction(label: 'Undo', onPressed: () => plans.restore(removed)),
    ));
  }

  Future<void> _reset(BuildContext context, TrainingPlan plan) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start the plan again?'),
        content: const Text('All ticks are cleared so you can repeat this plan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear ticks')),
        ],
      ),
    );
    if (yes == true && context.mounted) context.read<PlanController>().resetProgress(plan);
  }

  @override
  Widget build(BuildContext context) {
    final plans = context.watch<PlanController>();
    final plan = plans.byId(planId);
    if (plan == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.help_outline, title: 'Plan not found'),
      );
    }
    final full = plan.items.length >= PlanController.maxItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Training plan'),
        actions: [
          IconButton(
            tooltip: 'Edit plan',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PlanFormScreen(plan: plan)),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) => v == 'reset' ? _reset(context, plan) : _delete(context, plan),
            itemBuilder: (_) => [
              if (plan.doneCount > 0)
                const PopupMenuItem(
                  value: 'reset',
                  child: ListTile(leading: Icon(Icons.restart_alt), title: Text('Clear ticks')),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete plan')),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          onPressed: full ? null : () => _addDrill(context, plan),
          icon: const Icon(Icons.add),
          label: Text(full ? 'Plan is full (${PlanController.maxItems} drills)' : 'Add drill'),
        ),
      ),
      body: ResponsiveCenter(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _Header(plan: plan, pending: plans.isPending(plan.id)),
            const SizedBox(height: 8),
            if (plan.items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: EmptyState(
                  icon: Icons.playlist_add,
                  title: 'No drills yet',
                  message: 'Tap "Add drill" to schedule drills on the days you train.',
                ),
              )
            else
              for (var day = 1; day <= 7; day++)
                if (plan.items.any((i) => i.day == day)) _DaySection(plan: plan, day: day),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.plan, required this.pending});

  final TrainingPlan plan;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final color = plan.focusSkill.color;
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
                      Text(plan.title, style: text.headlineSmall),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Chip(
                            avatar: Icon(plan.focusSkill.icon, size: 18, color: color),
                            label: Text(plan.focusSkill.label),
                            visualDensity: VisualDensity.compact,
                          ),
                          Chip(
                            avatar: const Icon(Icons.date_range, size: 18),
                            label: Text('${DateUtil.short(plan.startDate)} – ${DateUtil.short(plan.endDate)}'),
                            visualDensity: VisualDensity.compact,
                          ),
                          if (pending)
                            const Chip(
                              avatar: Icon(Icons.cloud_upload_outlined, size: 18),
                              label: Text('Waiting to sync'),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ProgressRing(
                  progress: plan.progress,
                  size: 84,
                  strokeWidth: 9,
                  color: color,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${plan.doneCount}/${plan.items.length}',
                          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      Text('done', style: text.labelSmall),
                    ],
                  ),
                ),
              ],
            ),
            if (plan.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(plan.notes, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            ],
            const SizedBox(height: 8),
            Text('${plan.totalMinutes} minutes of practice each week',
                style: text.labelLarge?.copyWith(color: scheme.primary)),
          ],
        ),
      ),
    );
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({required this.plan, required this.day});

  final TrainingPlan plan;
  final int day;

  static const _fullNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isToday = plan.isActiveOn(DateUtil.today()) && DateUtil.today().weekday == day;
    final plans = context.read<PlanController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
          child: Row(
            children: [
              Text(_fullNames[day - 1], style: text.titleMedium),
              if (isToday) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(10)),
                  child: Text('TODAY', style: text.labelSmall?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w800)),
                ),
              ],
            ],
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < plan.items.length; i++)
                if (plan.items[i].day == day)
                  ListTile(
                    leading: Checkbox(
                      value: plan.items[i].done,
                      onChanged: (_) => plans.toggleItem(plan, i),
                    ),
                    title: Text(
                      plan.items[i].drillTitle,
                      style: plan.items[i].done
                          ? TextStyle(decoration: TextDecoration.lineThrough, color: scheme.onSurfaceVariant)
                          : null,
                    ),
                    subtitle: Text('${plan.items[i].minutes} min'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => DrillDetailScreen(drillId: plan.items[i].drillId)),
                    ),
                    trailing: IconButton(
                      tooltip: 'Remove from plan',
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => plans.removeItem(plan, i),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}
