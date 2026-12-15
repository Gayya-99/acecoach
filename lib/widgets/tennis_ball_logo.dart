import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/app_images.dart';
import '../utils/app_theme.dart';

/// CUSTOM COMPONENT: the AceCoach logo, a tennis ball. It shows the bundled
/// photo (assets/images/tennis_ball.png), can spin while something is
/// loading, and falls back to a ball drawn in code (CustomPainter) if the
/// image cannot be loaded. Also used for the 1–5 ball rating.
class TennisBallLogo extends StatefulWidget {
  const TennisBallLogo({super.key, this.size = 72, this.spinning = false});

  final double size;
  final bool spinning;

  @override
  State<TennisBallLogo> createState() => _TennisBallLogoState();
}

class _TennisBallLogoState extends State<TennisBallLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _spin =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (widget.spinning) _spin.repeat();
  }

  @override
  void didUpdateWidget(TennisBallLogo old) {
    super.didUpdateWidget(old);
    if (widget.spinning && !_spin.isAnimating) _spin.repeat();
    if (!widget.spinning && _spin.isAnimating) _spin.stop();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'AceCoach logo',
      child: RotationTransition(
        turns: _spin,
        child: Image.asset(
          AppImages.tennisBall,
          width: widget.size,
          height: widget.size,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) =>
              CustomPaint(size: Size.square(widget.size), painter: _TennisBallPainter()),
        ),
      ),
    );
  }
}

class _TennisBallPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final ball = Rect.fromCircle(center: center, radius: r);

    // Felt: yellow-green with a soft highlight at the top left.
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.4),
          radius: 1.0,
          colors: [Color(0xFFE6F57A), AppTheme.ballYellow, Color(0xFF9DB82A)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(ball),
    );

    // Seams: two white curves, clipped to the ball.
    canvas.save();
    canvas.clipPath(Path()..addOval(ball));
    final seam = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.12
      ..strokeCap = StrokeCap.round;
    final offset = r * 1.32;
    canvas.drawArc(Rect.fromCircle(center: Offset(r - offset, r), radius: r * 0.95),
        -math.pi / 2.4, math.pi / 1.2, false, seam);
    canvas.drawArc(Rect.fromCircle(center: Offset(r + offset, r), radius: r * 0.95),
        math.pi - math.pi / 2.4, math.pi / 1.2, false, seam);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
