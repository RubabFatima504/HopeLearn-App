// lib/screens/home_screen.dart  — v2
//
// Change #1: removed "Best score" text, removed Sound button,
//            everything centre-aligned, bigger hero image
// Change #6: title styled with fontSize:48, FontWeight.w900, white,
//            shadow(black 0.5 alpha, blurRadius:12, offset(0,4)),
//            letterSpacing:1.5  — exactly as shown in uploaded image
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../audio/audio_manager.dart';
import '../game/tts_service.dart';
import '../utils/constants.dart';
import '../utils/game_state.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _logoCtrl;
  late Animation<double>   _logoScale;
  late Animation<double>   _titleScale;   // ScaleTransition for title (change #6)
  late Animation<double>   _btnFade;

  @override
  void initState() {
    super.initState();
    AudioManager.playBgm();
    // Speak the game title when home screen appears (change #2)
    Future.delayed(const Duration(milliseconds: 600), () {
      TtsService.instance.speak('Memory Match');
    });

    _logoCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl,
          curve: const Interval(0.0, 0.6, curve: Curves.elasticOut)));

    _titleScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl,
          curve: const Interval(0.3, 0.8, curve: Curves.easeOutBack)));

    _btnFade = CurvedAnimation(parent: _logoCtrl,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn));
  }

  @override
  void dispose() { 
    _logoCtrl.dispose(); 
  super.dispose(); 
  }

  @override
  Widget build(BuildContext context) {
    final gs  = context.watch<GameState>();
    final cfg = LevelConfig.forLevel(1);

    return Scaffold(
      backgroundColor: cfg.bgColor,
     body: Stack(
     children: [
     Container(
        color: cfg.bgColor,
        child: SafeArea(
          child: Center(                          // ← centred (change #1)
            child: AnimatedBuilder(
              animation: _logoCtrl,
              builder: (_, __) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  // ── Hero image (bigger, change #1) ──────────────────────
                  ScaleTransition(
                    scale: _logoScale,
                    child: _HeroImage(),
                  ),

                  const SizedBox(height: 22),

                  // ── Title — styled per change #6 ────────────────────────
                  ScaleTransition(
                    scale: _titleScale,
                    child: Column(
                      children: [
                        Text(
                          'Memory Match',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize:      46,           // change #6
                            fontWeight:    FontWeight.w900,
                            color:         Colors.white,
                            letterSpacing: 1.5,          // change #6
                            shadows: [
                              Shadow(
                                color:      Colors.black.withOpacity(0.5), // change #6
                                blurRadius: 12,
                                offset:     const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Find all the pairs!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize:   15,
                            color:      Colors.white70,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Play button (centred, change #1) ────────────────────
                  FadeTransition(
                    opacity: _btnFade,
                    child: _PlayButton(
                      onTap: () {
                        gs.fullReset();
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const GameScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 16,
      child: GestureDetector(
      onTap: () async {
      Navigator.of(context).pop();
    },
      child: Container(
       padding: const EdgeInsets.all(8),
       decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: Colors.white,
        size: 20,
      ),
    ),
  ),
),
     ],
     ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero image — bigger card/brain image replacing the old 🃏 emoji (change #1)
// Uses a painted custom graphic so no image asset is needed.
// ─────────────────────────────────────────────────────────────────────────────
class _HeroImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width:  160,
      height: 160,
      decoration: BoxDecoration(
        color:  Colors.white.withOpacity(0.92),
        shape:  BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withOpacity(0.22),
            blurRadius: 28,
            offset:     const Offset(0, 8),
          ),
          BoxShadow(
            color:      AppColors.bgYellowDark.withOpacity(0.4),
            blurRadius: 40,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size:    const Size(110, 110),
          painter: _CardStackPainter(),
        ),
      ),
    );
  }
}

/// Paints two overlapping stylised memory cards as the hero graphic.
class _CardStackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadow = Paint()
      ..color      = Colors.black.withOpacity(0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // ── Back card (slightly rotated) ─────────────────────────────────────
    canvas.save();
    canvas.translate(w * 0.55, h * 0.50);
    canvas.rotate(0.25);
    final backRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.58, height: h * 0.72),
      const Radius.circular(10),
    );
    canvas.drawRRect(backRect, shadow);
    canvas.drawRRect(backRect, Paint()..color = const Color(0xFF9E9E9E));
    // dots on back card
    final dotP = Paint()..color = Colors.white.withOpacity(0.25);
    for (int i = -1; i <= 1; i++) {
      for (int j = -2; j <= 2; j++) {
        canvas.drawCircle(Offset(i * 9.0, j * 9.0), 2.0, dotP);
      }
    }
    // "?" on back
    final tp = TextPainter(
      text: TextSpan(text: '?', style: TextStyle(
        fontSize: w * 0.22, color: Colors.white.withOpacity(0.6), fontWeight: FontWeight.w900)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();

    // ── Front card (centred, showing star) ───────────────────────────────
    canvas.save();
    canvas.translate(w * 0.42, h * 0.48);
    canvas.rotate(-0.18);
    final frontRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.60, height: h * 0.74),
      const Radius.circular(10),
    );
    canvas.drawRRect(frontRect, shadow);
    canvas.drawRRect(frontRect, Paint()..color = const Color(0xFFFFFDE7));
    // border
    canvas.drawRRect(frontRect, Paint()
      ..color       = const Color(0xFFFFCC00)
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 3);
    // star emoji on front
    final ep = TextPainter(
      text: const TextSpan(text: '⭐', style: TextStyle(fontSize: 36)),
      textDirection: TextDirection.ltr,
    )..layout();
    ep.paint(canvas, Offset(-ep.width / 2, -ep.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Play button — bold, centred
// ─────────────────────────────────────────────────────────────────────────────
class _PlayButton extends StatelessWidget {
  final VoidCallback onTap;
  const _PlayButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width:   220,
        height:  58,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFCC00), Color(0xFFFFCC00)],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color:      const Color(0xFFFFCC00).withOpacity(0.5),
              blurRadius: 18,
              offset:     const Offset(0, 6),
            ),
          ],
        ),
        child: const Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30),
              SizedBox(width: 8),
              Text('PLAY', style: TextStyle(
                fontSize:      20,
                fontWeight:    FontWeight.w900,
                color:         Colors.white,
                letterSpacing: 2.0,
                shadows: [Shadow(color: Colors.black26, blurRadius: 4)],
              )),
            ],
          ),
        ),
      ),
    );
  }
}
