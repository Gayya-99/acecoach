import 'package:flutter/material.dart';

import '../utils/app_images.dart';
import '../utils/app_theme.dart';
import 'tennis_ball_logo.dart';

/// Background for the login and register screens: the navy-to-emerald brand
/// gradient with tennis court lines drawn on top in code (CustomPainter).
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Photo at the back, then the brand gradient over it (semi-transparent)
        // so the logo and text stay readable, then the court lines.
        Positioned.fill(
          child: Image.asset(
            AppImages.racketGrass,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            // Without the photo the brand gradient alone is shown.
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.navy.withValues(alpha: 0.92),
                  const Color(0xFF0B5D4B).withValues(alpha: 0.80),
                  AppTheme.emerald.withValues(alpha: 0.70),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _CourtLinesPainter())),
        child,
      ],
    );
  }
}

/// Brand header shown above the login and register forms.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TennisBallLogo(size: 76),
        const SizedBox(height: 14),
        const Text(
          'AceCoach',
          style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        const Text(
          'LEARN · PRACTISE · IMPROVE',
          style: TextStyle(color: AppTheme.ballYellow, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 2),
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 16),
        ),
      ],
    );
  }
}

class _CourtLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // A tennis court seen from above, scaled to the screen.
    final w = size.width * 0.86;
    final h = size.height * 0.9;
    final left = (size.width - w) / 2;
    final top = (size.height - h) / 2;
    final court = Rect.fromLTWH(left, top, w, h);
    final singlesInset = w * 0.125;
    final serviceDepth = h * 0.27;
    final midY = court.center.dy;

    canvas.drawRect(court, line); // doubles outline
    canvas.drawLine(Offset(left + singlesInset, top), Offset(left + singlesInset, top + h), line);
    canvas.drawLine(Offset(left + w - singlesInset, top), Offset(left + w - singlesInset, top + h), line);
    canvas.drawLine(Offset(left + singlesInset, midY - serviceDepth),
        Offset(left + w - singlesInset, midY - serviceDepth), line); // service lines
    canvas.drawLine(Offset(left + singlesInset, midY + serviceDepth),
        Offset(left + w - singlesInset, midY + serviceDepth), line);
    canvas.drawLine(Offset(court.center.dx, midY - serviceDepth), Offset(court.center.dx, midY + serviceDepth), line);
    canvas.drawLine(Offset(left - 12, midY), Offset(left + w + 12, midY), line..strokeWidth = 3); // net
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
