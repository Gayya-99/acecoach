import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Screen-size breakpoints (Material 3 window size classes).
class Breakpoints {
  Breakpoints._();

  static const double medium = 600; // large phones in landscape, small tablets
  static const double expanded = 840; // tablets, desktop browsers

  static bool isExpanded(BuildContext context) => MediaQuery.sizeOf(context).width >= expanded;
}

/// Keeps content at a readable width on tablets and in a desktop browser,
/// centred at the top, while phones use the full width.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 720});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: math.min(maxWidth, constraints.maxWidth),
          height: constraints.maxHeight,
          child: child,
        ),
      ),
    );
  }
}
