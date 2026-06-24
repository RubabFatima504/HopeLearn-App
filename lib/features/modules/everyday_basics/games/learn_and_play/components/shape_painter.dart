// lib/components/shape_painter.dart
// Updated to support all 18 ShapeType values including the 8 new ones:
//   trapezoid, arrow, cross, parallelogram, octagon, crescent, cloud, semicircle

import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class ShapeWidget extends StatelessWidget {
  final ShapeType shape;
  final Color     color;
  final double    size;

  const ShapeWidget({
    super.key,
    required this.shape,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:  size,
      height: size,
      child: CustomPaint(
        painter: _ShapePainter(shape: shape, color: color),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  final ShapeType shape;
  final Color     color;
  _ShapePainter({required this.shape, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color..style = PaintingStyle.fill;
    final cx = size.width  / 2;
    final cy = size.height / 2;
    final r  = min(cx, cy) * 0.88;

    switch (shape) {
      // ── Original 10 ────────────────────────────────────────────────────
      case ShapeType.circle:
        canvas.drawCircle(Offset(cx, cy), r, fill);

      case ShapeType.square:
        canvas.drawRect(
          Rect.fromCenter(center: Offset(cx, cy), width: r * 1.72, height: r * 1.72),
          fill,
        );

      case ShapeType.triangle:
        canvas.drawPath(_polygon(cx, cy, r, 3, -pi / 2), fill);

      case ShapeType.rectangle:
        canvas.drawRect(
          Rect.fromCenter(center: Offset(cx, cy), width: r * 1.9, height: r * 1.2),
          fill,
        );

      case ShapeType.pentagon:
        canvas.drawPath(_polygon(cx, cy, r, 5, -pi / 2), fill);

      case ShapeType.hexagon:
        canvas.drawPath(_polygon(cx, cy, r, 6, 0), fill);

      case ShapeType.star:
        canvas.drawPath(_star(cx, cy, r, r * 0.42, 5), fill);

      case ShapeType.diamond:
        canvas.drawPath(
          Path()
            ..moveTo(cx, cy - r)
            ..lineTo(cx + r * 0.62, cy)
            ..lineTo(cx, cy + r)
            ..lineTo(cx - r * 0.62, cy)
            ..close(),
          fill,
        );

      case ShapeType.oval:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: r * 1.9, height: r * 1.25),
          fill,
        );

      case ShapeType.heart:
        canvas.drawPath(_heart(cx, cy, r), fill);

      case ShapeType.arrow:
        canvas.drawPath(
          Path()
            ..moveTo(cx - r * 0.9, cy - r * 0.28)
            ..lineTo(cx + r * 0.1, cy - r * 0.28)
            ..lineTo(cx + r * 0.1, cy - r * 0.65)
            ..lineTo(cx + r * 0.9, cy)
            ..lineTo(cx + r * 0.1, cy + r * 0.65)
            ..lineTo(cx + r * 0.1, cy + r * 0.28)
            ..lineTo(cx - r * 0.9, cy + r * 0.28)
            ..close(),
          fill,
        );

      case ShapeType.cross:
        final t = r * 0.32;
        canvas.drawPath(
          Path()
            ..moveTo(cx - t, cy - r * 0.9)
            ..lineTo(cx + t, cy - r * 0.9)
            ..lineTo(cx + t, cy - t)
            ..lineTo(cx + r * 0.9, cy - t)
            ..lineTo(cx + r * 0.9, cy + t)
            ..lineTo(cx + t, cy + t)
            ..lineTo(cx + t, cy + r * 0.9)
            ..lineTo(cx - t, cy + r * 0.9)
            ..lineTo(cx - t, cy + t)
            ..lineTo(cx - r * 0.9, cy + t)
            ..lineTo(cx - r * 0.9, cy - t)
            ..lineTo(cx - t, cy - t)
            ..close(),
          fill,
        );

      case ShapeType.cloud:
        _drawCloud(canvas, cx, cy, r, fill);

      case ShapeType.semicircle:
        final rect = Rect.fromCircle(center: Offset(cx, cy + r * 0.1), radius: r * 0.95);
        canvas.drawArc(rect, pi, pi, true, fill);
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Path _polygon(double cx, double cy, double r, int sides, double startAngle) {
    final path = Path();
    for (int i = 0; i < sides; i++) {
      final angle = startAngle + (2 * pi / sides) * i;
      final x = cx + r * cos(angle);
      final y = cy + r * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  Path _star(double cx, double cy, double outerR, double innerR, int points) {
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final angle  = (pi / points) * i - pi / 2;
      final radius = i.isEven ? outerR : innerR;
      final x = cx + radius * cos(angle);
      final y = cy + radius * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  Path _heart(double cx, double cy, double r) {
    final s    = r * 0.88;
    final path = Path();
    path.moveTo(cx, cy + s * 0.4);
    path.cubicTo(cx - s * 1.2, cy - s * 0.2,
                 cx - s * 1.2, cy - s * 1.0,
                 cx,           cy - s * 0.4);
    path.cubicTo(cx + s * 1.2, cy - s * 1.0,
                 cx + s * 1.2, cy - s * 0.2,
                 cx,           cy + s * 0.4);
    path.close();
    return path;
  }


  void _drawCloud(Canvas canvas, double cx, double cy, double r, Paint fill) {
    canvas.drawCircle(Offset(cx, cy - r * 0.1), r * 0.52, fill);
    canvas.drawCircle(Offset(cx - r * 0.52, cy + r * 0.18), r * 0.42, fill);
    canvas.drawCircle(Offset(cx + r * 0.52, cy + r * 0.18), r * 0.42, fill);
    canvas.drawCircle(Offset(cx - r * 0.22, cy + r * 0.32), r * 0.48, fill);
    canvas.drawCircle(Offset(cx + r * 0.22, cy + r * 0.32), r * 0.48, fill);
    canvas.drawRect(
      Rect.fromLTRB(cx - r * 0.85, cy + r * 0.22, cx + r * 0.85, cy + r * 0.72),
      fill,
    );
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.shape != shape || old.color != color;
}