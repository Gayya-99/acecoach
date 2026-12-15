import 'dart:math' as math;

import 'package:flutter/material.dart';

/// CUSTOM COMPONENT: this week's practice minutes as seven bars (Mon–Sun).
/// Today's bar is highlighted; days still to come are faded.
class WeekBars extends StatelessWidget {
  const WeekBars({super.key, required this.minutes, required this.todayIndex, this.height = 120});

  final List<int> minutes; // 7 values, Monday first
  final int todayIndex; // 0 = Monday
  final double height;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final maxValue = math.max(30, minutes.fold<int>(0, math.max));

    return Semantics(
      label: 'Minutes this week: ${minutes.join(', ')}',
      child: SizedBox(
        height: height + 40,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (minutes[i] > 0)
                      FittedBox(child: Text('${minutes[i]}', style: text.labelSmall)),
                    const SizedBox(height: 2),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: minutes[i] / maxValue),
                      duration: Duration(milliseconds: 400 + i * 60),
                      curve: Curves.easeOutCubic,
                      builder: (context, f, _) => Container(
                        height: math.max(4, height * f),
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: i == todayIndex
                              ? scheme.primary
                              : i > todayIndex
                                  ? scheme.surfaceContainerHighest
                                  : scheme.primary.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _days[i],
                      style: text.labelMedium?.copyWith(
                        fontWeight: i == todayIndex ? FontWeight.w700 : FontWeight.w400,
                        color: i == todayIndex ? scheme.primary : scheme.onSurfaceVariant,
                      ),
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
