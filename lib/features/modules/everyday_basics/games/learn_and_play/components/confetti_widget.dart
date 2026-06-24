// lib/components/confetti_widget.dart
//
// Change 3 (confetti toward star bar):
// Added [target] Offset. When provided, particles have TWO phases:
//   Phase 1 (t: 0→0.5) — burst outward from [center] (same as before)
//   Phase 2 (t: 0.5→1) — particles converge/drift toward [target] (star bar)
// This matches the reference video where confetti trails fly into the stars.

import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class ConfettiBurst extends StatefulWidget {
  final Offset       center;   // where burst starts (tapped option position)
  final Offset?      target;   // where particles travel to (star bar position)
  final VoidCallback onDone;

  const ConfettiBurst({
    super.key,
    required this.center,
    required this.onDone,
    this.target,               // optional — if null, pure radial burst
  });

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  final List<_Dot> _dots = [];
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    // Longer duration so we see the travel-to-star phase
    _c = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1100))
      ..forward();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });

    for (int i = 0; i < 44; i++) {
      final angle = _rng.nextDouble() * 2 * pi;
      final speed = _rng.nextDouble() * 260 + 80;
      final isStar = i % 4 == 0;
      _dots.add(_Dot(
        x: widget.center.dx, y: widget.center.dy,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        size:  _rng.nextDouble() * 8 + 4,
        color: AppColors.confetti[_rng.nextInt(AppColors.confetti.length)],
        isStar: isStar,
        // Each dot gets a slightly different delay before converging
        convergeDelay: 0.35 + _rng.nextDouble() * 0.2,
      ));
    }
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          painter: _ConfettiPainter(
            dots:   _dots,
            t:      _c.value,
            target: widget.target,
          ),
          size: MediaQuery.of(context).size,
        ),
      ),
    );
  }
}

class _Dot {
  double x, y, vx, vy, size, convergeDelay;
  Color  color;
  bool   isStar;
  _Dot({
    required this.x, required this.y,
    required this.vx, required this.vy,
    required this.size, required this.color,
    required this.isStar, required this.convergeDelay,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Dot> dots;
  final double     t;
  final Offset?    target;
  const _ConfettiPainter({required this.dots, required this.t, this.target});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.fill;

    for (final d in dots) {
      // Phase 1: radial burst (t: 0 → convergeDelay)
      // Phase 2: drift toward target (t: convergeDelay → 1.0)
      double px, py, opacity;

      if (target == null || t <= d.convergeDelay) {
        // Pure burst phase
        final tLocal = (target == null)
            ? t
            : (t / d.convergeDelay).clamp(0.0, 1.0);
        px = d.x + d.vx * tLocal;
        py = d.y + d.vy * tLocal + 0.5 * 220 * tLocal * tLocal;
        opacity = (1.0 - tLocal * 0.4).clamp(0.0, 1.0);
      } else {
        // Converge phase: interpolate from burst end-position to target
        final burstX = d.x + d.vx;
        final burstY = d.y + d.vy + 0.5 * 220;
        final tConverge = ((t - d.convergeDelay) / (1.0 - d.convergeDelay))
            .clamp(0.0, 1.0);
        // Ease-in curve so they accelerate toward the star
        final ease = tConverge * tConverge;
        px = burstX + (target!.dx - burstX) * ease;
        py = burstY + (target!.dy - burstY) * ease;
        opacity = (1.0 - tConverge * 0.85).clamp(0.0, 1.0);
      }

      p.color = d.color.withOpacity(opacity);
      if (d.isStar) {
        _drawStar(canvas, Offset(px, py), d.size * 1.3, p);
      } else {
        canvas.drawCircle(Offset(px, py), d.size / 2, p);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint p) {
    const pts = 5;
    final ir   = r * 0.42;
    final path = Path();
    for (int i = 0; i < pts * 2; i++) {
      final rad = i.isEven ? r : ir;
      final a   = (i * pi / pts) - pi / 2;
      i == 0
          ? path.moveTo(c.dx + rad * cos(a), c.dy + rad * sin(a))
          : path.lineTo(c.dx + rad * cos(a), c.dy + rad * sin(a));
    }
    path.close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => o.t != t;
}