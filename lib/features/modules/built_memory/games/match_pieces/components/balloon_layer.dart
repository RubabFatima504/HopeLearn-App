// lib/components/balloon_layer.dart
//
// Coloured balloons float upward when a level is completed.
// Matches the balloon celebration in reference video frame_055.
// Used as an overlay on top of the game screen.

import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class BalloonLayer extends StatefulWidget {
  final VoidCallback onDone;

  const BalloonLayer({super.key, required this.onDone});

  @override
  State<BalloonLayer> createState() => _BalloonLayerState();
}

class _BalloonLayerState extends State<BalloonLayer>
    with TickerProviderStateMixin {
  late final AnimationController _ctrl;
  final List<_BalloonData>       _balloons = [];
  final Random                   _rng      = Random();

  static const int _count = 20;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync:    this,
      duration: AppDurations.balloonRise,
    )..forward();

    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });

    // Spawn balloons staggered across screen width
    for (int i = 0; i < _count; i++) {
      _balloons.add(_BalloonData(
        x:     _rng.nextDouble(),        // 0–1 fraction of screen width
        delay:  _rng.nextDouble() * 0.5, // stagger start (0–0.5 of anim)
        size:   _rng.nextDouble() * 22 + 26,
        color:  AppColors.balloons[_rng.nextInt(AppColors.balloons.length)],
        sway:   _rng.nextDouble() * 2 * pi,
        speed:  _rng.nextDouble() * 0.4 + 0.8, // relative rise speed
      ));
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          return CustomPaint(
            painter: _BalloonPainter(
              balloons:  _balloons,
              progress:  _ctrl.value,
              screenW:   size.width,
              screenH:   size.height,
            ),
            size: size,
          );
        },
      ),
    );
  }
}

class _BalloonData {
  final double x;
  final double delay;
  final double size;
  final Color  color;
  final double sway;
  final double speed;
  _BalloonData({
    required this.x,
    required this.delay,
    required this.size,
    required this.color,
    required this.sway,
    required this.speed,
  });
}

class _BalloonPainter extends CustomPainter {
  final List<_BalloonData> balloons;
  final double             progress;
  final double             screenW;
  final double             screenH;

  const _BalloonPainter({
    required this.balloons,
    required this.progress,
    required this.screenW,
    required this.screenH,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint  = Paint()..style = PaintingStyle.fill;
    final shinePaint = Paint()..style = PaintingStyle.fill;
    final strPaint   = Paint()
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final b in balloons) {
      // Effective progress after delay
      final t = ((progress - b.delay) / (1.0 - b.delay))
          .clamp(0.0, 1.0) * b.speed;
      if (t <= 0) continue;

      final opacity = (1.0 - (t - 0.7).clamp(0.0, 0.3) / 0.3).clamp(0.0, 1.0);
      // Balloon centre
      final cx = b.x * screenW + sin(b.sway + t * 3 * pi) * 18;
      final cy = screenH + 60 - t * (screenH + 120);
      final r  = b.size;

      // Body
      bodyPaint.color = b.color.withOpacity(opacity);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width:  r * 1.8,
          height: r * 2.2,
        ),
        bodyPaint,
      );

      // Shine
      shinePaint.color = Colors.white.withOpacity(opacity * 0.4);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx - r * 0.3, cy - r * 0.5),
          width:  r * 0.55,
          height: r * 0.38,
        ),
        shinePaint,
      );

      // String (wavy path)
      strPaint.color = b.color.withOpacity(opacity * 0.6);
      final path = Path()
        ..moveTo(cx, cy + r * 1.1)
        ..quadraticBezierTo(cx + 9, cy + r * 1.8, cx - 5, cy + r * 2.4)
        ..quadraticBezierTo(cx + 7, cy + r * 3.0, cx, cy + r * 3.4);
      canvas.drawPath(path, strPaint);
    }
  }

  @override
  bool shouldRepaint(_BalloonPainter old) => old.progress != progress;
}
