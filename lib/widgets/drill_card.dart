import 'package:flutter/material.dart';

import '../models/drill.dart';
import 'skill_widgets.dart';

/// CUSTOM COMPONENT: a card for one drill. A coloured strip on the left
/// shows the skill, followed by the skill icon, title, level bars and time.
/// Used in the drill library and when choosing drills for a plan.
class DrillCard extends StatelessWidget {
  const DrillCard({super.key, required this.drill, this.onTap, this.trailing});

  final Drill drill;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = drill.skill.color;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                  child: Row(
                    children: [
                      SkillIcon.skill(drill.skill),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(drill.title,
                                style: text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text(drill.description,
                                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                LevelBadge(level: drill.level),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.timer_outlined, size: 16, color: scheme.onSurfaceVariant),
                                    const SizedBox(width: 4),
                                    Text('${drill.durationMins} min', style: text.labelMedium),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      trailing ?? Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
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
