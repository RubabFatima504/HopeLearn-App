import 'package:flutter/material.dart';
import '../shape_memory_game.dart';

/// Brief overlay shown when the user submits a wrong pattern
/// but still has tries remaining. Auto-dismisses after 1.5 seconds.
class WrongAnswerOverlay extends StatefulWidget {
  final ShapeMemoryGame game;
  const WrongAnswerOverlay({super.key, required this.game});

  @override
  State<WrongAnswerOverlay> createState() => _WrongAnswerOverlayState();
}

class _WrongAnswerOverlayState extends State<WrongAnswerOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..forward();

    _scale = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final triesLeft = widget.game.tries;

    return Center(
      child: FadeTransition(
        opacity: _fade,
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            width: 300,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            decoration: BoxDecoration(
              color: const Color(0xFFC62828),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text('❌', style: TextStyle(fontSize: 32)),
                  ),
                ),
                const SizedBox(height: 12),

                // "Wrong!" text
                const Text(
                  'Wrong Pattern!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),

                // Tries remaining
                Text(
                  triesLeft == 1
                      ? '⚠️  Last try remaining!'
                      : '💔  $triesLeft tries left',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),

                // "Watch again" hint
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '✈️  Watch the airplane again',
                    style: TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),

                const SizedBox(height: 10),

                // Progress dots (auto-dismiss indicator)
                const _DismissProgress(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small animated progress bar to show the popup will auto-dismiss.
class _DismissProgress extends StatefulWidget {
  const _DismissProgress();

  @override
  State<_DismissProgress> createState() => _DismissProgressState();
}

class _DismissProgressState extends State<_DismissProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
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
      builder: (_, __) => LinearProgressIndicator(
        value: _ctrl.value,
        backgroundColor: Colors.white.withValues(alpha: 0.20),
        color: Colors.white.withValues(alpha: 0.70),
        minHeight: 4,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
