// lib/components/wave_painter.dart
// Change 1: Remove all wave/illusion background.
// AnimatedWaveBg now renders a simple solid-color Container — no animation,
// no wave stripes, no CustomPainter. The class API is kept identical so
// every screen that already uses it requires ZERO other changes.

import 'package:flutter/material.dart';

class AnimatedWaveBg extends StatelessWidget {
  final Color  base;
  final Color  light;   // kept in signature for API compatibility, unused
  final Color  dark;    // kept in signature for API compatibility, unused
  final Widget child;

  const AnimatedWaveBg({
    super.key,
    required this.base,
    required this.light,
    required this.dark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Plain solid color — no waves, no illusion
    return Container(
      color: base,
      child: child,
    );
  }
}

// ── Legacy alias used by the match-pieces game ────────────────────────────────
// If any screen still imports AnimatedWaveBackground, this keeps it compiling.
class AnimatedWaveBackground extends StatelessWidget {
  final Color  baseColor;
  final Color  lightStripe;
  final Color  darkStripe;
  final Widget child;

  const AnimatedWaveBackground({
    super.key,
    required this.baseColor,
    required this.lightStripe,
    required this.darkStripe,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(color: baseColor, child: child);
  }
}