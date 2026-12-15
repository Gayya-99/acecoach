import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/skill.dart';

/// CUSTOM COMPONENT: a radar (spider) chart of practice minutes per skill,
/// drawn with CustomPainter. A balanced player gets an even shape; a gap in
/// the shape shows which skill needs more practice. It animates in.
class SkillRadarChart extends StatelessWidget {
  const SkillRadarChart({super.key, required this.minutes, this.size = 240});

  final Map<Skill, int> minutes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelMedium!;
    final maxValue = math.max(30, minutes.values.fold<int>(0, math.max)).toDouble();

    return Semantics(
      label: 'Practice minutes per skill: '
          '${Skill.values.map((s) => '${s.label} ${minutes[s] ?? 0}').join(', ')}',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => CustomPaint(
          size: Size.square(size),
          painter: _RadarPainter(
            values: [for (final s in Skill.values) (minutes[s] ?? 0) / maxValue * t],
            labels: [for (final s in Skill.values) s.label],
            colors: [for (final s in Skill.values) s.color],
            grid: scheme.outlineVariant,
            fill: scheme.primary,
            labelStyle: labelStyle.copyWith(color: scheme.onSurface),
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.values,
    required this.labels,
    required this.colors,
    required this.grid,
    required this.fill,
    required this.labelStyle,
  });

  final List<double> values; // 0..1 for each skill
  final List<String> labels;
  final List<Color> colors;
  final Color grid;
  final Color fill;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 30; // room for labels
    final n = values.length;
    Offset point(int i, double r) {
      final angle = -math.pi / 2 + 2 * math.pi * i / n; // first skill at the top
      return center + Offset(math.cos(angle), math.sin(angle)) * r;
    }

    // Grid: three rings and one spoke per skill.
    final gridPaint = Paint()
      ..color = grid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final f in [1 / 3, 2 / 3, 1.0]) {
      final ring = Path()..addPolygon([for (var i = 0; i < n; i++) point(i, radius * f)], true);
      canvas.drawPath(ring, gridPaint);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, point(i, radius), gridPaint);
    }

    // Data shape.
    final shape = Path()
      ..addPolygon([for (var i = 0; i < n; i++) point(i, radius * values[i].clamp(0.04, 1.0))], true);
    canvas.drawPath(shape, Paint()..color = fill.withValues(alpha: 0.22));
    canvas.drawPath(
      shape,
      Paint()
        ..color = fill
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );

    // Dots in each skill's colour, then the labels outside the grid.
    for (var i = 0; i < n; i++) {
      canvas.drawCircle(point(i, radius * values[i].clamp(0.04, 1.0)), 4.5, Paint()..color = colors[i]);
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final p = point(i, radius + 16);
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) => old.values != values || old.fill != fill || old.grid != grid;
}
