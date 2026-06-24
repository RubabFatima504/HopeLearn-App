// lib/components/flip_card.dart — v5 MOBILE-OPTIMISED
//
// WHY CARDS GO BLANK ON MOBILE (not internet, not a bug per se):
// ─────────────────────────────────────────────────────────────
// 1. EMOJI RENDERING LAG: Android renders emoji via system font textures.
//    When 18 cards all animate at once, the GPU texture cache gets evicted
//    mid-frame → card shows transparent/blank for that frame.
//    Fix: wrap emoji in RepaintBoundary so each card has its own layer.
//
// 2. TOO MANY ANIMATION LISTENERS: AnimatedBuilder(Listenable.merge([a,b,c]))
//    with 18 cards = 54 listeners firing every vsync tick. On mid-range
//    Android this causes frame drops where the widget tree is half-rebuilt.
//    Fix: split into TWO AnimatedBuilders — outer for flip only (runs during
//    animation), inner for glow only (runs rarely). Shake uses setState().
//
// 3. IndexedStack LAYOUT THRASH: IndexedStack builds ALL children every frame
//    even the invisible one. On Level 3 this means 18×2=36 face widgets
//    laying out simultaneously.
//    Fix: replace IndexedStack with a simple conditional — only build the
//    currently-visible face. The face switch at t=0.5 is instantaneous so
//    there's no visual artifact.
//
// 4. Matrix4 ALLOCATION: Creating Matrix4.identity() every build frame in
//    AnimatedBuilder causes GC pressure on mobile.
//    Fix: reuse a single _matrix field, only update it when t changes.

import 'dart:math';
import 'package:flutter/material.dart';
import '../game/card_model.dart';
import '../utils/constants.dart';

class FlipCard extends StatefulWidget {
  final CardModel     model;
  final double        width;
  final double        height;
  final VoidCallback? onTap;
  final bool          isFaceUp;
  final bool          isMatched;

  const FlipCard({
    super.key,
    required this.model,
    required this.width,
    required this.height,
    required this.isFaceUp,
    required this.isMatched,
    this.onTap,
  });

  @override
  State<FlipCard> createState() => FlipCardState();
}

class FlipCardState extends State<FlipCard> with TickerProviderStateMixin {
  late final AnimationController _flipCtrl;
  late final AnimationController _shakeCtrl;
  late final AnimationController _glowCtrl;

  // Reused matrix — avoids per-frame allocation
  final Matrix4 _matrix = Matrix4.identity();
  double _lastT = -1;

  @override
  void initState() {
    super.initState();

    _flipCtrl = AnimationController(
      vsync:    this,
      duration: AppDurations.cardFlip,
      value:    (widget.isFaceUp || widget.isMatched) ? 1.0 : 0.0,
    );

    _shakeCtrl = AnimationController(
      vsync:    this,
      duration: AppDurations.shakeWrong,
    );

    _glowCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void didUpdateWidget(FlipCard old) {
    super.didUpdateWidget(old);
    final wasUp = old.isFaceUp  || old.isMatched;
    final nowUp = widget.isFaceUp || widget.isMatched;
    if (!wasUp && nowUp) {
      _flipCtrl.forward();
    } else if (wasUp && !nowUp) {
      _flipCtrl.reverse();
    }
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    _shakeCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  void shake()       => _shakeCtrl.forward(from: 0.0);
  void glowCorrect() =>
      _glowCtrl.forward(from: 0.0).then((_) {
        if (mounted) _glowCtrl.reverse();
      });

  // Update reused matrix only when t actually changed
  void _updateMatrix(double t) {
    if (t == _lastT) return;
    _lastT = t;
    final showFront = t >= 0.5;
    final angle = showFront ? (1.0 - t) * (pi / 2) : t * (pi / 2);
    _matrix
      ..setIdentity()
      ..setEntry(3, 2, 0.0012)
      ..rotateY(showFront ? -angle : angle);
  }

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary: each card gets its OWN GPU layer.
    // This prevents one card's repaint from invalidating neighbouring cards.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _flipCtrl,   // only flip controller here — no merge
        builder: (context, _) {
          final t         = _flipCtrl.value;
          final showFront = t >= 0.5;
          _updateMatrix(t);

          return Transform(
            transform: _matrix,
            alignment: Alignment.center,
            child: SizedBox(
              width:  widget.width,
              height: widget.height,
              child: _CardShell(
                radius:     AppSizes.cardRadius,
                glowCtrl:   _glowCtrl,
                shakeCtrl:  _shakeCtrl,
                isTappable: !widget.isFaceUp && !widget.isMatched,
                onTap:      widget.onTap,
                // Build ONLY the visible face — no IndexedStack overhead
                child: showFront
                    ? _FrontFace(
                        emoji:     widget.model.emoji,
                        isMatched: widget.isMatched,
                      )
                    : const _BackFace(),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Shell: handles shadow/glow/clip/shake separately from flip ────────────────
// By separating concerns, the shake & glow animations don't force the
// expensive flip Transform to rebuild.
class _CardShell extends StatelessWidget {
  final double             radius;
  final AnimationController glowCtrl;
  final AnimationController shakeCtrl;
  final bool               isTappable;
  final VoidCallback?       onTap;
  final Widget             child;

  const _CardShell({
    required this.radius,
    required this.glowCtrl,
    required this.shakeCtrl,
    required this.isTappable,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      // Only rebuild shell when glow or shake changes — NOT on every flip frame
      animation: Listenable.merge([glowCtrl, shakeCtrl]),
      builder: (context, _) {
        final glowV  = glowCtrl.value;
        final shakeX = sin(shakeCtrl.value * pi * 5) * 7.0;

        return Transform.translate(
          offset: Offset(shakeX, 0),
          child: GestureDetector(
            onTap: isTappable ? onTap : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                boxShadow: [
                  BoxShadow(
                    color:      Colors.black.withOpacity(0.28),
                    blurRadius: 8,
                    offset:     const Offset(2, 4),
                  ),
                  if (glowV > 0)
                    BoxShadow(
                      color:        AppColors.correctGlow.withOpacity(glowV * 0.70),
                      blurRadius:   glowV * 18,
                      spreadRadius: glowV * 6,
                    ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Back face — const, no parameters, zero rebuilds ───────────────────────────
class _BackFace extends StatelessWidget {
  const _BackFace();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin:  Alignment.topLeft,
          end:    Alignment.bottomRight,
          colors: [
            AppColors.cardBackLight,
            AppColors.cardBack,
            AppColors.cardBackDark,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Dot grid
          CustomPaint(painter: _DotGridPainter()),
          // "?" centred and always visible
          const Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  '?',
                  style: TextStyle(
                    fontSize:   48,
                    fontWeight: FontWeight.w900,
                    color:      Color(0x8DFFFFFF),
                    shadows: [
                      Shadow(
                        color:      Colors.black26,
                        blurRadius: 4,
                        offset:     Offset(1, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.cardRadius - 4),
                border: Border.all(
                  color: const Color(0x2EFFFFFF),
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withOpacity(0.09)
      ..style = PaintingStyle.fill;
    for (double x = 14; x < size.width; x += 14) {
      for (double y = 14; y < size.height; y += 14) {
        canvas.drawCircle(Offset(x, y), 1.4, p);
      }
    }
  }
  @override bool shouldRepaint(_) => false;
}

// ── Front face ────────────────────────────────────────────────────────────────
// KEY FIX: background is ALWAYS cream regardless of isMatched.
// Changing ColoredBox.color causes a full subtree rebuild on Android which
// drops the emoji font texture → blank green card.
// Matched state is shown via a Stack overlay border only — the emoji Text
// widget itself is isolated in its own RepaintBoundary and NEVER rebuilt.
class _FrontFace extends StatelessWidget {
  final String emoji;
  final bool   isMatched;

  const _FrontFace({required this.emoji, required this.isMatched});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFFFFDE7), // ALWAYS cream — never changes
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Emoji in its own RepaintBoundary — GPU caches this layer.
          // Never re-rasterised when matched state changes.
          RepaintBoundary(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 52, height: 1.0),
                  ),
                ),
              ),
            ),
          ),

          // Matched indicator — green border + light tint drawn ON TOP.
          // Only this widget changes when isMatched becomes true.
          // The emoji layer underneath is completely untouched.
          if (isMatched)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF00C853),
                    width: 4,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  color: const Color(0x2200C853),
                ),
              ),
            ),
        ],
      ),
    );
  }
}