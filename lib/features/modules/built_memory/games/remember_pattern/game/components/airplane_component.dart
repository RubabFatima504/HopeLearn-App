import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../models/shape_model.dart';
import '../shape_memory_game.dart';

/// The airplane that flies from left to right pulling a banner with the shape pattern.
///
/// Layout (left → right):
///   [ BANNER with shape PNGs ]---rope---[ AIRPLANE PNG ]
class AirplaneComponent extends PositionComponent
    with HasGameReference<ShapeMemoryGame> {
  final List<ShapeModel> pattern;
  final VoidCallback onExit;
  final double speed;

  late ui.Image _airplaneImg;
  late Map<String, ui.Image> _shapeImgs;

  static const double _shapeSize = 64.0;
  static const double _shapeSpacing = 18.0;
  static const double _bannerPadX = 22.0;
  static const double _bannerPadY = 14.0;
  static const double _bannerRadius = 12.0;
  static const double _ropeLen = 28.0;
  static const double _planeW = 190.0;
  static const double _planeH = 110.0;

  bool _hasExited = false;

  AirplaneComponent({
    required this.pattern,
    required this.onExit,
    required this.speed,
  });

  double get _bannerInnerW =>
      pattern.length * _shapeSize + (pattern.length - 1) * _shapeSpacing;
  double get _bannerW => _bannerInnerW + _bannerPadX * 2;
  double get _bannerH => _shapeSize + _bannerPadY * 2;
  double get _totalW => _bannerW + _ropeLen + _planeW;
  double get _totalH => _planeH.clamp(_bannerH, double.infinity);

  @override
  Future<void> onLoad() async {
    _airplaneImg = game.airplaneImage;
    _shapeImgs = game.shapeImages;
    size = Vector2(_totalW, _totalH);
    position = Vector2(-_totalW - 40, game.size.y * 0.10);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x += speed * dt;
    if (!_hasExited && position.x > game.size.x + 60) {
      _hasExited = true;
      onExit();
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    _drawBanner(canvas);
    _drawRope(canvas);
    _drawAirplane(canvas);
  }

  void _drawBanner(Canvas canvas) {
    final bw = _bannerW;
    final bh = _bannerH;
    final top = (_totalH - bh) / 2;

    // Drop shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(3, top + 5, bw, bh),
        const Radius.circular(_bannerRadius),
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // White background
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, top, bw, bh),
        const Radius.circular(_bannerRadius),
      ),
      Paint()..color = Colors.white,
    );

    // Thin border
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, top, bw, bh),
        const Radius.circular(_bannerRadius),
      ),
      Paint()
        ..color = Colors.grey.shade300
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    _drawFlagWave(canvas, top, bh);

    // Draw each shape PNG
    for (int i = 0; i < pattern.length; i++) {
      final img = _shapeImgs[pattern[i].assetName];
      if (img == null) continue;
      final shapeLeft = _bannerPadX + i * (_shapeSize + _shapeSpacing);
      final shapeTop = top + _bannerPadY;
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        Rect.fromLTWH(shapeLeft, shapeTop, _shapeSize, _shapeSize),
        Paint()..filterQuality = FilterQuality.high,
      );
    }
  }

  void _drawFlagWave(Canvas canvas, double top, double bh) {
    const waves = 4;
    final step = bh / waves;
    final path = Path()..moveTo(0, top);
    for (int i = 0; i < waves; i++) {
      path.quadraticBezierTo(
        -7,
        top + step * i + step * 0.5,
        0,
        top + step * (i + 1),
      );
    }
    path.lineTo(0, top);
    path.close();
    canvas.drawPath(path, Paint()..color = Colors.grey.shade200);
  }

  void _drawRope(Canvas canvas) {
    final midY = _totalH / 2;
    canvas.drawLine(
      Offset(_bannerW, midY),
      Offset(_bannerW + _ropeLen, midY),
      Paint()
        ..color = const Color(0xFF6D4C41)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawAirplane(Canvas canvas) {
    final ox = _bannerW + _ropeLen;
    canvas.drawImageRect(
      _airplaneImg,
      Rect.fromLTWH(
        0,
        0,
        _airplaneImg.width.toDouble(),
        _airplaneImg.height.toDouble(),
      ),
      Rect.fromLTWH(ox, (_totalH - _planeH) / 2, _planeW, _planeH),
      Paint()..filterQuality = FilterQuality.high,
    );
  }
}
