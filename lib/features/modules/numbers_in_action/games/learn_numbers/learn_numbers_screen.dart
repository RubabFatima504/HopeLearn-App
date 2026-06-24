import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hopelearn/core/services/firestore_service.dart';
import '../../../../../app.dart';

class _NumberData {
  const _NumberData({
    required this.digit,
    required this.nameEn,
    required this.nameUr,
    required this.audioEn,
    required this.audioUr,
  });
  final int digit;
  final String nameEn;
  final String nameUr;
  final String audioEn;
  final String audioUr;
}

const String _base = 'modules/numbers_in_action/learn_numbers/';

const List<_NumberData> _numbers = [
  _NumberData(
    digit: 1,
    nameEn: 'One',
    nameUr: 'ایک',
    audioEn: '${_base}en_1.mp3',
    audioUr: '${_base}ur_1.mp3',
  ),
  _NumberData(
    digit: 2,
    nameEn: 'Two',
    nameUr: 'دو',
    audioEn: '${_base}en_2.mp3',
    audioUr: '${_base}ur_2.mp3',
  ),
  _NumberData(
    digit: 3,
    nameEn: 'Three',
    nameUr: 'تین',
    audioEn: '${_base}en_3.mp3',
    audioUr: '${_base}ur_3.mp3',
  ),
  _NumberData(
    digit: 4,
    nameEn: 'Four',
    nameUr: 'چار',
    audioEn: '${_base}en_4.mp3',
    audioUr: '${_base}ur_4.mp3',
  ),
  _NumberData(
    digit: 5,
    nameEn: 'Five',
    nameUr: 'پانچ',
    audioEn: '${_base}en_5.mp3',
    audioUr: '${_base}ur_5.mp3',
  ),
  _NumberData(
    digit: 6,
    nameEn: 'Six',
    nameUr: 'چھ',
    audioEn: '${_base}en_6.mp3',
    audioUr: '${_base}ur_6.mp3',
  ),
  _NumberData(
    digit: 7,
    nameEn: 'Seven',
    nameUr: 'سات',
    audioEn: '${_base}en_7.mp3',
    audioUr: '${_base}ur_7.mp3',
  ),
  _NumberData(
    digit: 8,
    nameEn: 'Eight',
    nameUr: 'آٹھ',
    audioEn: '${_base}en_8.mp3',
    audioUr: '${_base}ur_8.mp3',
  ),
  _NumberData(
    digit: 9,
    nameEn: 'Nine',
    nameUr: 'نو',
    audioEn: '${_base}en_9.mp3',
    audioUr: '${_base}ur_9.mp3',
  ),
  _NumberData(
    digit: 10,
    nameEn: 'Ten',
    nameUr: 'دس',
    audioEn: '${_base}en_10.mp3',
    audioUr: '${_base}ur_10.mp3',
  ),
];

enum _Phase { intro, choose, correct, wrong }

class LearnNumbersScreen extends StatefulWidget {
  const LearnNumbersScreen({super.key});

  @override
  State<LearnNumbersScreen> createState() => _LearnNumbersScreenState();
}

class _LearnNumbersScreenState extends State<LearnNumbersScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final Random _rng = Random();
  final DateTime _sessionStart = DateTime.now();
  int _round = 0;
  int _stars = 0;
  _Phase _phase = _Phase.intro;

  late List<int> _choices;
  int? _selectedWrong;
  bool _bounceCorrect = false;
  bool _loading = true;

  // Dedicated players — no shared pool, no MediaCodec thrash
  final _numberPlayer = AudioPlayer();
  final _applausePlayer = AudioPlayer();

  late AnimationController _loadBounceCtrl;
  late AnimationController _introScale;
  late AnimationController _slideOutCtrl;
  late AnimationController _correctScale;
  late AnimationController _bounceCtrl;
  late AnimationController _starCtrl;
  late Animation<double> _introScaleAnim;
  late Animation<double> _correctScaleAnim;
  late Animation<double> _bounceAnim;
  late Animation<double> _starAnim;

  _NumberData get _current => _numbers[_round];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setupAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      _loadBounceCtrl.stop();
      setState(() => _loading = false);
      _startRound();
    });
  }

  void _setupAnimations() {
    unawaited(_numberPlayer.setReleaseMode(ReleaseMode.stop));
    unawaited(_applausePlayer.setReleaseMode(ReleaseMode.stop));

    _loadBounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    _introScale = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _introScaleAnim = CurvedAnimation(
      parent: _introScale,
      curve: Curves.elasticOut,
    );

    _slideOutCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _correctScale = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _correctScaleAnim = CurvedAnimation(
      parent: _correctScale,
      curve: Curves.elasticOut,
    );

    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 0.9), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 1),
    ]).animate(_bounceCtrl);

    _starCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _starAnim = CurvedAnimation(parent: _starCtrl, curve: Curves.elasticOut);
  }

  void _buildChoices() {
    final correct = _current.digit;
    final pool = List.generate(10, (i) => i + 1)..remove(correct);
    pool.shuffle(_rng);
    _choices = [correct, ...pool.take(2)]..shuffle(_rng);
  }

  // Clean audio: stop → play → wait for state change (no polling)
  Future<void> _playAudio(String path) async {
    try {
      await _numberPlayer.stop();
      await _numberPlayer.play(AssetSource('audio/$path'));
      await _numberPlayer.onPlayerStateChanged
          .firstWhere(
            (s) => s == PlayerState.completed || s == PlayerState.stopped,
          )
          .timeout(const Duration(seconds: 8));
    } catch (_) {}
  }

  Future<void> _startRound() async {
    _buildChoices();
    if (!mounted) return;
    _slideOutCtrl.value = 0;
    _correctScale.reset();
    _starCtrl.reset();
    setState(() {
      _phase = _Phase.intro;
      _selectedWrong = null;
      _bounceCorrect = false;
    });
    _introScale.forward(from: 0);

    final isUrdu = LanguageScope.of(context).isUrdu;
    await _playAudio(isUrdu ? _current.audioUr : _current.audioEn);
    if (!mounted) return;

    try {
      await _slideOutCtrl.forward(from: 0).orCancel;
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() => _phase = _Phase.choose);
  }

  Future<void> _onChoiceTap(int digit) async {
    if (_phase != _Phase.choose) return;
    final isUrdu = LanguageScope.of(context).isUrdu;

    if (digit == _current.digit) {
      setState(() => _phase = _Phase.correct);
      _correctScale.forward(from: 0);
      _starCtrl.forward(from: 0);

      try {
        await _applausePlayer.play(AssetSource('audio/${_base}applause.wav'));
        await Future.delayed(const Duration(milliseconds: 2500));
        await _applausePlayer.stop();
      } catch (_) {}

      if (!mounted) return;
      setState(() => _stars++);

      if (_round < 9) {
        setState(() => _round++);
        await _startRound();
      } else {
        unawaited(_applausePlayer.play(AssetSource('audio/${_base}win.wav')));
        if (mounted) _showWinDialog(isUrdu);
      }
    } else {
      setState(() {
        _phase = _Phase.wrong;
        _selectedWrong = digit;
        _bounceCorrect = true;
      });
      unawaited(_applausePlayer.play(AssetSource('audio/${_base}wrong.wav')));
      _bounceCtrl.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      setState(() {
        _phase = _Phase.choose;
        _selectedWrong = null;
        _bounceCorrect = false;
      });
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
                    ? 'شاباش! تم نے سب سیکھ لیا!'
                    : 'Amazing! You learned all numbers!',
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
                category: 'learning',
                gameId: 'learn_numbers',
                durationSeconds: DateTime.now()
                    .difference(_sessionStart)
                    .inSeconds,
              );
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              isUrdu ? 'ٹھیک ہے' : 'Done',
              style: GoogleFonts.nunito(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF7B2D8B),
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
      unawaited(_numberPlayer.pause());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_numberPlayer.resume());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _numberPlayer.dispose();
    _applausePlayer.dispose();
    _loadBounceCtrl.dispose();
    _introScale.dispose();
    _slideOutCtrl.dispose();
    _correctScale.dispose();
    _bounceCtrl.dispose();
    _starCtrl.dispose();
    super.dispose();
  }

  Widget _buildLoadingScreen(bool isUrdu) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _loadBounceCtrl,
            builder: (_, child) {
              final t = Curves.easeInOut.transform(_loadBounceCtrl.value);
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
              color: const Color(0xFF7B2D8B),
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
        backgroundColor: const Color(0xFFE8DEFF),
        body: SafeArea(child: _buildLoadingScreen(isUrdu)),
      );
    }

    final name = isUrdu ? _current.nameUr : _current.nameEn;

    return Scaffold(
      backgroundColor: const Color(0xFFE8DEFF),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      unawaited(_numberPlayer.stop());
                      unawaited(_applausePlayer.stop());
                      Navigator.maybePop(context);
                    },
                    child: Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: const BoxDecoration(
                        color: Color(0xFF7B2D8B),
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
                  if (_phase == _Phase.choose || _phase == _Phase.wrong)
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: isUrdu ? 'NotoNastaliqUrdu' : null,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2D2D2D),
                      ),
                    ),
                  const Spacer(),
                  SizedBox(width: 44.r),
                ],
              ),
            ),

            Expanded(child: Center(child: _buildContent(name, isUrdu))),

            Padding(
              padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 24.h),
              child: _StarsRow(
                total: 10,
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
            child: _BigName(name: name, isUrdu: isUrdu),
          ),
        );

      case _Phase.choose:
      case _Phase.wrong:
        return _ChoiceRow(
          choices: _choices,
          correctDigit: _current.digit,
          selectedWrong: _selectedWrong,
          bounceCorrect: _bounceCorrect,
          bounceAnim: _bounceAnim,
          onTap: _onChoiceTap,
        );

      case _Phase.correct:
        return ScaleTransition(
          scale: _correctScaleAnim,
          child: _CorrectRow(
            correctDigit: _current.digit,
            allChoices: _choices,
          ),
        );
    }
  }
}

// ── Big name (intro) ──────────────────────────────────────────────────────────
class _BigName extends StatelessWidget {
  const _BigName({required this.name, required this.isUrdu});
  final String name;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      style: TextStyle(
        fontFamily: isUrdu ? 'NotoNastaliqUrdu' : null,
        fontSize: isUrdu ? 60.sp : 68.sp,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF2D2D2D),
        shadows: const [
          Shadow(color: Colors.white, blurRadius: 12, offset: Offset(0, 0)),
          Shadow(color: Colors.white, blurRadius: 6, offset: Offset(2, 2)),
        ],
      ),
    );
  }
}

// ── Choice row ────────────────────────────────────────────────────────────────
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.choices,
    required this.correctDigit,
    required this.selectedWrong,
    required this.bounceCorrect,
    required this.bounceAnim,
    required this.onTap,
  });

  final List<int> choices;
  final int correctDigit;
  final int? selectedWrong;
  final bool bounceCorrect;
  final Animation<double> bounceAnim;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: choices.map((digit) {
        final isCorrect = digit == correctDigit;
        final isWrong = digit == selectedWrong;

        Widget tile = _ChoiceNumber(
          digit: digit,
          isWrong: isWrong,
          onTap: () => onTap(digit),
        );

        if (isCorrect && bounceCorrect) {
          tile = AnimatedBuilder(
            animation: bounceAnim,
            builder: (_, child) =>
                Transform.scale(scale: bounceAnim.value, child: child),
            child: tile,
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: tile,
        );
      }).toList(),
    );
  }
}

class _ChoiceNumber extends StatelessWidget {
  const _ChoiceNumber({
    required this.digit,
    required this.isWrong,
    required this.onTap,
  });
  final int digit;
  final bool isWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        digit.toString(),
        style: GoogleFonts.nunito(
          fontSize: 66.sp,
          fontWeight: FontWeight.w900,
          color: isWrong ? Colors.red.shade400 : const Color(0xFF22C55E),
          shadows: const [
            Shadow(color: Colors.white, blurRadius: 0, offset: Offset(3, 3)),
            Shadow(color: Colors.white, blurRadius: 0, offset: Offset(-3, -3)),
            Shadow(color: Colors.white, blurRadius: 0, offset: Offset(3, -3)),
            Shadow(color: Colors.white, blurRadius: 0, offset: Offset(-3, 3)),
          ],
        ),
      ),
    );
  }
}

// ── Correct row ───────────────────────────────────────────────────────────────
class _CorrectRow extends StatelessWidget {
  const _CorrectRow({required this.correctDigit, required this.allChoices});
  final int correctDigit;
  final List<int> allChoices;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: allChoices.map((d) {
        final isCorrect = d == correctDigit;
        if (isCorrect) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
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
                        const Color(0xFF22C55E).withValues(alpha: 0.35),
                        const Color(0xFFFFD700).withValues(alpha: 0.18),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                const _ConfettiBurst(),
                Text(
                  d.toString(),
                  style: GoogleFonts.nunito(
                    fontSize: 82.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF22C55E),
                    shadows: [
                      const Shadow(
                        color: Colors.white,
                        blurRadius: 0,
                        offset: Offset(4, 4),
                      ),
                      const Shadow(
                        color: Colors.white,
                        blurRadius: 0,
                        offset: Offset(-4, -4),
                      ),
                      const Shadow(
                        color: Colors.white,
                        blurRadius: 0,
                        offset: Offset(4, -4),
                      ),
                      const Shadow(
                        color: Colors.white,
                        blurRadius: 0,
                        offset: Offset(-4, 4),
                      ),
                      Shadow(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                        blurRadius: 18,
                        offset: Offset.zero,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Opacity(
            opacity: 0.13,
            child: Text(
              d.toString(),
              style: GoogleFonts.nunito(
                fontSize: 66.sp,
                fontWeight: FontWeight.w900,
                color: Colors.grey,
              ),
            ),
          ),
        );
      }).toList(),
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
    final area = 230.r;
    final center = area / 2;

    return SizedBox(
      width: area,
      height: area,
      child: Stack(
        children: List.generate(32, (i) {
          final angle = (i / 32) * 2 * pi + rng.nextDouble() * 0.5;
          final minR = 62.r;
          final maxR = 100.r;
          final radius = minR + rng.nextDouble() * (maxR - minR);
          final cx = center + radius * cos(angle);
          final cy = center + radius * sin(angle);
          final color = _colors[i % _colors.length];

          if (i % 3 == 0) {
            final w = 7.r + rng.nextDouble() * 9.r;
            final h = 3.5.r + rng.nextDouble() * 3.r;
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
                color: color.withValues(alpha: 0.82 + rng.nextDouble() * 0.18),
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
    required this.total,
    required this.filled,
    required this.newlyFilled,
    required this.anim,
  });
  final int total;
  final int filled;
  final int newlyFilled;
  final Animation<double> anim;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: List.generate(total, (i) {
        final isFilled = i < filled;
        final isNew = i == filled - 1 && newlyFilled >= 0;
        final star = Icon(
          isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
          color: isFilled ? const Color(0xFFFFCC00) : Colors.white54,
          size: 28.r,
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
