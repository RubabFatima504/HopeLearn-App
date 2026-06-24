// lib/screens/level3_trace_screen.dart  — v5
//
// Fixes (per reference video):
//  1. Canvas = square white card, ~75% of screen width, centred (not stretched)
//  2. Letter fills the card — large thick path, minimal padding
//  3. Tracing draws a COLOURED STROKE on top of the path as dots are collected
//     (dark charcoal + lighter grey shadow — exactly as in reference video)
//  4. On completion → dots + guide path disappear, ONLY the traced stroke remains

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hopelearn/core/services/firestore_service.dart';
import '../audio/audio_manager.dart';
import '../components/balloon_layer.dart';
import '../components/confetti_widget.dart';
import '../components/menu_button.dart';
import '../components/pause_overlay.dart';
import '../components/stars_bar.dart';
import '../components/wave_painter.dart';
import '../game/tts_service.dart';
import '../utils/constants.dart';
import '../utils/game_state.dart';
import 'level_complete_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Letter data  (0-100 coordinate space)
// ─────────────────────────────────────────────────────────────────────────────
class _LetterData {
  final String             letter;
  final String             emoji;
  final String             word;
  final List<List<Offset>> segs;   // each sub-list = one stroke
  const _LetterData(this.letter, this.emoji, this.word, this.segs);
}

const List<_LetterData> _allLetters = [
  _LetterData('A','🍎','Apple',[
    [Offset(50,8),Offset(20,92)],
    [Offset(50,8),Offset(80,92)],
    [Offset(28,58),Offset(72,58)]]),
  _LetterData('B','🍌','Banana',[
    [Offset(25,8),Offset(25,92)],
    [Offset(25,8),Offset(58,8),Offset(68,20),Offset(68,36),Offset(58,46),Offset(25,46)],
    [Offset(25,46),Offset(62,46),Offset(72,58),Offset(72,78),Offset(60,92),Offset(25,92)]]),
  _LetterData('C','🐱','Cat',[
    [Offset(78,22),Offset(60,10),Offset(38,10),Offset(20,26),Offset(16,50),
     Offset(20,74),Offset(38,90),Offset(60,90),Offset(78,78)]]),
  _LetterData('D','🐕','Dog',[
    [Offset(25,8),Offset(25,92)],
    [Offset(25,8),Offset(52,8),Offset(74,20),Offset(80,50),
     Offset(74,80),Offset(52,92),Offset(25,92)]]),
  _LetterData('E','🥚','Egg',[
    [Offset(25,8),Offset(25,92)],
    [Offset(25,8),Offset(74,8)],
    [Offset(25,50),Offset(64,50)],
    [Offset(25,92),Offset(74,92)]]),
  _LetterData('F','🐸','Frog',[
    [Offset(28,8),Offset(28,92)],
    [Offset(28,8),Offset(74,8)],
    [Offset(28,50),Offset(64,50)]]),
  _LetterData('G','🍇','Grapes',[
    [Offset(78,22),Offset(60,10),Offset(38,10),Offset(20,26),Offset(16,50),
     Offset(20,74),Offset(38,90),Offset(60,90),Offset(78,76),
     Offset(78,52),Offset(50,52)]]),
  _LetterData('H','🐴','Horse',[
    [Offset(22,8),Offset(22,92)],
    [Offset(22,50),Offset(78,50)],
    [Offset(78,8),Offset(78,92)]]),
  _LetterData('I','🍦','Ice cream',[
    [Offset(36,8),Offset(64,8)],
    [Offset(50,8),Offset(50,92)],
    [Offset(36,92),Offset(64,92)]]),
  _LetterData('J','🃏','Jump',[
    [Offset(38,8),Offset(66,8)],
    [Offset(54,8),Offset(54,76),Offset(46,88),Offset(34,88),
     Offset(24,76),Offset(24,66)]]),
  _LetterData('K','🪁','Kite',[
    [Offset(26,8),Offset(26,92)],
    [Offset(26,50),Offset(74,8)],
    [Offset(26,50),Offset(74,92)]]),
  _LetterData('L','🦁','Lion',[
    [Offset(26,8),Offset(26,92)],
    [Offset(26,92),Offset(74,92)]]),
  _LetterData('M','🐒','Monkey',[
    [Offset(16,92),Offset(16,8),Offset(50,54),Offset(84,8),Offset(84,92)]]),
  _LetterData('N','🌙','Night',[
    [Offset(22,92),Offset(22,8),Offset(78,92),Offset(78,8)]]),
  _LetterData('O','🦉','Owl',[
    [Offset(50,10),Offset(72,12),Offset(84,24),Offset(86,50),
     Offset(84,76),Offset(72,88),Offset(50,90),Offset(28,88),
     Offset(16,76),Offset(14,50),Offset(16,24),Offset(28,12),Offset(50,10)]]),
  _LetterData('P','🐧','Penguin',[
    [Offset(24,8),Offset(24,92)],
    [Offset(24,8),Offset(58,8),Offset(72,20),Offset(72,38),
     Offset(58,50),Offset(24,50)]]),
  _LetterData('Q','👸','Queen',[
    [Offset(50,10),Offset(72,12),Offset(84,24),Offset(86,50),
     Offset(84,76),Offset(72,88),Offset(50,90),Offset(28,88),
     Offset(16,76),Offset(14,50),Offset(16,24),Offset(28,12),Offset(50,10)],
    [Offset(60,70),Offset(82,92)]]),
  _LetterData('R','🐰','Rabbit',[
    [Offset(24,8),Offset(24,92)],
    [Offset(24,8),Offset(58,8),Offset(72,20),Offset(72,38),
     Offset(58,50),Offset(24,50)],
    [Offset(50,50),Offset(74,92)]]),
  _LetterData('S','🐍','Snake',[
    [Offset(74,18),Offset(58,8),Offset(34,10),Offset(20,24),Offset(20,40),
     Offset(34,50),Offset(66,50),Offset(80,64),Offset(80,80),
     Offset(64,92),Offset(40,90),Offset(26,80)]]),
  _LetterData('T','🐯','Tiger',[
    [Offset(16,8),Offset(84,8)],
    [Offset(50,8),Offset(50,92)]]),
  _LetterData('U','☂️','Umbrella',[
    [Offset(20,8),Offset(20,68),Offset(26,82),Offset(50,92),
     Offset(74,82),Offset(80,68),Offset(80,8)]]),
  _LetterData('V','🎻','Violin',[
    [Offset(16,8),Offset(50,92),Offset(84,8)]]),
  _LetterData('W','🐳','Whale',[
    [Offset(10,8),Offset(28,92),Offset(50,50),Offset(72,92),Offset(90,8)]]),
  _LetterData('X','🎸','Xylophone',[
    [Offset(16,8),Offset(84,92)],
    [Offset(84,8),Offset(16,92)]]),
  _LetterData('Y','🧶','Yarn',[
    [Offset(16,8),Offset(50,52)],
    [Offset(84,8),Offset(50,52)],
    [Offset(50,52),Offset(50,92)]]),
  _LetterData('Z','🦓','Zebra',[
    [Offset(16,8),Offset(84,8)],
    [Offset(84,8),Offset(16,92)],
    [Offset(16,92),Offset(84,92)]]),
];

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────
Offset _sc(Offset p, Size s) =>
    Offset(p.dx / 100 * s.width, p.dy / 100 * s.height);

/// Sample [n] evenly-spaced points along a polyline
List<Offset> _sample(List<Offset> pts, int n) {
  if (pts.length < 2) return List.filled(n, pts.first);
  final lens = <double>[0];
  for (int i = 1; i < pts.length; i++) {
    lens.add(lens.last + (pts[i] - pts[i - 1]).distance);
  }
  final total = lens.last;
  if (total < 1) return List.filled(n, pts.first);
  final result = <Offset>[];
  for (int k = 0; k < n; k++) {
    final t   = total * k / (n - 1).clamp(1, n);
    int   seg = 1;
    while (seg < lens.length - 1 && lens[seg] < t) seg++;
    final span = lens[seg] - lens[seg - 1];
    final frac = span < 0.001 ? 0.0 : (t - lens[seg - 1]) / span;
    result.add(Offset.lerp(pts[seg - 1], pts[seg], frac.clamp(0.0, 1.0))!);
  }
  return result;
}

List<Offset> _buildDots(_LetterData data, Size size) {
  const dotsPerSeg = 10;
  final all = <Offset>[];
  for (final seg in data.segs) {
    final scaled = seg.map((p) => _sc(p, size)).toList();
    final sampled = _sample(scaled, dotsPerSeg);
    all.addAll(sampled);
    if (sampled.last != scaled.last) all.add(scaled.last);
  }
  final unique = <Offset>[];
  for (int i = 0; i < all.length; i++) {
    final d = all[i];
    if (!unique.any((u) => (d - u).distance < 15) || i == all.length - 1) {
      unique.add(d);
    }
  }
  return unique;
}

// ─────────────────────────────────────────────────────────────────────────────
// Main screen
// ─────────────────────────────────────────────────────────────────────────────
class Level3TraceScreen extends StatefulWidget {
  const Level3TraceScreen({super.key});
  @override
  State<Level3TraceScreen> createState() => _Level3TraceScreenState();
}

class _Level3TraceScreenState extends State<Level3TraceScreen>
    with TickerProviderStateMixin {

  static const int _perLevel = 7;
  late List<_LetterData> _queue;
  int  _idx       = 0;
  int  _completed = 0;
  bool _locked    = false;

  // Silent stopwatch — not shown to the child, only used to report play
  // duration to the parent dashboard when the level completes.

  bool   _showConfetti = false;
  bool   _showBalloons = false;
  bool   _paused       = false;
  Offset _confettiPos  = Offset.zero;

  late AnimationController _successCtrl;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _pickLetters();
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 550));
    _speakCurrent();
  }

  @override
  void dispose() { _successCtrl.dispose(); super.dispose(); }

  void _pickLetters() {
    final copy = List<_LetterData>.from(_allLetters)..shuffle();
    _queue = copy.take(_perLevel).toList();
  }

  _LetterData get _cur => _queue[_idx];

  void _speakCurrent() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) TtsService.instance.speak(_cur.word);
    });
  }

  Future<void> _onComplete() async {
    if (_locked) return;
    _locked = true;
    AudioManager.correct();
    TtsService.instance.speak('Great! ${_cur.word}');
    Future.delayed(const Duration(seconds: 1));
    
    final sz = MediaQuery.of(context).size;
    setState(() {
      _confettiPos = Offset(sz.width / 2, sz.height * 0.38);
      _showConfetti = true;
    });
    _successCtrl.forward(from: 0);
    context.read<GameState>()
      ..addStar(_perLevel)
      ..addScore(120);
    _completed++;
FirestoreService.addLevelProgressSafe('trace_alphabets');
    await Future.delayed(const Duration(milliseconds: 1700));
    if (!mounted) return;

    if (_completed >= _perLevel) {
      _onLevelDone();
    } else {
      setState(() { _showConfetti = false; });
      _idx++;
      _locked = false;
      _speakCurrent();
      setState(() {});
    }
  }

  void _onLevelDone() {
    AudioManager.levelUp();
    AudioManager.applause();
    TtsService.instance.speak('Amazing! You traced all the letters!');
    setState(() { _showBalloons = true; });
    // ── Firebase progress ────────────────────────────────────────────
    FirestoreService.saveSessionSafe(
      category: 'everyday',
      gameId:   'trace_alphabets',
      durationSeconds: _completed * 15,  // ~15 sec per letter
    );
  }

  void _onBalloonsDone() {
    setState(() => _showBalloons = false);
    final gs = context.read<GameState>();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: gs,
          child: const LevelCompleteScreen(level: 3),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gs   = context.watch<GameState>();
    final info = LevelInfo.forLevel(3);
    final sz   = MediaQuery.of(context).size;

    // Fix 1: card is a square, ~75% of the shorter screen dimension
    // In landscape, shorter side = height. Centre it horizontally.
    final cardSize = sz.height * 0.72;

    return Scaffold(
      backgroundColor: info.bgColor,
      body: AnimatedWaveBg(
        base: info.bgColor, light: info.bgLight, dark: info.bgDark,
        child: SafeArea(
          child: Stack(children: [
            Column(children: [

              // ── HUD ────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Row(children: [
                  MenuButton(onTap: () {
                    AudioManager.pauseBgm();
                    setState(() => _paused = true);
                  }),
                  const Spacer(),
                  Text(_cur.letter, style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w900,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black26, blurRadius: 6)],
                  )),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text('${_completed + 0}/$_perLevel',
                      style: const TextStyle(color: Colors.white,
                          fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
                ]),
              ),

              // ── White card, centred, fixed square size ─────────────────
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      // Fix 1: fixed square card, centred
                      Container(
                        width:  cardSize,
                        height: cardSize,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(211, 244, 228, 228).withOpacity(0.92),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [BoxShadow(
                            color:      const Color.fromARGB(255, 63, 57, 57).withOpacity(0.18),
                            blurRadius: 18,
                            offset:     const Offset(0, 6),
                          )],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          // Fix 2: tiny padding so letter fills the card
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: _TraceCanvas(
                              key:        ValueKey(_cur.letter),
                              data:       _cur,
                              onComplete: _onComplete,
                            ),
                          ),
                        ),
                      ),
                      // Emoji clue bottom-right
                      Positioned(
                        bottom: 8, right: 12,
                        child: Text(_cur.emoji,
                            style: const TextStyle(fontSize: 40)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ]),

            // Stars bar — bottom-left (change 1)
            Positioned(
              bottom: 12, left: 14,
              child: StarsBar(filled: gs.stars,totalStars: _perLevel),
            ),

            if (_showConfetti)
              ConfettiBurst(
                center: _confettiPos,
                onDone: () {
                  if (mounted) setState(() => _showConfetti = false);
                },
              ),

            if (_showBalloons) BalloonLayer(onDone: _onBalloonsDone),

            if (_paused) PauseOverlay(
              onResume:  () { AudioManager.resumeBgm(); setState(() => _paused = false); },
              onRestart: () {
                AudioManager.resumeBgm();
                _pickLetters();
                setState(() {
                  _paused = false; _idx = 0; _completed = 0;
                  _locked = false;
                });
                context.read<GameState>().resetForLevel();
                _speakCurrent();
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

// ─────────────────────────────────────────────────────────────────────────────
// _TraceCanvas  — letter + dots + coloured trace stroke
// ─────────────────────────────────────────────────────────────────────────────
class _TraceCanvas extends StatefulWidget {
  final _LetterData  data;
  final VoidCallback onComplete;
  const _TraceCanvas({super.key, required this.data, required this.onComplete});
  @override
  State<_TraceCanvas> createState() => _TraceCanvasState();
}

class _TraceCanvasState extends State<_TraceCanvas> {
  List<Offset>     _dots      = [];
  final Set<int>         _collected = {};
  // Fix 3: store the actual finger path for drawing the coloured trace stroke
  final List<List<Offset>> _strokes = [];
  List<Offset>     _currentStroke   = [];
  bool             _done      = false;
  Size             _size      = Size.zero;

  // collectRadius is set dynamically from canvas size in _initDots
  double _collectRadius = 26.0;

  void _initDots(Size size) {
    if (_size == size && _dots.isNotEmpty) return;
    _size = size;
    _dots = _buildDots(widget.data, size);
    // Match collect radius to stroke half-width so finger always grabs dots
    _collectRadius = size.shortestSide * 0.08 / 2 + 5;
    _collected.clear();
    _done = false;
  }

  void _onPanStart(Offset local) {
    if (_done) return;
    _currentStroke = [local];
    setState(() { _strokes.add(_currentStroke); });
    _collectNear(local);
  }

  void _onPanUpdate(Offset local) {
    if (_done) return;
    setState(() { _currentStroke.add(local); });
    _collectNear(local);
  }

  void _collectNear(Offset pos) {
    if (_done) return;
    bool changed = false;
    for (int i = 0; i < _dots.length; i++) {
      if (_collected.contains(i)) continue;
      if ((_dots[i] - pos).distance <= _collectRadius) {
        _collected.add(i);
        changed = true;
      }
    }
    if (changed) {
      setState(() {});
      if (_collected.length >= (_dots.length * 0.98).ceil() && !_done) {
        _done = true;
        Future.delayed(const Duration(milliseconds: 400), widget.onComplete);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, box) {
      final size = Size(box.maxWidth, box.maxHeight);
      _initDots(size);
      return GestureDetector(
        onPanStart:  (d) => _onPanStart(d.localPosition),
        onPanUpdate: (d) => _onPanUpdate(d.localPosition),
        child: CustomPaint(
          size: size,
          painter: _LetterPainter(
            data:      widget.data,
            dots:      _dots,
            collected: _collected,
            strokes:   _strokes,
            done:      _done,
          ),
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _LetterPainter
// ─────────────────────────────────────────────────────────────────────────────
class _LetterPainter extends CustomPainter {
  final _LetterData        data;
  final List<Offset>       dots;
  final Set<int>           collected;
  final List<List<Offset>> strokes;  // finger path for trace stroke
  final bool               done;

  const _LetterPainter({
    required this.data,
    required this.dots,
    required this.collected,
    required this.strokes,
    required this.done,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeW = size.shortestSide * 0.08;

    // Fix 4: when done → draw ONLY the traced stroke (no guide, no dots)
    if (done) {
      _drawTracedStrokes(canvas, size, strokeW);
      return;
    }

    // ── Guide path (dark road) ───────────────────────────────────────────
    final roadPaint = Paint()
      ..color       = const Color.fromARGB(255, 116, 114, 114)
      ..style       = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap   = StrokeCap.round
      ..strokeJoin  = StrokeJoin.round;

    for (final seg in data.segs) {
      if (seg.length < 2) continue;
      final pts  = seg.map((p) => _sc(p, size)).toList();
      final path = Path()..moveTo(pts[0].dx, pts[0].dy);
      for (int i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(path, roadPaint);
    }

    // ── Fix 3: Coloured trace stroke (drawn on top of guide) ─────────────
    // Grey shadow layer first (like reference video), then dark layer
    _drawTracedStrokes(canvas, size, strokeW);

    // ── Dots (only uncollected; collected ones are "covered" by trace) ────
    if (dots.isEmpty) return;
    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < dots.length; i++) {
      if (collected.contains(i)) continue;          // hide collected dots
      final d = dots[i];
      // Solid green dot
      dotPaint.color = const Color(0xFF1FCC44);
      canvas.drawCircle(d, 9, dotPaint);
      // Tiny white highlight
      dotPaint.color = Colors.white.withOpacity(0.40);
      canvas.drawCircle(Offset(d.dx - 2, d.dy - 2.5), 3.2, dotPaint);
    }
  }

  // Draws the player's finger strokes as a thick coloured path
  // (grey shadow + dark charcoal on top — same as reference video)
  void _drawTracedStrokes(Canvas canvas, Size size, double strokeW) {
    if (strokes.isEmpty) return;

    // Layer 1: light grey shadow (wider)
    final shadowPaint = Paint()
      ..color       = const Color(0xFFAAAAAA)
      ..style       = PaintingStyle.stroke
      ..strokeWidth = strokeW * 1.28
      ..strokeCap   = StrokeCap.round
      ..strokeJoin  = StrokeJoin.round;

    // Layer 2: dark charcoal (same as reference video traced letter)
    final tracePaint = Paint()
      ..color       = const Color(0xFF00695C)
      ..style       = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap   = StrokeCap.round
      ..strokeJoin  = StrokeJoin.round;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke[0].dx, stroke[0].dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, shadowPaint);
      canvas.drawPath(path, tracePaint);
    }
  }

  @override
  bool shouldRepaint(_LetterPainter o) =>
      o.collected.length != collected.length ||
      o.strokes.length   != strokes.length   ||
      (o.strokes.isNotEmpty && strokes.isNotEmpty &&
       o.strokes.last.length != strokes.last.length) ||
      o.done != done;
}