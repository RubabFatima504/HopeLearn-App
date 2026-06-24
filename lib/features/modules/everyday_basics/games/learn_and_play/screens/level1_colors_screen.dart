// lib/screens/level1_colors_screen.dart  — v3
//
// Fixes:
//  1. Duration: uses AppDurations.correct (now 1800ms) — see constants.dart
//  2. Shuffling: tracks last 3 asked colors so same color never repeats back-to-back
//  3. Different shapes per option (unchanged from v2)
//  4. Confetti → star bar (unchanged from v2)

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
import 'package:flame_audio/flame_audio.dart';

class Level1ColorsScreen extends StatefulWidget {
  const Level1ColorsScreen({super.key});
  @override
  State<Level1ColorsScreen> createState() => _Level1ColorsScreenState();
}

class _Level1ColorsScreenState extends State<Level1ColorsScreen>
    with TickerProviderStateMixin {

  final _rng = Random();
  late List<ColorItem> _colorQueue;  // shuffled queue, each color asked once
  int _queueIndex = 0;

  late List<ColorItem>  _options;
  late List<ShapeType>  _optionShapes;
  late ColorItem        _target;
  late ShapeType        _targetShape;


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
     _colorQueue = List<ColorItem>.from(kColors)..shuffle(_rng);
     _queueIndex = 0;
    _correctCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _correctScale = Tween<double>(begin: 1.0, end: 1.25).animate(
        CurvedAnimation(parent: _correctCtrl, curve: Curves.elasticOut));
    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 420));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(_shakeCtrl);
    _nextQuestion();
  }

  @override
  void dispose() { _correctCtrl.dispose(); _shakeCtrl.dispose(); super.dispose(); }

  void _nextQuestion() {
    _target = _colorQueue[_queueIndex % _colorQueue.length];
    _queueIndex++;

    // Build 4 options: include the target + 3 other random colors (all different)
    final otherColors = List<ColorItem>.from(kColors)
        .where((c) => c.name != _target.name)
        .toList()..shuffle(_rng);
    _options = [_target, ...otherColors.take(3)]..shuffle(_rng);

    // Each option gets a unique shape
    final allShapes = List<ShapeType>.from(ShapeType.values)..shuffle(_rng);
    _optionShapes   = allShapes.take(4).toList();

    // Target shape matches the correct option's shape
    final correctIdx = _options.indexWhere((o) => o.name == _target.name);
    _targetShape     = _optionShapes[correctIdx];

    _selectedIndex   = null;
    _selectedCorrect = null;
    _correctCtrl.reset();

    Future.delayed(const Duration(milliseconds: 300), () async {
  if (!mounted) return;
  // 1. Speak English name
  await TtsService.instance.speak(_target.name);
  // 2. Short pause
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
      await TtsService.instance.speak(_target.name);
await Future.delayed(const Duration(milliseconds: 800));
if (!mounted) return;
try {
  await FlameAudio.play(_target.urduAudio, volume: 1.0);
} catch (e) {
  debugPrint('Urdu audio error: $e');
}
      _correctCtrl.forward();
      context.read<GameState>().addStar(_questionsPerLevel);
      context.read<GameState>().addScore(100);
      _answered++;
FirestoreService.addLevelProgressSafe('learn_colors');
      final starPos = _getStarBarPosition();
      setState(() {
        _confettiCenter = tapPos;
        _starBarPos     = starPos;
        _showConfetti   = true;
      });

      // Fix 1: uses AppDurations.correct which is now 1800ms
      await Future.delayed(AppDurations.correct);
      if (!mounted) return;
      if (_answered >= _questionsPerLevel) {
        _onLevelComplete();
      } else {
        setState(() { _showConfetti = false; });
        _locked = false;
        _nextQuestion();
      }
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
    TtsService.instance.speak('Congratulations! You learned the colors!');
    setState(() { _showBalloons = true; _locked = true; });
    // ── Firebase progress ────────────────────────────────────────────
  }

  void _onBalloonsDone() {
    setState(() { _showBalloons = false; });
    final gs = context.read<GameState>();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: gs,
          child: const LevelCompleteScreen(level: 1),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gs   = context.watch<GameState>();
    final info = LevelInfo.forLevel(1);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: info.bgColor,
      body: AnimatedWaveBg(
        base: info.bgColor, light: info.bgLight, dark: info.bgDark,
        child: SafeArea(
          child: Stack(children: [
            Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(children: [
                  MenuButton(onTap: () {
                    AudioManager.pauseBgm();
                    setState(() => _paused = true);
                  }),
                  const Spacer(),
                  _ColorNameLabel(name: _target.name, color: _target.color),
                  const Spacer(),
                  const SizedBox(width: 46),
                ]),
              ),
              Expanded(
  child: Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 180,
            child: Center(
              child: ScaleTransition(
                          scale: _correctScale,
                          child: _TargetShape(
                            color: _target.color,
                            shape: _targetShape,
                            size:  min(size.width * 0.20, size.height * 0.52),
                          ),
                         ),
                        ),
                      ),
                        const SizedBox(width: 90),
                        _OptionsGrid(
                          options:   _options,
                          shapes:    _optionShapes,
                          selected:  _selectedIndex,
                          correct:   _selectedCorrect,
                          shakeAnim: _shakeAnim,
                          onTap:     _onOptionTap,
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
            if (_showConfetti)
              ConfettiBurst(
                center: _confettiCenter,
                target: _starBarPos,
                onDone: () => setState(() => _showConfetti = false),
              ),
            if (_showBalloons) BalloonLayer(onDone: _onBalloonsDone),
            if (_paused) PauseOverlay(
              onResume: () { AudioManager.resumeBgm(); setState(() => _paused = false); },
              onRestart: () {
                AudioManager.resumeBgm();
                  _colorQueue.shuffle(_rng);  // re-shuffle for fresh restart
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

class _ColorNameLabel extends StatelessWidget {
  final String name;
  final Color  color;
  const _ColorNameLabel({required this.name, required this.color});
  @override
  Widget build(BuildContext context) {
    return Text(name, style: TextStyle(
      fontSize: 28, fontWeight: FontWeight.w900, color: color, letterSpacing: 1,
      shadows: const [
        Shadow(color: Colors.black45, blurRadius: 6, offset: Offset(1, 2)),
        Shadow(color: Colors.white,   blurRadius: 2),
      ],
    ));
  }
}

class _TargetShape extends StatelessWidget {
  final Color color; final ShapeType shape; final double size;
  const _TargetShape({required this.color, required this.shape, required this.size});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.15),
        border: Border.all(color: Colors.white.withOpacity(0.4), width: 3),
      ),
      padding: EdgeInsets.all(size * 0.12),
      child: ShapeWidget(shape: shape, color: color, size: size),
    );
  }
}

class _OptionsGrid extends StatelessWidget {
  final List<ColorItem>        options;
  final List<ShapeType>        shapes;
  final int?                   selected;
  final bool?                  correct;
  final Animation<double>      shakeAnim;
  final void Function(int, Offset) onTap;

  const _OptionsGrid({
    required this.options,  required this.shapes,
    required this.selected, required this.correct,
    required this.shakeAnim, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shakeAnim,
      builder: (_, __) {
        final shakeX = sin(shakeAnim.value * pi * 5) * 8;
        return Transform.translate(
          offset: (selected != null && correct == false)
              ? Offset(shakeX, 0) : Offset.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                _OptionTile(item: options[0], shape: shapes[0], index: 0,
                    selected: selected, correct: correct, onTap: onTap),
                const SizedBox(width: 14),
                _OptionTile(item: options[1], shape: shapes[1], index: 1,
                    selected: selected, correct: correct, onTap: onTap),
              ]),
              const SizedBox(height: 10),
              Row(mainAxisSize: MainAxisSize.min, children: [
                _OptionTile(item: options[2], shape: shapes[2], index: 2,
                    selected: selected, correct: correct, onTap: onTap),
                const SizedBox(width: 10),
                _OptionTile(item: options[3], shape: shapes[3], index: 3,
                    selected: selected, correct: correct, onTap: onTap),
              ]),
            ],
          ),
        );
      },
    );
  }
}

class _OptionTile extends StatelessWidget {
  final ColorItem              item;
  final ShapeType              shape;
  final int                    index;
  final int?                   selected;
  final bool?                  correct;
  final void Function(int, Offset) onTap;

  const _OptionTile({
    required this.item,  required this.shape, required this.index,
    required this.selected, required this.correct, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = Colors.white.withOpacity(0.5);
    if (selected == index) {
      borderColor =
          (correct == true) ? const Color(0xFF76FF03) : const Color(0xFFFF1744);
    }
    return GestureDetector(
      onTapUp: (details) => onTap(index, details.globalPosition),
      child: Container(
        width: 120, height: 120,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 3.5),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.22),
              blurRadius: 7, offset: const Offset(0, 4))],
        ),
        child: Center(child: ShapeWidget(shape: shape, color: item.color, size: 85)),
      ),
    );
  }
}