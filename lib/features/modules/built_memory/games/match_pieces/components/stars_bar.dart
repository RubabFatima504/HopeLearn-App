// lib/components/stars_bar.dart
//
// Step 4 — Stars / lives indicator.
// Displays 5 stars HORIZONTALLY at the bottom of the screen.
// Stars begin HOLLOW and FILL (animate gold) each time the player
// gets a correct match — exactly as seen in the reference video
// (hollow hexagon-style stars on left side, but we place them
// horizontally at bottom as specified in Step 4).

import 'package:flutter/material.dart';
import '../utils/constants.dart';

class StarsBar extends StatelessWidget {
  /// How many stars are currently filled (0–5).
  final int filled;
  final int total;

  const StarsBar({
    super.key,
    required this.filled,
    this.total = 5,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _StarIcon(isFilled: i < filled),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual star with fill-in animation
// ─────────────────────────────────────────────────────────────────────────────
class _StarIcon extends StatefulWidget {
  final bool isFilled;
  const _StarIcon({required this.isFilled});

  @override
  State<_StarIcon> createState() => _StarIconState();
}

class _StarIconState extends State<_StarIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;
  bool _wasFilled = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 420),
    );
    _scale   = Tween<double>(begin: 1.0, end: 1.0).animate(_ctrl);
    _wasFilled = widget.isFilled;
  }

  @override
  void didUpdateWidget(_StarIcon old) {
    super.didUpdateWidget(old);
    // Trigger pop animation when a star gets filled
    if (!_wasFilled && widget.isFilled) {
      _scale = TweenSequence<double>([
        TweenSequenceItem(
            tween: Tween(begin: 1.0, end: 1.6), weight: 40),
        TweenSequenceItem(
            tween: Tween(begin: 1.6, end: 0.9), weight: 30),
        TweenSequenceItem(
            tween: Tween(begin: 0.9, end: 1.0), weight: 30),
      ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
      _ctrl.forward(from: 0);
    }
    _wasFilled = widget.isFilled;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: widget.isFilled
          ? _FilledStar()
          : _HollowStar(),
    );
  }
}

// Filled star — solid gold with glow
class _FilledStar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.star_rounded,
      size:  AppSizes.starSize,
      color: AppColors.starFilled,
      shadows: const [
        Shadow(
          color:      Color(0x88FF8800),
          blurRadius: 10,
        ),
      ],
    );
  }
}

// Hollow star — white outline hexagon style (matches reference)
class _HollowStar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.star_border_rounded,
      size:  AppSizes.starSize,
      color: AppColors.starHollow,
      shadows: const [
        Shadow(color: AppColors.starShadow, blurRadius: 4),
      ],
    );
  }
}
