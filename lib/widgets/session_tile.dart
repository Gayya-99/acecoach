import 'package:flutter/material.dart';

import '../models/practice_session.dart';
import 'rating_selector.dart';
import 'skill_widgets.dart';

/// One practice session in a list. Shows a small cloud icon while the
/// session is only saved on the phone and still waiting to sync.
class SessionTile extends StatelessWidget {
  const SessionTile({super.key, required this.session, this.pendingSync = false, this.onTap});

  final PracticeSession session;
  final bool pendingSync;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final title = session.drillTitle ?? '${session.skill.label} practice';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkillIcon.skill(session.skill, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(title, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        if (pendingSync)
                          Tooltip(
                            message: 'Saved on this phone, waiting to sync',
                            child: Icon(Icons.cloud_upload_outlined, size: 18, color: scheme.tertiary),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.timer_outlined, size: 16, color: scheme.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text('${session.durationMins} min', style: text.labelLarge),
                          ],
                        ),
                        RatingSelector(value: session.rating, size: 14, showLabel: false),
                      ],
                    ),
                    if (session.notes.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        session.notes,
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
