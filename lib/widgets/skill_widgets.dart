import 'package:flutter/material.dart';

import '../models/skill.dart';

/// Small reusable pieces that show skills and levels the same way everywhere.

/// Rounded square with the skill's icon on a tint of the skill's colour.
class SkillIcon extends StatelessWidget {
  const SkillIcon({super.key, required this.icon, required this.color, this.size = 44});

  SkillIcon.skill(Skill skill, {Key? key, double size = 44})
      : this(key: key, icon: skill.icon, color: skill.color, size: size);

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}

/// Level shown as 1–3 filled bars plus the level name.
class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key, required this.level});

  final Level level;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filled = level.index + 1;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: 4,
            height: 8.0 + i * 3,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color: i < filled ? scheme.primary : scheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 6),
        Text(level.label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

/// Friendly message for empty lists.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action});

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.outline),
            const SizedBox(height: 12),
            Text(title, style: text.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(message!, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant), textAlign: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

/// Horizontal row of chips: "All skills" plus one chip per skill.
/// Scrolls sideways so it never overflows on small phones.
class SkillFilterBar extends StatelessWidget {
  const SkillFilterBar({super.key, required this.selected, required this.onChanged});

  final Skill? selected;
  final ValueChanged<Skill?> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, bool isSelected, VoidCallback onTap, {IconData? icon, Color? color}) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FilterChip(
            label: Text(label),
            avatar: icon == null ? null : Icon(icon, size: 18, color: isSelected ? null : color),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) => onTap(),
          ),
        );

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          chip('All skills', selected == null, () => onChanged(null)),
          for (final s in Skill.values)
            chip(s.label, selected == s, () => onChanged(selected == s ? null : s), icon: s.icon, color: s.color),
        ],
      ),
    );
  }
}
