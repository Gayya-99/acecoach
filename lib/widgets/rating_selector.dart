import 'package:flutter/material.dart';

import 'tennis_ball_logo.dart';

/// CUSTOM COMPONENT: a 1–5 rating shown as tennis balls instead of stars.
/// Tap a ball to choose the rating; the label underneath explains it.
/// With [onChanged] null it is read-only (used in the practice log list).
class RatingSelector extends StatelessWidget {
  const RatingSelector({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 36,
    this.showLabel = true,
  });

  final int value; // 0 = not chosen yet
  final ValueChanged<int>? onChanged;
  final double size;
  final bool showLabel;

  static const labels = ['Tough day', 'Below average', 'Okay', 'Good', 'Great session'];

  @override
  Widget build(BuildContext context) {
    final readOnly = onChanged == null;
    final balls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Semantics(
            button: !readOnly,
            selected: i <= value,
            label: '$i of 5',
            child: GestureDetector(
              onTap: readOnly ? null : () => onChanged!(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.all(readOnly ? 1 : 4),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: i <= value ? 1 : 0.22,
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 150),
                    scale: (!readOnly && i == value) ? 1.15 : 1,
                    child: TennisBallLogo(size: size),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (!showLabel) return balls;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        balls,
        const SizedBox(height: 6),
        Text(
          value == 0 ? 'Tap a ball to rate your session' : labels[value - 1],
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ],
    );
  }
}
