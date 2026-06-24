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

class LearnEmotionsScreen extends StatefulWidget {
  const LearnEmotionsScreen({super.key});

  @override
  State<LearnEmotionsScreen> createState() => _LearnEmotionsScreenState();
}

class _LearnEmotionsScreenState extends State<LearnEmotionsScreen>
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
  late AnimationController _introScaleCtrl;
  late AnimationController _slideOutCtrl;
  late AnimationController _correctScaleCtrl;
  late AnimationController _starCtrl;

  late Animation<double> _introScaleAnim;
  late Animation<double> _correctScaleAnim;
  late Animation<double> _starAnim;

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

    _introScaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _introScaleAnim = CurvedAnimation(
      parent: _introScaleCtrl,
      curve: Curves.elasticOut,
    );

    _slideOutCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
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
    return [_current, ...others.take(3)]..shuffle(_rng);
  }

  // Clean audio playback: stop → play → wait for complete event (8 s safety net)
  Future<void> _playAudio(String path) async {
    try {
      await _voicePlayer.stop();
      await _voicePlayer.play(AssetSource('audio/$path'));
      await _voicePlayer.onPlayerStateChanged
          .firstWhere((s) =>
              s == PlayerState.completed || s == PlayerState.stopped)
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // TimeoutException or missing file — proceed to next phase
    }
  }

  Future<void> _startRound() async {
    if (!mounted) return;
    final choices = _buildChoices();
    _slideOutCtrl.value = 0;
    _correctScaleCtrl.reset();
    _starCtrl.reset();
    setState(() {
      _phase = _Phase.intro;
      _choices = choices;
    });
    _introScaleCtrl.forward(from: 0);

    final isUrdu = LanguageScope.of(context).isUrdu;
    final audioPath = isUrdu ? _current.learnAudioUr : _current.learnAudioEn;
    await _playAudio(audioPath);
    if (!mounted) return;

    try {
      await _slideOutCtrl.forward(from: 0).orCancel;
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() => _phase = _Phase.choose);
  }

  Future<void> _onChoiceTap(EmotionData chosen) async {
    if (_phase != _Phase.choose) return;

    if (chosen.id != _current.id) {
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
                    ? 'شاباش! تم نے سب جذبات سیکھ لیے!'
                    : 'Amazing! You learned all emotions!',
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
                gameId: 'learn_emotions',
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
    _introScaleCtrl.dispose();
    _slideOutCtrl.dispose();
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
          SizedBox(height: 24.h),
          Text(
            isUrdu ? 'تیار ہو جاو!' : 'Get Ready!',
            style: TextStyle(
              fontFamily: isUrdu ? 'NotoNastaliqUrdu' : null,
              fontSize: isUrdu ? 28.sp : 32.sp,
              fontWeight: FontWeight.w900,
              color: const Color(0xFFE87A0D),
              shadows: const [
                Shadow(color: Colors.white, blurRadius: 0, offset: Offset(2, 2)),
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
                  const Spacer(),
                  if (_phase == _Phase.choose || _phase == _Phase.correct)
                    _EmotionLabel(name: name, isUrdu: isUrdu),
                  const Spacer(),
                  SizedBox(width: 44.r),
                ],
              ),
            ),

            // Main content
            Expanded(child: Center(child: _buildContent(name, isUrdu))),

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
    switch (_phase) {
      case _Phase.intro:
        return AnimatedBuilder(
          animation: _slideOutCtrl,
          builder: (ctx, child) {
            final screenH = MediaQuery.sizeOf(ctx).height;
            return Transform.translate(
              offset: Offset(0, -_slideOutCtrl.value * screenH),
              child: Opacity(
                opacity: (1.0 - _slideOutCtrl.value).clamp(0.0, 1.0),
                child: child,
              ),
            );
          },
          child: ScaleTransition(
            scale: _introScaleAnim,
            child: _BigLabel(name: name, isUrdu: isUrdu),
          ),
        );

      case _Phase.choose:
        return _FaceChoiceRow(choices: _choices, onTap: _onChoiceTap);

      case _Phase.correct:
        return ScaleTransition(
          scale: _correctScaleAnim,
          child: _CorrectFaceRow(correct: _current, allChoices: _choices),
        );
    }
  }
}

// ── Big centered label (intro phase) ─────────────────────────────────────────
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
        fontSize: isUrdu ? 40.sp : 52.sp,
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

// ── Small top label (choose/correct phase) ────────────────────────────────────
class _EmotionLabel extends StatelessWidget {
  const _EmotionLabel({required this.name, required this.isUrdu});
  final String name;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      style: TextStyle(
        fontFamily: isUrdu ? 'NotoNastaliqUrdu' : null,
        fontSize: isUrdu ? 22.sp : 26.sp,
        fontWeight: FontWeight.w900,
        color: const Color(0xFFE87A0D),
        shadows: const [
          Shadow(color: Colors.white, blurRadius: 0, offset: Offset(2, 2)),
          Shadow(color: Colors.white, blurRadius: 0, offset: Offset(-2, -2)),
          Shadow(color: Colors.white, blurRadius: 0, offset: Offset(2, -2)),
          Shadow(color: Colors.white, blurRadius: 0, offset: Offset(-2, 2)),
        ],
      ),
    );
  }
}

// ── 4 face choices row ────────────────────────────────────────────────────────
class _FaceChoiceRow extends StatelessWidget {
  const _FaceChoiceRow({required this.choices, required this.onTap});
  final List<EmotionData> choices;
  final ValueChanged<EmotionData> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: choices.map((e) {
        return GestureDetector(
          onTap: () => onTap(e),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: _FaceSticker(imagePath: e.imagePath, size: 120.r),
          ),
        );
      }).toList(),
    );
  }
}

// ── Correct phase: correct face centered, others faded ───────────────────────
class _CorrectFaceRow extends StatelessWidget {
  const _CorrectFaceRow({required this.correct, required this.allChoices});
  final EmotionData correct;
  final List<EmotionData> allChoices;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: allChoices.map((e) {
        final isCorrect = e.id == correct.id;
        if (isCorrect) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 200.r,
                  height: 200.r,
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
                _FaceSticker(imagePath: e.imagePath, size: 160.r),
              ],
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Opacity(
            opacity: 0.15,
            child: _FaceSticker(imagePath: e.imagePath, size: 120.r),
          ),
        );
      }).toList(),
    );
  }
}

// ── Face sticker (white-outlined image) ──────────────────────────────────────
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
    final rng = Random(42);
    final area = 240.r;
    final center = area / 2;

    return SizedBox(
      width: area,
      height: area,
      child: Stack(
        children: List.generate(36, (i) {
          final angle = (i / 36) * 2 * pi + rng.nextDouble() * 0.5;
          final minR = 70.r;
          final maxR = 108.r;
          final radius = minR + rng.nextDouble() * (maxR - minR);
          final cx = center + radius * cos(angle);
          final cy = center + radius * sin(angle);
          final color = _colors[i % _colors.length];

          if (i % 3 == 0) {
            final w = 8.r + rng.nextDouble() * 10.r;
            final h = 4.r + rng.nextDouble() * 3.r;
            final rot = rng.nextDouble() * pi;
            return Positioned(
              left: cx - w / 2,
              top: cy - h / 2,
              child: Transform.rotate(
                angle: rot,
                child: Container(
                  width: w,
                  height: h,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            );
          }
          final s = 9.r + rng.nextDouble() * 13.r;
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
