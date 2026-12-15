import 'package:flutter/material.dart';

import '../models/training_plan.dart';
import '../utils/date_util.dart';
import 'progress_ring.dart';
import 'skill_widgets.dart';

/// Summary card for one training plan: focus skill, dates, drill count and
/// a progress ring showing how many drills are ticked off.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.onTap, this.pending = false});

  final TrainingPlan plan;
  final VoidCallback onTap;
  final bool pending; // saved on the phone, not yet on the server

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = plan.focusSkill.color;
    final percent = (plan.progress * 100).round();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: color), // skill colour strip
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Row(
                    children: [
                      SkillIcon(icon: plan.focusSkill.icon, color: color),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(plan.title,
                                maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              '${DateUtil.short(plan.startDate)} – ${DateUtil.short(plan.endDate)}',
                              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 10,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _Info(icon: Icons.fitness_center, label: '${plan.items.length} drills'),
                                _Info(icon: Icons.timer_outlined, label: '${plan.totalMinutes} min/week'),
                                if (pending) const _Info(icon: Icons.cloud_upload_outlined, label: 'Waiting to sync'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ProgressRing(
                        progress: plan.progress,
                        size: 56,
                        strokeWidth: 6,
                        color: color,
                        child: Text('$percent%', style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color)),
      ],
    );
  }
}
