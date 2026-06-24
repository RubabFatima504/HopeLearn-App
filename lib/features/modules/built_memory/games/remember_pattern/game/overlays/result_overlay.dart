import 'package:flutter/material.dart';
import 'package:hopelearn/core/services/firestore_service.dart';
import '../shape_memory_game.dart';

class ResultOverlay extends StatefulWidget {
  final ShapeMemoryGame game;
  final BuildContext context;
  const ResultOverlay({super.key, required this.game, required this.context});

  @override
  State<ResultOverlay> createState() => _ResultOverlayState();
}

class _ResultOverlayState extends State<ResultOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _scale = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: 300,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 28,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: SingleChildScrollView(child: _buildContent()),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (widget.game.gameCompleted) return _gameWon();
    if (widget.game.lastAnswerCorrect) return _levelSuccess();
    return _levelFailed();
  }

  // ── Game Won (beat level 10) ───────────────────────────────────────────────

  Widget _gameWon() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('🏆', style: TextStyle(fontSize: 60)),
      const SizedBox(height: 8),
      const Text(
        'You Won the Game!',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          color: Color(0xFFFF8F00),
        ),
      ),
      const SizedBox(height: 6),
      Text(
        'Amazing! You completed all 10 levels!',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
      ),
      const SizedBox(height: 8),
      const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🌟', style: TextStyle(fontSize: 32)),
          Text('🌟', style: TextStyle(fontSize: 40)),
          Text('🌟', style: TextStyle(fontSize: 32)),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        'Final Score: ${widget.game.score}',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.amber.shade700,
        ),
      ),
      const SizedBox(height: 24),
      Row(
        children: [
          Expanded(
            child: _btn(
              label: '🔄  Start Over',
              color: const Color(0xFF43A047),
              onTap: () {
                widget.game.restartGame();
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _btn(
              label: '🏠  Home',
              color: const Color(0xFF1565C0),
              onTap: () {
                FirestoreService.saveSession(
                  category: 'learning',
                  gameId: 'remember_pattern',
                  durationSeconds: DateTime.now()
                      .difference(widget.game.startTime)
                      .inSeconds,
                );
                Navigator.of(widget.context).maybePop();
              },
            ),
          ),
        ],
      ),
    ],
  );

  // ── Level success ─────────────────────────────────────────────────────────

  Widget _levelSuccess() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('🎉', style: TextStyle(fontSize: 54)),
      const SizedBox(height: 8),
      const Text(
        'Great Job!',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          color: Color(0xFF2E7D32),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'You remembered the pattern!',
        style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
      ),
      const SizedBox(height: 12),
      const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('⭐', style: TextStyle(fontSize: 28)),
          Text('⭐', style: TextStyle(fontSize: 38)),
          Text('⭐', style: TextStyle(fontSize: 28)),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        'Score: ${widget.game.score}',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.amber.shade700,
        ),
      ),
      const SizedBox(height: 22),
      _btn(
        label: 'Next Level  →',
        color: const Color(0xFF2E7D32),
        onTap: () {
          FirestoreService.addLevelProgress('remember_pattern');
          widget.game.nextLevel();
        },
      ),
    ],
  );

  // ── Level failed ──────────────────────────────────────────────────────────

  Widget _levelFailed() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('😢', style: TextStyle(fontSize: 50)),
      const SizedBox(height: 8),
      const Text(
        'Out of Tries!',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          color: Color(0xFFC62828),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        "Let's try this level again!",
        style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
      ),
      const SizedBox(height: 22),
      Row(
        children: [
          Expanded(
            child: _btn(
              label: '🔄  Try Again',
              color: const Color(0xFFF57C00),
              onTap: widget.game.retryLevel,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _btn(
              label: '🏠  Home',
              color: const Color(0xFF1565C0),
              onTap: () => Navigator.of(widget.context).maybePop(),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _btn({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    ),
  );
}
