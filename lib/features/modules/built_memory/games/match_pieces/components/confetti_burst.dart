// lib/components/confetti_burst.dart
//
// Step 7 — Correct answer animation:
//   1. Two matched card images "fly together" toward the screen center
//   2. Confetti dots + small white stars burst outward from impact point
//
// Usage — overlay on top of GameScreen Stack:
//   ConfettiBurstOverlay(
//     emojiA: '🍎',
//     emojiB: '🍎',
//     posA: Offset(x1, y1),   // centre of first matched card in screen coords
//     posB: Offset(x2, y2),   // centre of second matched card
//     onDone: () { ... },
//   )

import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ConfettiBurstOverlay
// ─────────────────────────────────────────────────────────────────────────────
class ConfettiBurstOverlay extends StatefulWidget {
  final String   emojiA;
  final String   emojiB;
  final Offset   posA;       // start position of first emoji in screen coords
  final Offset   posB;       // start position of second emoji
  final VoidCallback onDone;

  const ConfettiBurstOverlay({
    super.key,
    required this.emojiA,
    required this.emojiB,
    required this.posA,
    required this.posB,
    required this.onDone,
  });

  @override
  State<ConfettiBurstOverlay> createState() =>
      _ConfettiBurstOverlayState();
}

class _ConfettiBurstOverlayState extends State<ConfettiBurstOverlay>
    with TickerProviderStateMixin {

  // Fly-together animation (Step 7a)
  late final AnimationController _flyCtrl;
  late final Animation<double>   _scaleAnim;

  // Confetti / particle animation (Step 7b)
  late final AnimationController _confettiCtrl;
  final List<_Particle>          _particles = [];
  final Random                   _rng       = Random();

  bool _burstStarted = false;

  @override
  void initState() {
    super.initState();

    // ── Fly-together: both emoji move toward screen center ─────────────────
    _flyCtrl = AnimationController(
      vsync:    this,
      duration: AppDurations.flyTogether,
    );

    // We compute the final render target in build() since we need context size,
    // but we set up the controller here and start it.
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 0.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _flyCtrl, curve: Curves.easeInOut));

    // ── Confetti particles ─────────────────────────────────────────────────
    _confettiCtrl = AnimationController(
      vsync:    this,
      duration: AppDurations.confettiLife,
    );

    // Listen: when fly animation completes, trigger burst then call onDone
    _flyCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _triggerBurst();
      }
    });

    _confettiCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onDone();
      }
    });

    // Start flying immediately
    _flyCtrl.forward();
  }

  void _triggerBurst() {
    if (_burstStarted) return;
    _burstStarted = true;

    final colors  = AppColors.confetti;
    final centerX = (widget.posA.dx + widget.posB.dx) / 2;
    final centerY = (widget.posA.dy + widget.posB.dy) / 2;

    for (int i = 0; i < 34; i++) {
      final angle = _rng.nextDouble() * 2 * pi;
      final speed = _rng.nextDouble() * 320 + 120;
      final isStar = i % 4 == 0;   // every 4th particle is a white star shape
      _particles.add(_Particle(
        x:      centerX,
        y:      centerY,
        vx:     cos(angle) * speed,
        vy:     sin(angle) * speed,
        color:  isStar
            ? Colors.white
            : colors[_rng.nextInt(colors.length)],
        size:   _rng.nextDouble() * 7 + 4,
        isStar: isStar,
      ));
    }

    setState(() {});
    _confettiCtrl.forward();
  }

  @override
  void dispose() {
    _flyCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size   = MediaQuery.of(context).size;
    final center = Offset(size.width / 2, size.height / 2);

    // Compute animated emoji positions (lerp from start → center)
    final tFly = CurvedAnimation(
      parent: _flyCtrl,
      curve:  Curves.easeInBack,
    );

    return IgnorePointer(
      child: Stack(
        children: [
          // ── Confetti particles ────────────────────────────────────────────
          if (_burstStarted)
            AnimatedBuilder(
              animation: _confettiCtrl,
              builder: (_, __) {
                final t = _confettiCtrl.value;
                return CustomPaint(
                  painter: _ConfettiPainter(
                    particles: _particles,
                    progress:  t,
                  ),
                  size: size,
                );
              },
            ),

          // ── Flying emoji A ────────────────────────────────────────────────
          AnimatedBuilder(
            animation: _flyCtrl,
            builder: (_, __) {
              if (_flyCtrl.isCompleted) return const SizedBox();
              final pos = Offset.lerp(widget.posA, center, tFly.value)!;
              return _FloatingEmoji(
                emoji:    widget.emojiA,
                position: pos,
                scale:    _scaleAnim.value,
              );
            },
          ),

          // ── Flying emoji B ────────────────────────────────────────────────
          AnimatedBuilder(
            animation: _flyCtrl,
            builder: (_, __) {
              if (_flyCtrl.isCompleted) return const SizedBox();
              final pos = Offset.lerp(widget.posB, center, tFly.value)!;
              return _FloatingEmoji(
                emoji:    widget.emojiB,
                position: pos,
                scale:    _scaleAnim.value,
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Floating emoji that moves with the fly animation
// ─────────────────────────────────────────────────────────────────────────────
class _FloatingEmoji extends StatelessWidget {
  final String emoji;
  final Offset position;
  final double scale;

  const _FloatingEmoji({
    required this.emoji,
    required this.position,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx - 30,
      top:  position.dy - 30,
      child: Transform.scale(
        scale: scale.clamp(0.0, 2.0),
        child: Text(emoji, style: const TextStyle(fontSize: 52)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Confetti particle data
// ─────────────────────────────────────────────────────────────────────────────
class _Particle {
  double x, y, vx, vy, size;
  Color  color;
  bool   isStar;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.isStar,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// ConfettiPainter — draws dots and small star shapes
// ─────────────────────────────────────────────────────────────────────────────
class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double          progress; // 0→1

  const _ConfettiPainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final dt    = progress;          // 0→1 as time passes
    const gravity = 280.0;          // pixels/s² downward pull

    for (final p in particles) {
      final x = p.x + p.vx * dt;
      final y = p.y + p.vy * dt + 0.5 * gravity * dt * dt;
      final opacity = (1.0 - dt).clamp(0.0, 1.0);

      paint.color = p.color.withOpacity(opacity);

      if (p.isStar) {
        _drawStar(canvas, Offset(x, y), p.size * 1.2, paint);
      } else {
        canvas.drawCircle(Offset(x, y), p.size / 2, paint);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double size, Paint paint) {
    const points = 5;
    final outerR = size;
    final innerR = size * 0.42;
    final path   = Path();

    for (int i = 0; i < points * 2; i++) {
      final r     = (i.isEven) ? outerR : innerR;
      final angle = (i * pi / points) - pi / 2;
      final x     = center.dx + r * cos(angle);
      final y     = center.dy + r * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}
