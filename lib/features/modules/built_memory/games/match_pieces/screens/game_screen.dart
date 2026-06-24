import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hopelearn/core/services/firestore_service.dart';
import '../audio/audio_manager.dart';
import '../components/balloon_layer.dart';
import '../components/confetti_burst.dart';
import '../components/flip_card.dart';
import '../components/menu_button.dart';
import '../components/pause_overlay.dart';
import '../game/game_controller.dart';
import '../game/tts_service.dart';
import '../utils/constants.dart';
import '../utils/game_state.dart';
import 'game_over_screen.dart';
import 'level_complete_screen.dart';

// Seconds per level
const _levelTimers = [60, 120, 180];

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _ctrl;
  final Map<int, GlobalKey<FlipCardState>> _cardKeys = {};

  bool _paused = false;
  bool _showConfetti = false;
  bool _showBalloons = false;
  bool _inputLocked = false;
  String _confettiEmojiA = '', _confettiEmojiB = '';
  Offset _confettiPosA = Offset.zero, _confettiPosB = Offset.zero;
  bool _showBanner = false;
  String _bannerText = '';
  // ADD these two lines with the other bool/int fields:
  int _matchCount = 0;
  static const _matchPoints = {
    1: [4, 3, 3], // L1: 3 pairs → 4+3+3 = 10
    2: [3, 3, 2, 2], // L2: 4 pairs → 3+3+2+2 = 10
    3: [2, 2, 2, 2, 1, 1], // L3: 6 pairs → 2+2+2+2+1+1 = 10
  };
  // ── Timer ──────────────────────────────────────────────────────────────────
  Timer? _timer;
  int _secondsLeft = 60;

  void _startTimer(int level) {
    _timer?.cancel();
    _secondsLeft = _levelTimers[(level - 1).clamp(0, 2)];
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_paused) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        t.cancel();
        _onTimerExpired();
      }
    });
  }

  void _onTimerExpired() {
    if (!mounted) return;
    // Treat timer expiry as level complete — saves whatever progress was made
    _onLevelComplete();
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _ctrl = GameController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startLevel());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  // ── Level start ───────────────────────────────────────────────────────────
  void _startLevel() {
    final gs = context.read<GameState>();
    final cfg = LevelConfig.forLevel(gs.level);
    _cardKeys.clear();
    _matchCount = 0; // ← ADD THIS
    _ctrl.buildBoard(cfg);
    for (int i = 0; i < _ctrl.cards.length; i++) {
      _cardKeys[i] = GlobalKey<FlipCardState>();
    }
    _showBannerFor('Level ${gs.level}');
    _startTimer(
      gs.level,
    ); // pass level directly — no context read inside getter
    setState(() {});
  }

  void _showBannerFor(String text) {
    setState(() {
      _bannerText = text;
      _showBanner = true;
    });
    Future.delayed(AppDurations.levelBanner, () {
      if (mounted) setState(() => _showBanner = false);
    });
  }

  // ── Card tap ──────────────────────────────────────────────────────────────
  Future<void> _onCardTap(int index) async {
    if (_paused || _inputLocked) return;
    final gs = context.read<GameState>();
    final card = _ctrl.cards[index];

    // TTS — speak name on every tap
    TtsService.instance.speak(card.name);

    final result = _ctrl.flipCard(index);

    switch (result) {
      case FlipResult.ignored:
        return;

      case FlipResult.flipped:
        AudioManager.cardFlip();
        setState(() {});
        return;

      case FlipResult.matched:
        AudioManager.cardFlip();

        // Capture level NOW — before the async gap — so the correct level
        // is logged even if gs.level somehow changes during the await.
        final int matchedLevel = gs.level;

        await Future.delayed(const Duration(milliseconds: 80));
        AudioManager.correct();
        _cardKeys[_ctrl.lastMatchA!.index]?.currentState?.glowCorrect();
        _cardKeys[_ctrl.lastMatchB!.index]?.currentState?.glowCorrect();
        gs.addScore(_ctrl.lastPoints);
        // Points per match: distributes to exactly 10 per level
        final pts =
            (_matchPoints[gs.level] ?? [])[_matchCount.clamp(
              0,
              (_matchPoints[gs.level]?.length ?? 1) - 1,
            )];
        gs.addScore(pts);
        _matchCount++;
        // ✅ Called ONCE PER MATCHED PAIR — not once at level completion.
        // L1 = 3 pairs → fires 3×  → done=3 → shows 3/3
        // L2 = 4 pairs → fires 4×  → done=4 → shows 4/4
        // L3 = 6 pairs → fires 6×  → done=6 → shows 6/6

        final posA = _cardCenterPos(_ctrl.lastMatchA!.index);
        final posB = _cardCenterPos(_ctrl.lastMatchB!.index);
        setState(() {
          _confettiEmojiA = _ctrl.lastMatchA!.emoji;
          _confettiEmojiB = _ctrl.lastMatchB!.emoji;
          _confettiPosA = posA;
          _confettiPosB = posB;
          _showConfetti = true;
          _inputLocked = true;
        });
        return;

      case FlipResult.mismatched:
        AudioManager.cardFlip();
        _inputLocked = true;
        setState(() {});
        await Future.delayed(AppDurations.peekMismatch);
        for (final c in _ctrl.cards) {
          if (c.isFaceUp && !c.isMatched) {
            _cardKeys[c.index]?.currentState?.shake();
          }
        }
        await Future.delayed(const Duration(milliseconds: 180));
        AudioManager.wrong();
        await Future.delayed(const Duration(milliseconds: 320));
        _ctrl.hideUnmatched();
        setState(() {});
        _inputLocked = false;
        return;
    }
  }

  // ── Confetti done ─────────────────────────────────────────────────────────
  void _onConfettiDone() {
    setState(() {
      _showConfetti = false;
      _inputLocked = false;
    });
    if (_ctrl.isComplete) _onLevelComplete();
  }

  // ── Level complete ────────────────────────────────────────────────────────
  // REPLACE WITH:
  void _onLevelComplete() {
    _timer?.cancel();
    AudioManager.levelUp();
    AudioManager.applause();
    TtsService.instance.speak('Congratulations, you win!');
    setState(() {
      _showBalloons = true;
      _inputLocked = true;
    });

    // ── Firebase: log all pairs at once (not per-pair) to avoid
    //    Firestore batching rapid increments into a single write
    final gs = context.read<GameState>();
    final level = gs.level;
    final totalPairs = level == 1
        ? 3
        : level == 2
        ? 4
        : 6;
    FirestoreService.saveSessionSafe(
      category: 'learning',
      gameId: 'match_pieces_l$level',
      durationSeconds: _levelTimers[(level - 1).clamp(0, 2)] - _secondsLeft,
    );
  }

  void _onBalloonsDone() {
    setState(() {
      _showBalloons = false;
      _inputLocked = false;
    });
    final gs = context.read<GameState>();
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => LevelCompleteScreen(
              level: gs.level,
              score: gs.score,
              isLastLevel: gs.isLastLevel,
            ),
          ),
        )
        .then((result) {
          // result == true  → user tapped "Next Level" → advance
          // result == false / null → user tapped "Play Again" or "Home"
          if (!mounted) return;
          if (result == true && !gs.isLastLevel) {
            gs.nextLevel();
            gs.resetForNextLevel();
            _startLevel();
          }
          // NOTE: addLevelProgress is NOT called here — already logged per pair above.
        });
  }

  // ── Navigation ────────────────────────────────────────────────────────────
  void _goGameOver({String reason = 'Game Over'}) {
    if (!mounted) return;
    _timer?.cancel();
    final gs = context.read<GameState>();
    AudioManager.gameOver();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => GameOverScreen(score: gs.score, reason: reason),
      ),
    );
  }

  void _onPause() {
    _timer?.cancel();
    AudioManager.pauseBgm();
    setState(() => _paused = true);
  }

  void _onResume() {
    AudioManager.resumeBgm();
    setState(() => _paused = false);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_paused) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        t.cancel();
        _onTimerExpired();
      }
    });
  }

  void _onRestart() {
    final gs = context.read<GameState>();
    AudioManager.resumeBgm();
    gs.fullReset();
    setState(() => _paused = false);
    _startLevel();
  }

  Offset _cardCenterPos(int index) {
    final box =
        _cardKeys[index]?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return Offset.zero;
    return box.localToGlobal(Offset.zero) +
        Offset(box.size.width / 2, box.size.height / 2);
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final cfg = LevelConfig.forLevel(gs.level);

    // Timer colour: red when ≤10s left
    final timerColor = _secondsLeft <= 10 ? Colors.red : Colors.white;
    final mins = _secondsLeft ~/ 60;
    final secs = _secondsLeft % 60;
    final timerText =
        '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: cfg.bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // ── HUD ────────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 175, 72, 196),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Color.fromARGB(255, 245, 233, 248),
                            size: 18,
                          ),
                        ),
                      ),
                      MenuButton(onTap: _onPause),
                      const Spacer(),
                      _TimerBadge(text: timerText, color: timerColor),
                      const SizedBox(width: 14),
                      _HudLabel(text: 'Lv ${gs.level}  ${gs.score} pts'),
                    ],
                  ),
                ),

                // ── Card grid ───────────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
                    child: RepaintBoundary(
                      child: _CardGrid(
                        ctrl: _ctrl,
                        cardKeys: _cardKeys,
                        onTap: _onCardTap,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (_showBanner) _LevelBanner(text: _bannerText),
            if (_showConfetti)
              ConfettiBurstOverlay(
                emojiA: _confettiEmojiA,
                emojiB: _confettiEmojiB,
                posA: _confettiPosA,
                posB: _confettiPosB,
                onDone: _onConfettiDone,
              ),
            if (_showBalloons) BalloonLayer(onDone: _onBalloonsDone),
            if (_paused)
              PauseOverlay(
                onResume: _onResume,
                onRestart: _onRestart,
                muted: gs.muted,
                onToggleMute: () => gs.toggleMute(),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Timer badge ───────────────────────────────────────────────────────────────
class _TimerBadge extends StatelessWidget {
  final String text;
  final Color color;
  const _TimerBadge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: color == Colors.red
            ? Colors.red.withOpacity(0.2)
            : Colors.black.withOpacity(0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color == Colors.red ? Colors.red : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_rounded, color: color, size: 16),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ── HUD label ─────────────────────────────────────────────────────────────────
class _HudLabel extends StatelessWidget {
  final String text;
  const _HudLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w800,
          shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
        ),
      ),
    );
  }
}

// ── Card Grid ─────────────────────────────────────────────────────────────────
class _CardGrid extends StatelessWidget {
  final GameController ctrl;
  final Map<int, GlobalKey<FlipCardState>> cardKeys;
  final Future<void> Function(int) onTap;

  const _CardGrid({
    required this.ctrl,
    required this.cardKeys,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        if (ctrl.cards.isEmpty) return const SizedBox();
        return LayoutBuilder(
          builder: (context, constraints) {
            final cols = ctrl.cols;
            final rows = ctrl.rows;
            final gap = constraints.maxWidth * AppSizes.cardGapFraction;
            final cardW = (constraints.maxWidth - gap * (cols + 1)) / cols;
            final cardH = (constraints.maxHeight - gap * (rows + 1)) / rows;

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                rows,
                (r) => Padding(
                  padding: EdgeInsets.symmetric(vertical: gap / 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(cols, (c) {
                      final i = r * cols + c;
                      if (i >= ctrl.cards.length)
                        return SizedBox(width: cardW + gap);
                      final card = ctrl.cards[i];
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: gap / 2),
                        child: FlipCard(
                          key: cardKeys[i],
                          model: card,
                          width: cardW,
                          height: cardH,
                          isFaceUp: card.isFaceUp,
                          isMatched: card.isMatched,
                          onTap: () => onTap(i),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ── Level banner ──────────────────────────────────────────────────────────────
class _LevelBanner extends StatefulWidget {
  final String text;
  const _LevelBanner({required this.text});
  @override
  State<_LevelBanner> createState() => _LevelBannerState();
}

class _LevelBannerState extends State<_LevelBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _scale, _fade;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..forward();
    _scale = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.elasticOut));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.62),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                widget.text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(color: AppColors.bgYellow, blurRadius: 18)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
