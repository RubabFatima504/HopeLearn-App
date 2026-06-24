// lib/components/stars_bar.dart
import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// 5 stars displayed horizontally at bottom-left.
/// Hollow → filled with pop animation on each correct answer.
class StarsBar extends StatelessWidget {
  final int filled;
  final int totalStars;

  const StarsBar({super.key, required this.filled, this.totalStars=5});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalStars, (i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: _Star(filled: i < filled),
      )),
    );
  }
}

class _Star extends StatefulWidget {
  final bool filled;
  const _Star({required this.filled});
  @override
  State<_Star> createState() => _StarState();
}

class _StarState extends State<_Star> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _scale;
  bool _prev = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _scale = Tween<double>(begin: 1.0, end: 1.0).animate(_c);
    _prev = widget.filled;
  }

  @override
  void didUpdateWidget(_Star old) {
    super.didUpdateWidget(old);
    if (!_prev && widget.filled) {
      _scale = TweenSequence([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.7), weight: 40),
        TweenSequenceItem(tween: Tween(begin: 1.7, end: 0.9), weight: 30),
        TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 30),
      ]).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
      _c.forward(from: 0);
    }
    _prev = widget.filled;
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Icon(
        widget.filled ? Icons.star_rounded : Icons.star_border_rounded,
        size:  AppSizes.starSize,
        color: widget.filled ? AppColors.starFilled : AppColors.starEmpty,
        shadows: widget.filled
            ? [const Shadow(color: Color(0x88FF8800), blurRadius: 10)]
            : null,
      ),
    );
  }
}
