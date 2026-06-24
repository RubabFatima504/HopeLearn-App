// lib/components/balloon_layer.dart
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
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  final List<_B> _balloons = [];
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: AppDurations.balloon)
      ..forward();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    for (int i = 0; i < 20; i++) {
      _balloons.add(_B(
        x:     _rng.nextDouble(),
        delay: _rng.nextDouble() * 0.5,
        size:  _rng.nextDouble() * 22 + 26,
        color: AppColors.balloons[_rng.nextInt(AppColors.balloons.length)],
        sway:  _rng.nextDouble() * 2 * pi,
      ));
    }
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.of(context).size;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          painter: _BalloonPainter(
              balloons: _balloons, t: _c.value, w: sz.width, h: sz.height),
          size: sz,
        ),
      ),
    );
  }
}

class _B {
  final double x, delay, size, sway;
  final Color  color;
  _B({required this.x, required this.delay, required this.size,
      required this.color, required this.sway});
}

class _BalloonPainter extends CustomPainter {
  final List<_B> balloons;
  final double   t, w, h;
  const _BalloonPainter(
      {required this.balloons, required this.t, required this.w, required this.h});

  @override
  void paint(Canvas canvas, Size size) {
    final body  = Paint()..style = PaintingStyle.fill;
    final shine = Paint()..style = PaintingStyle.fill;
    final str   = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2;

    for (final b in balloons) {
      final eff = ((t - b.delay) / (1.0 - b.delay)).clamp(0.0, 1.0);
      if (eff <= 0) continue;
      final op = (1.0 - (eff - 0.7).clamp(0.0, 0.3) / 0.3).clamp(0.0, 1.0);
      final cx = b.x * w + sin(b.sway + eff * 3 * pi) * 18;
      final cy = h + 60 - eff * (h + 120);
      final r  = b.size;
      body.color = b.color.withOpacity(op);
      canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: r*1.8, height: r*2.2), body);
      shine.color = Colors.white.withOpacity(op * 0.38);
      canvas.drawOval(
          Rect.fromCenter(center: Offset(cx - r*0.3, cy - r*0.5),
              width: r*0.55, height: r*0.38), shine);
      str.color = b.color.withOpacity(op * 0.6);
      final path = Path()
        ..moveTo(cx, cy + r * 1.1)
        ..quadraticBezierTo(cx + 9, cy + r * 1.8, cx - 5, cy + r * 2.4)
        ..quadraticBezierTo(cx + 7, cy + r * 3.0, cx, cy + r * 3.4);
      canvas.drawPath(path, str);
    }
  }

  @override
  bool shouldRepaint(_BalloonPainter o) => o.t != t;
}
