import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';
import '../../../../../app.dart';
import '../../models/emotion_data.dart';

const String _sharedAudio = 'modules/numbers_in_action/learn_numbers/';

enum _Phase { intro, choose, correct }

class MatchEmotionsScreen extends StatefulWidget {
  const MatchEmotionsScreen({super.key});

  @override
  State<MatchEmotionsScreen> createState() => _MatchEmotionsScreenState();
}

class _MatchEmotionsScreenState extends State<MatchEmotionsScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final Random _rng = Random();
  final DateTime _sessionStart = DateTime.now();

  late List<EmotionData> _order;
  int _round = 0;
  int _stars = 0;
  _Phase _phase = _Phase.intro;

  late List<EmotionData> _choices;
  bool _loading = true;

  // Dedicated players — no shared pool, no race conditions
  final _voicePlayer = AudioPlayer();
  final _applausePlayer = AudioPlayer();

  late AnimationController _bounceCtrl;
  late AnimationController _textSlideCtrl;
  late AnimationController _choicesEnterCtrl;
  late AnimationController _correctScaleCtrl;
  late AnimationController _starCtrl;

  late Animation<double> _correctScaleAnim;
  late Animation<double> _starAnim;
  late Animation<Offset> _textSlideAnim;
  late Animation<double> _choicesEnterAnim;

  EmotionData get _current => _order[_round];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _order = [...EmotionData.all]..shuffle(_rng);
    _setupAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // 1.5 s minimum loading screen — no heavy preloading to avoid frame drops
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      _bounceCtrl.stop();
      setState(() => _loading = false);
      _startRound();
    });
  }

  void _setupAnimations() {
    unawaited(_voicePlayer.setReleaseMode(ReleaseMode.stop));
    unawaited(_applausePlayer.setReleaseMode(ReleaseMode.stop));

    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    _textSlideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _textSlideAnim = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -3),
    ).animate(CurvedAnimation(parent: _textSlideCtrl, curve: Curves.easeIn));

    _choicesEnterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _choicesEnterAnim = CurvedAnimation(
      parent: _choicesEnterCtrl,
      curve: Curves.easeOut,
    );

    _correctScaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _correctScaleAnim = CurvedAnimation(
      parent: _correctScaleCtrl,
      curve: Curves.elasticOut,
    );

    _starCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _starAnim = CurvedAnimation(parent: _starCtrl, curve: Curves.elasticOut);
  }

  List<EmotionData> _buildChoices() {
    final others = EmotionData.all.where((e) => e.id != _current.id).toList()
      ..shuffle(_rng);
    return [_current, ...others.take(2)]..shuffle(_rng);
  }

  // Clean audio playback: stop → play → wait for complete event (8 s safety net)
  Future<void> _playAudio(String path) async {
    try {
      await _voicePlayer.stop();
      await _voicePlayer.play(AssetSource('audio/$path'));
      await _voicePlayer.onPlayerStateChanged
          .firstWhere(
            (s) => s == PlayerState.completed || s == PlayerState.stopped,
          )
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // TimeoutException or missing file — proceed to next phase
    }
  }

  Future<void> _startRound() async {
    if (!mounted) return;
    final choices = _buildChoices();
    _textSlideCtrl.value = 0;
    _choicesEnterCtrl.value = 0;
    _correctScaleCtrl.reset();
    _starCtrl.reset();
    setState(() {
      _phase = _Phase.intro;
      _choices = choices;
    });

    final isUrdu = LanguageScope.of(context).isUrdu;
    final audioPath = isUrdu ? _current.matchAudioUr : _current.matchAudioEn;
    await _playAudio(audioPath);
    if (!mounted) return;

    try {
      await _textSlideCtrl.forward(from: 0).orCancel;
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() => _phase = _Phase.choose);
    _choicesEnterCtrl.forward(from: 0);
  }

  // [dropped] is the right-side target face the user dragged onto
  Future<void> _onDrop(EmotionData dropped) async {
    if (_phase != _Phase.choose) return;

    if (dropped.id != _current.id) {
      // Fire-and-forget wrong sound — don't block game flow
      unawaited(
        _applausePlayer.play(AssetSource('audio/${_sharedAudio}wrong.wav')),
      );
      return;
    }

    setState(() {
      _phase = _Phase.correct;
      _stars++;
    });
    _correctScaleCtrl.forward(from: 0);
    _starCtrl.forward(from: 0);

    try {
      await _applausePlayer.play(
        AssetSource('audio/${_sharedAudio}applause.wav'),
      );
      await Future.delayed(const Duration(milliseconds: 2500));
      await _applausePlayer.stop();
    } catch (_) {}

    if (!mounted) return;

    if (_round < 9) {
      setState(() => _round++);
      await _startRound();
    } else {
      unawaited(
        _applausePlayer.play(AssetSource('audio/${_sharedAudio}win.wav')),
      );
      if (mounted) _showWinDialog(LanguageScope.of(context).isUrdu);
    }
  }

  void _showWinDialog(bool isUrdu) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🎉', style: TextStyle(fontSize: 36.sp)),
              SizedBox(height: 8.h),
              Text(
                isUrdu
                    ? 'شاباش! تم نے سب جذبات ملا لیے!'
                    : 'Amazing! You matched all emotions!',
                style: GoogleFonts.nunito(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              FirestoreService.saveSession(
                category: 'comm',
                gameId: 'match_emotions',
                durationSeconds:
                    DateTime.now().difference(_sessionStart).inSeconds,
              );
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              isUrdu ? 'ٹھیک ہے' : 'Done',
              style: GoogleFonts.nunito(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFE87A0D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      unawaited(_voicePlayer.pause());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_voicePlayer.resume());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _voicePlayer.dispose();
    _applausePlayer.dispose();
    _bounceCtrl.dispose();
    _textSlideCtrl.dispose();
    _choicesEnterCtrl.dispose();
    _correctScaleCtrl.dispose();
    _starCtrl.dispose();
    super.dispose();
  }

  Widget _buildLoadingScreen(bool isUrdu) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _bounceCtrl,
            builder: (_, child) {
              final t = Curves.easeInOut.transform(_bounceCtrl.value);
              return Transform.translate(
                offset: Offset(0, -28.h * t),
                child: Transform.scale(scale: 1.0 + 0.18 * t, child: child),
              );
            },
            child: Text('😊', style: TextStyle(fontSize: 72.sp)),
          ),
          SizedBox(height: 20.h),
          Text(
            isUrdu ? 'تیار ہو جاو!' : 'Get Ready!',
            style: TextStyle(
              fontFamily: isUrdu ? 'NotoNastaliqUrdu' : null,
              fontSize: isUrdu ? 28.sp : 32.sp,
              fontWeight: FontWeight.w900,
              color: const Color(0xFFE87A0D),
              shadows: const [
                Shadow(
                  color: Colors.white,
                  blurRadius: 0,
                  offset: Offset(2, 2),
                ),
                Shadow(
                  color: Colors.white,
                  blurRadius: 0,
                  offset: Offset(-2, -2),
                ),
                Shadow(
                  color: Colors.white,
                  blurRadius: 0,
                  offset: Offset(2, -2),
                ),
                Shadow(
                  color: Colors.white,
                  blurRadius: 0,
                  offset: Offset(-2, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = LanguageScope.of(context).isUrdu;

    if (_loading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5CC4D),
        body: SafeArea(child: _buildLoadingScreen(isUrdu)),
      );
    }

    final name = isUrdu ? _current.nameUr : _current.nameEn;

    return Scaffold(
      backgroundColor: const Color(0xFFF5CC4D),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      unawaited(_voicePlayer.stop());
                      unawaited(_applausePlayer.stop());
                      Navigator.maybePop(context);
                    },
                    child: Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE87A0D),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.pause_rounded,
                        color: Colors.white,
                        size: 24.r,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main content
            Expanded(child: _buildContent(name, isUrdu)),

            // Stars
            Padding(
              padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 24.h),
              child: _StarsRow(
                filled: _stars,
                newlyFilled: _phase == _Phase.correct ? _stars : -1,
                anim: _starAnim,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(String name, bool isUrdu) {
    return Row(
      children: [
        // ── Left panel: draggable face ───────────────────────────────────────
        Expanded(flex: 5, child: Center(child: _buildLeftFace())),

        // ── Dashed divider ───────────────────────────────────────────────────
        CustomPaint(
          size: Size(1.w, double.infinity),
          painter: _DashedLinePainter(),
        ),

        // ── Right panel: text (intro) or choices (choose/correct) ────────────
        Expanded(flex: 5, child: _buildRightPanel(name, isUrdu)),
      ],
    );
  }

  Widget _buildLeftFace() {
    if (_phase == _Phase.correct) {
      return ScaleTransition(
        scale: _correctScaleAnim,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 180.r,
              height: 180.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFE87A0D).withValues(alpha: 0.25),
                    const Color(0xFFFFD700).withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const _ConfettiBurst(),
            _FaceSticker(imagePath: _current.imagePath, size: 130.r),
          ],
        ),
      );
    }

    final face = _FaceSticker(imagePath: _current.imagePath, size: 110.r);

    if (_phase == _Phase.intro) {
      return _DashedCircle(child: face);
    }

    // choose phase — draggable
    return Draggable<EmotionData>(
      data: _current,
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(
          opacity: 0.85,
          child: _FaceSticker(imagePath: _current.imagePath, size: 110.r),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.35,
        child: _DashedCircle(child: face),
      ),
      child: _DashedCircle(child: face),
    );
  }

  Widget _buildRightPanel(String name, bool isUrdu) {
    if (_phase == _Phase.intro) {
      return Center(
        child: SlideTransition(
          position: _textSlideAnim,
          child: _BigLabel(name: name, isUrdu: isUrdu),
        ),
      );
    }

    if (_phase == _Phase.choose) {
      return FadeTransition(
        opacity: _choicesEnterAnim,
        child: _ChoiceColumn(choices: _choices, onDrop: _onDrop),
      );
    }

    // correct phase
    return ScaleTransition(
      scale: _correctScaleAnim,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 180.r,
              height: 180.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFE87A0D).withValues(alpha: 0.25),
                    const Color(0xFFFFD700).withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const _ConfettiBurst(),
            _FaceSticker(imagePath: _current.imagePath, size: 130.r),
          ],
        ),
      ),
    );
  }
}

// ── Dashed circle around draggable face ───────────────────────────────────────
class _DashedCircle extends StatelessWidget {
  const _DashedCircle({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedCirclePainter(),
      child: Padding(padding: EdgeInsets.all(12.r), child: child),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE87A0D).withValues(alpha: 0.5)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;
    const dashCount = 20;
    const gapFraction = 0.4;

    for (var i = 0; i < dashCount; i++) {
      final startAngle =
          (i / dashCount) * 2 * pi + (gapFraction * pi / dashCount);
      final sweepAngle = (1 - gapFraction) * (2 * pi / dashCount);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Dashed vertical divider ───────────────────────────────────────────────────
class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE87A0D).withValues(alpha: 0.4)
      ..strokeWidth = 1.5;

    const dashH = 8.0;
    const gapH = 6.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(0, y + dashH), paint);
      y += dashH + gapH;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── 3 stacked DragTargets on right ───────────────────────────────────────────
class _ChoiceColumn extends StatelessWidget {
  const _ChoiceColumn({required this.choices, required this.onDrop});
  final List<EmotionData> choices;
  final ValueChanged<EmotionData> onDrop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = 16.h;
        final faceSize = ((constraints.maxHeight - 2 * gap) / 3).clamp(
          50.0,
          88.r,
        );

        Widget buildTarget(EmotionData e) {
          return DragTarget<EmotionData>(
            onWillAcceptWithDetails: (_) => true,
            onAcceptWithDetails: (_) => onDrop(e),
            builder: (context, candidateData, _) {
              final isHovering = candidateData.isNotEmpty;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: isHovering
                      ? [
                          BoxShadow(
                            color: const Color(
                              0xFFE87A0D,
                            ).withValues(alpha: 0.5),
                            blurRadius: 16,
                            spreadRadius: 4,
                          ),
                        ]
                      : null,
                ),
                child: Transform.scale(
                  scale: isHovering ? 1.1 : 1.0,
                  child: _FaceSticker(imagePath: e.imagePath, size: faceSize),
                ),
              );
            },
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildTarget(choices[0]),
            SizedBox(height: gap),
            buildTarget(choices[1]),
            SizedBox(height: gap),
            buildTarget(choices[2]),
          ],
        );
      },
    );
  }
}

// ── Big label ─────────────────────────────────────────────────────────────────
class _BigLabel extends StatelessWidget {
  const _BigLabel({required this.name, required this.isUrdu});
  final String name;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      style: TextStyle(
        fontFamily: isUrdu ? 'NotoNastaliqUrdu' : null,
        fontSize: isUrdu ? 34.sp : 40.sp,
        fontWeight: FontWeight.w900,
        color: const Color(0xFFE87A0D),
        shadows: const [
          Shadow(color: Colors.white, blurRadius: 0, offset: Offset(3, 3)),
          Shadow(color: Colors.white, blurRadius: 0, offset: Offset(-3, -3)),
          Shadow(color: Colors.white, blurRadius: 0, offset: Offset(3, -3)),
          Shadow(color: Colors.white, blurRadius: 0, offset: Offset(-3, 3)),
          Shadow(color: Colors.white, blurRadius: 8),
        ],
      ),
    );
  }
}

// ── Face sticker ──────────────────────────────────────────────────────────────
class _FaceSticker extends StatelessWidget {
  const _FaceSticker({required this.imagePath, required this.size});
  final String imagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.9),
            blurRadius: 0,
            spreadRadius: 4,
          ),
        ],
      ),
      child: ClipOval(child: Image.asset(imagePath, fit: BoxFit.cover)),
    );
  }
}

// ── Confetti burst ────────────────────────────────────────────────────────────
class _ConfettiBurst extends StatelessWidget {
  const _ConfettiBurst();

  static const _colors = [
    Color(0xFFFFD700),
    Color(0xFFFF6B9D),
    Color(0xFF4ECDC4),
    Color(0xFFFF8C42),
    Color(0xFF6BCB77),
    Color(0xFF4D96FF),
    Color(0xFFFF3366),
    Color(0xFFFFE66D),
    Color(0xFFB388FF),
    Color(0xFF00E5FF),
    Color(0xFFFFA07A),
    Color(0xFF98FB98),
  ];

  @override
  Widget build(BuildContext context) {
    final rng = Random(99);
    final area = 240.r;
    final center = area / 2;

    return SizedBox(
      width: area,
      height: area,
      child: Stack(
        children: List.generate(36, (i) {
          final angle = (i / 36) * 2 * pi + rng.nextDouble() * 0.5;
          final minR = 65.r;
          final maxR = 105.r;
          final radius = minR + rng.nextDouble() * (maxR - minR);
          final cx = center + radius * cos(angle);
          final cy = center + radius * sin(angle);
          final color = _colors[i % _colors.length];

          if (i % 4 == 0) {
            final s = 10.r + rng.nextDouble() * 10.r;
            final rot = rng.nextDouble() * pi;
            return Positioned(
              left: cx - s / 2,
              top: cy - s / 2,
              child: Transform.rotate(
                angle: rot,
                child: Container(
                  width: s,
                  height: s,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            );
          }
          final s = 8.r + rng.nextDouble() * 12.r;
          return Positioned(
            left: cx - s / 2,
            top: cy - s / 2,
            child: Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.85 + rng.nextDouble() * 0.15),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Stars row ─────────────────────────────────────────────────────────────────
class _StarsRow extends StatelessWidget {
  const _StarsRow({
    required this.filled,
    required this.newlyFilled,
    required this.anim,
  });
  final int filled;
  final int newlyFilled;
  final Animation<double> anim;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: List.generate(10, (i) {
        final isFilled = i < filled;
        final isNew = i == filled - 1 && newlyFilled >= 0;
        final star = Icon(
          isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
          color: isFilled ? const Color(0xFFFFCC00) : Colors.white54,
          size: 26.r,
        );
        if (isNew) {
          return AnimatedBuilder(
            animation: anim,
            builder: (_, child) =>
                Transform.scale(scale: anim.value, child: child),
            child: star,
          );
        }
        return star;
      }),
    );
  }
}
