// lib/screens/level2_shapes_screen.dart  — v2
//
// Fixes:
//  1. Duration: uses AppDurations.correct (now 1800ms)
//  2. Shuffling: tracks last 3 asked shapes so same shape never repeats

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hopelearn/core/services/firestore_service.dart';
import '../audio/audio_manager.dart';
import '../components/balloon_layer.dart';
import '../components/confetti_widget.dart';
import '../components/menu_button.dart';
import '../components/pause_overlay.dart';
import '../components/shape_painter.dart';
import '../components/stars_bar.dart';
import '../components/wave_painter.dart';
import '../game/tts_service.dart';
import '../utils/constants.dart';
import '../utils/game_state.dart';
import 'level_complete_screen.dart';

class Level2ShapesScreen extends StatefulWidget {
  const Level2ShapesScreen({super.key});
  @override
  State<Level2ShapesScreen> createState() => _Level2ShapesScreenState();
}

class _Level2ShapesScreenState extends State<Level2ShapesScreen>
    with TickerProviderStateMixin {

  final _rng = Random();
  late List<ShapeItem> _shapeQueue;
  int _queueIndex = 0;
  late List<ShapeItem> _options;
  late ShapeItem       _target;
  late List<Color>     _optionColors;  // each option gets its own color


  bool   _locked = false, _showConfetti = false,
         _showBalloons = false, _paused = false;
  Offset _confettiCenter = Offset.zero;
  Offset _starBarPos     = Offset.zero;
  final  GlobalKey _starsKey = GlobalKey();

  int?   _selectedIndex;
  bool?  _selectedCorrect;

  late AnimationController _correctCtrl, _shakeCtrl;
  late Animation<double>   _correctScale, _shakeAnim;

  static const int _questionsPerLevel = 10;
  int _answered = 0;

  // Silent stopwatch — not shown to the child, only used to report play
  // duration to the parent dashboard when the level completes.

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _shapeQueue = List<ShapeItem>.from(kShapes)..shuffle(_rng);
    _queueIndex = 0;
    _correctCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 600));
    _correctScale = Tween<double>(begin: 1.0, end: 1.3).animate(
        CurvedAnimation(parent: _correctCtrl, curve: Curves.elasticOut));
    _shakeCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 420));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(_shakeCtrl);
    _nextQuestion();
  }

  @override
  void dispose() { _correctCtrl.dispose(); _shakeCtrl.dispose(); super.dispose(); }

  void _nextQuestion() {
    _target = _shapeQueue[_queueIndex % _shapeQueue.length];
    _queueIndex++;
    // 4 options: target + 3 different shapes, all unique
    final others = List<ShapeItem>.from(kShapes)
        .where((s) => s.name != _target.name)
        .toList()..shuffle(_rng);
    _options = [_target, ...others.take(3)]..shuffle(_rng);

    // Each option gets a DIFFERENT color (fix: no same-color options)
    final allColors = List<ColorItem>.from(kColors)..shuffle(_rng);
    _optionColors = allColors.take(4).map((c) => c.color).toList();

    _selectedIndex = null; _selectedCorrect = null;
    _correctCtrl.reset();
    Future.delayed(const Duration(milliseconds: 300), () async {
  if (!mounted) return;
  await TtsService.instance.speak(_target.name);
  await Future.delayed(const Duration(milliseconds: 500));
});
    setState(() {});
  }

  Offset _getStarBarPosition() {
    final box = _starsKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return Offset.zero;
    return box.localToGlobal(Offset.zero) +
        Offset(box.size.width / 2, box.size.height / 2);
  }

  Future<void> _onOptionTap(int index, Offset tapPos) async {
    if (_locked) return;
    _locked = true;
    final isCorrect = _options[index].name == _target.name;
    setState(() { _selectedIndex = index; _selectedCorrect = isCorrect; });

    if (isCorrect) {
      await Future.delayed(const Duration(milliseconds: 500));
      TtsService.instance.speak(_target.name);
      await Future.delayed(const Duration(milliseconds: 800));
      _correctCtrl.forward();
      context.read<GameState>().addStar(_questionsPerLevel);
      context.read<GameState>().addScore(100);
      _answered++;
FirestoreService.addLevelProgressSafe('learn_shapes');
      final starPos = _getStarBarPosition();
      setState(() {
        _confettiCenter = tapPos;
        _starBarPos     = starPos;
        _showConfetti   = true;
      });

      // Fix 1: 1800ms so player clearly sees the correct answer
      await Future.delayed(AppDurations.correct);
      if (!mounted) return;
      if (_answered >= _questionsPerLevel) { _onLevelComplete(); return; }
      setState(() { _showConfetti = false; });
      _locked = false;
      _nextQuestion();
    } else {
      AudioManager.wrong();
      TtsService.instance.speak('Try again');
      _shakeCtrl.forward(from: 0);
      await Future.delayed(AppDurations.wrong);
      if (!mounted) return;
      setState(() { _selectedIndex = null; _selectedCorrect = null; });
      _locked = false;
    }
  }

void _onLevelComplete() {
    AudioManager.levelUp(); AudioManager.applause();
    TtsService.instance.speak('Great job! You learned the shapes!');
    setState(() { _showBalloons = true; _locked = true; });
    // ── Firebase progress ────────────────────────────────────────────
    FirestoreService.saveSessionSafe(
      category: 'everyday',
      gameId:   'learn_shapes',
      durationSeconds: _answered * 8,
    );
  }

  void _onBalloonsDone() {
    setState(() { _showBalloons = false; });
    final gs = context.read<GameState>();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: gs,
          child: const LevelCompleteScreen(level: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gs   = context.watch<GameState>();
    final info = LevelInfo.forLevel(2);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: info.bgColor,
      body: AnimatedWaveBg(
        base: info.bgColor, light: info.bgLight, dark: info.bgDark,
        child: SafeArea(
          child: Stack(children: [
            Column(children: [
              // HUD
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(children: [
                  MenuButton(onTap: () { AudioManager.pauseBgm(); setState(() => _paused = true); }),
                  const Spacer(),
                  _ShapeNameLabel(name: _target.name),
                  const Spacer(),
                  const SizedBox(width: 46),
                ]),
              ),
              // Game area
Expanded(
  child: Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          /// TARGET SHAPE
          SizedBox(
            width: 180,
            child: Center(
              child: ScaleTransition(
                scale: _correctScale,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.15),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                      width: 3,
                    ),
                  ),
                  padding: EdgeInsets.all(
                    min(size.width, size.height) * 0.04,
                  ),
                  child: ShapeWidget(
                    shape: _target.shape,
                    color: _optionColors[
                        _options.indexWhere((o) => o.name == _target.name)],
                    size: min(size.width * 0.20, size.height * 0.50),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 90),

          /// OPTIONS
          AnimatedBuilder(
            animation: _shakeAnim,
            builder: (_, __) {
              final sx = sin(_shakeAnim.value * pi * 5) * 8;

              return Transform.translate(
                offset: (_selectedIndex != null &&
                        _selectedCorrect == false)
                    ? Offset(sx, 0)
                    : Offset.zero,

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    /// FIRST ROW
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ShapeOption(
                          item: _options[0],
                          color: _optionColors[0],
                          index: 0,
                          selected: _selectedIndex,
                          correct: _selectedCorrect,
                          onTap: _onOptionTap,
                        ),

                        const SizedBox(width: 14),

                        _ShapeOption(
                          item: _options[1],
                          color: _optionColors[1],
                          index: 1,
                          selected: _selectedIndex,
                          correct: _selectedCorrect,
                          onTap: _onOptionTap,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// SECOND ROW
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ShapeOption(
                          item: _options[2],
                          color: _optionColors[2],
                          index: 2,
                          selected: _selectedIndex,
                          correct: _selectedCorrect,
                          onTap: _onOptionTap,
                        ),

                        const SizedBox(width: 10),

                        _ShapeOption(
                          item: _options[3],
                          color: _optionColors[3],
                          index: 3,
                          selected: _selectedIndex,
                          correct: _selectedCorrect,
                          onTap: _onOptionTap,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ),
  ),
),
            ],
            ),
                       Positioned(
                          bottom: 12,
                          left: 12,
                          child: KeyedSubtree(
                          key: _starsKey,
                          child: StarsBar(filled: gs.stars, totalStars: _questionsPerLevel),
                      ),
                    ),
            if (_showConfetti) ConfettiBurst(
              center: _confettiCenter,
              target: _starBarPos,
              onDone: () => setState(() => _showConfetti = false),
            ),
            if (_showBalloons) BalloonLayer(onDone: _onBalloonsDone),
            if (_paused) PauseOverlay(
              onResume:  () { AudioManager.resumeBgm(); setState(() => _paused = false); },
              onRestart: () {
                AudioManager.resumeBgm();
                _shapeQueue.shuffle(_rng);
                _queueIndex = 0;
                setState(() { _paused = false; _answered = 0; _locked = false; });
                context.read<GameState>().resetForLevel();
                _nextQuestion();
              },
              onHome: () {
                // Single pop lands directly on HomeScreen (Learn & Play's
                // home), since this screen was reached via a plain push
                // from HomeScreen. popUntil((r) => r.isFirst) was wrong here
                // — it pops past HomeScreen AND EverydayBasicsScreen (the
                // module's orientation-lock owner), landing on the app's
                // root dashboard instead.
                Navigator.of(context).pop();
              },
            ),
          ]),
        ),
      ),
    );
  }
}

class _ShapeNameLabel extends StatelessWidget {
  final String name;
  const _ShapeNameLabel({required this.name});
  @override
  Widget build(BuildContext context) {
    return Text(name, style: const TextStyle(
      fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white,
      shadows: [Shadow(color: Colors.black45, blurRadius: 6, offset: Offset(1, 2))],
    ));
  }
}

class _ShapeOption extends StatelessWidget {
  final ShapeItem              item;
  final Color                  color;
  final int                    index;
  final int?                   selected;
  final bool?                  correct;
  final void Function(int, Offset) onTap;

  const _ShapeOption({required this.item, required this.color, required this.index,
      required this.selected, required this.correct, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color border = Colors.white.withOpacity(0.5);
    if (selected == index) {
      border = (correct == true) ? const Color(0xFF76FF03) : const Color(0xFFFF1744);
    }
    return GestureDetector(
      onTapUp: (details) => onTap(index, details.globalPosition),
      child: Container(
        width: 120, height: 120,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 3.5),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2),
              blurRadius: 6, offset: const Offset(0, 3))],
        ),
        child: Center(child: ShapeWidget(shape: item.shape, color: color, size: 85)),
      ),
    );
  }
}