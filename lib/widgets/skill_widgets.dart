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
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action, this.image});

  final IconData icon;
  final String? image; // optional photo shown instead of the icon
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (image != null)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.asset(
                  image!,
                  fit: BoxFit.cover,
                  semanticLabel: title,
                  // If the photo cannot be loaded, show the icon instead.
                  errorBuilder: (_, __, ___) => ColoredBox(
                    color: scheme.surfaceContainer,
                    child: Icon(icon, size: 56, color: scheme.outline),
                  ),
                ),
              ),
            ),
          )
        else
          Icon(icon, size: 56, color: scheme.outline),
        if (image != null) const SizedBox(height: 8),
        const SizedBox(height: 12),
        Text(title, style: text.titleMedium, textAlign: TextAlign.center),
        if (message != null) ...[
          const SizedBox(height: 6),
          Text(message!, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant), textAlign: TextAlign.center),
        ],
        if (action != null) ...[const SizedBox(height: 16), action!],
      ],
    );
    // Inside a scrolling list the height is unbounded, so no inner scroll
    // view is used there; on its own it scrolls if the screen is short.
    return LayoutBuilder(
      builder: (context, c) => c.hasBoundedHeight
          ? Center(child: SingleChildScrollView(padding: const EdgeInsets.all(32), child: content))
          : Padding(padding: const EdgeInsets.all(32), child: content),
    );
  }
}

/// CUSTOM COMPONENT: one-line skill picker. "All" plus the five skills are
/// shown as equal-width tiles (icon + short label) that always fit the screen
/// width, so nothing is cut off on small phones. The selected tile is filled
/// with the skill's colour.
class SkillSelector extends StatelessWidget {
  const SkillSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.includeAll = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final Skill? selected; // null = "All"
  final ValueChanged<Skill?> onChanged;
  final bool includeAll;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (includeAll)
            _SkillTile(
              label: 'All',
              icon: Icons.apps_rounded,
              color: primary,
              selected: selected == null,
              onTap: () => onChanged(null),
            ),
          for (final s in Skill.values)
            _SkillTile(
              label: s.label,
              icon: s.icon,
              color: s.color,
              selected: selected == s,
              // Tapping the selected skill again goes back to "All".
              onTap: () => onChanged(includeAll && selected == s ? null : s),
            ),
        ],
      ),
    );
  }
}

class _SkillTile extends StatelessWidget {
  const _SkillTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          child: Material(
            color: selected ? color : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: selected ? color : scheme.outlineVariant),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 22, color: selected ? Colors.white : color),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: selected ? Colors.white : scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// CUSTOM COMPONENT: a one-line row of equal-width options (for example
/// "Week · Month · All"). Labels shrink to fit, so the row never overflows.
class OptionBar<T> extends StatelessWidget {
  const OptionBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final List<(T, String)> options;
  final T? selected;
  final ValueChanged<T> onChanged;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  for (final (value, label) in options)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: value == selected,
                        child: GestureDetector(
                          onTap: () => onChanged(value),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: value == selected ? scheme.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: value == selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}
