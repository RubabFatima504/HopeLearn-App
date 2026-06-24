// lib/components/wave_painter.dart
//
// Step 2 — Yellow background + wave texture.
// WavePainter draws the animated diagonal ripple/stripe texture
// seen in the reference video. Used as a CustomPaint base on every screen.
//
// Usage:
//   AnimatedBuilder(
//     animation: _animCtrl,
//     builder: (_, __) => CustomPaint(
//       painter: WavePainter(
//         progress: _animCtrl.value,
//         baseColor: AppColors.bgYellow,
//         lightStripe: AppColors.bgYellowLight,
//         darkStripe:  AppColors.bgYellowDark,
//       ),
//       size: Size.infinite,
//     ),
//   )

import 'dart:math';
import 'package:flutter/material.dart';

class WavePainter extends CustomPainter {
  final double progress;        // 0.0 → 1.0, drives stripe scroll
  final Color  baseColor;
  final Color  lightStripe;
  final Color  darkStripe;
  final double stripeSpacing;   // pixels between stripe centres
  final double stripeSpeed;     // px per full animation cycle

  const WavePainter({
    required this.progress,
    required this.baseColor,
    required this.lightStripe,
    required this.darkStripe,
    this.stripeSpacing = 72.0,
    this.stripeSpeed   = 72.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ── Solid base fill ──────────────────────────────────────────────────────
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = baseColor,
    );

    final offset     = progress * stripeSpeed;
    final diagLength = size.width + size.height;
    final count      = (diagLength / stripeSpacing).ceil() + 3;

    // ── Wide light stripes ───────────────────────────────────────────────────
    final lightPaint = Paint()
      ..color      = lightStripe.withOpacity(0.32)
      ..style      = PaintingStyle.stroke
      ..strokeWidth = 26;

    for (int i = -2; i < count; i++) {
      final x = i * stripeSpacing + offset - size.height;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        lightPaint,
      );
    }

    // ── Narrower dark stripes (offset by half spacing) ───────────────────────
    final darkPaint = Paint()
      ..color       = darkStripe.withOpacity(0.14)
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 14;

    for (int i = -2; i < count; i++) {
      final x = i * stripeSpacing + offset + stripeSpacing / 2 - size.height;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        darkPaint,
      );
    }

    // ── Subtle sine-wave ripple overlay ─────────────────────────────────────
    // Draws a few translucent wave curves across the canvas for the
    // "water ripple" texture visible in the reference video.
    final wavePaint = Paint()
      ..color       = Colors.white.withOpacity(0.06)
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 40
      ..strokeCap   = StrokeCap.round;

    const waveCount  = 5;
    const waveHeight = 28.0;
    final waveStep   = size.height / waveCount;

    for (int w = 0; w < waveCount; w++) {
      final baseY = w * waveStep + waveStep / 2;
      final path  = Path();
      path.moveTo(0, baseY);

      const segments = 6;
      final segW = size.width / segments;
      for (int s = 0; s < segments; s++) {
        final cp1x = s * segW + segW / 2;
        final cp1y = baseY +
            sin((s + progress * 2) * pi) * waveHeight;
        final endX = (s + 1) * segW;
        path.quadraticBezierTo(cp1x, cp1y, endX, baseY);
      }
      canvas.drawPath(path, wavePaint);
    }
  }

  @override
  bool shouldRepaint(WavePainter old) =>
      old.progress != progress ||
      old.baseColor != baseColor;
}

// ─────────────────────────────────────────────────────────────────────────────
// AnimatedWaveBackground — drop-in widget that self-animates.
// Wrap your screen content with this instead of a plain Container.
// ─────────────────────────────────────────────────────────────────────────────
class AnimatedWaveBackground extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Color lightStripe;
  final Color darkStripe;
  final Duration cycleDuration;

  const AnimatedWaveBackground({
    super.key,
    required this.child,
    required this.baseColor,
    required this.lightStripe,
    required this.darkStripe,
    this.cycleDuration = const Duration(seconds: 5),
  });

  @override
  State<AnimatedWaveBackground> createState() =>
      _AnimatedWaveBackgroundState();
}

class _AnimatedWaveBackgroundState extends State<AnimatedWaveBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: widget.cycleDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        painter: WavePainter(
          progress:    _ctrl.value,
          baseColor:   widget.baseColor,
          lightStripe: widget.lightStripe,
          darkStripe:  widget.darkStripe,
        ),
        child: widget.child,
      ),
    );
  }
}
