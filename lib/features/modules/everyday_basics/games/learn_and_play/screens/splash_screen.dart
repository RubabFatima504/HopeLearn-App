// lib/screens/splash_screen.dart
// Changes:
//  1. Background is plain solid color (no wave) — uses Container(color: ...)
//  2. Title updated to "Learn & Play"
//  3. Loading bar kept as is

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../audio/audio_manager.dart';
import '../utils/constants.dart';
import 'home_screen.dart';
import 'package:provider/provider.dart';
import '../utils/game_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _logoScale, _logoFade, _barWidth, _textFade;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..forward();

    _logoScale = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(parent: _c,
          curve: const Interval(0.0, 0.6, curve: Curves.elasticOut)));
    _logoFade = CurvedAnimation(parent: _c,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn));
    _barWidth = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _c,
          curve: const Interval(0.4, 0.95, curve: Curves.easeInOut)));
    _textFade = CurvedAnimation(parent: _c,
        curve: const Interval(0.55, 1.0, curve: Curves.easeIn));

    Future.delayed(AppDurations.splash, () async {
      if (!mounted) return;
      try { AudioManager.playBgm(); } catch (_) {}
      final gs = context.read<GameState>();
Navigator.of(context).pushReplacement(
  PageRouteBuilder(
    pageBuilder: (_, __, ___) => ChangeNotifierProvider.value(
      value: gs,
      child: const HomeScreen(),
    ),
    transitionsBuilder: (_, a, __, child) =>
        FadeTransition(opacity: a, child: child),
    transitionDuration: const Duration(milliseconds: 500),
  ),
);
    });
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    // Plain solid color — no wave illusion
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 166, 22, 113),  // deep purple matching home
      body: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo card
              FadeTransition(
                opacity: _logoFade,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: Container(
                    width: 160, height: 130,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color:      const Color(0xFF7C4DFF).withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 4,
                        ),
                        BoxShadow(
                          color:      Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset:     const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('🎨🔷✏️',
                              style: TextStyle(fontSize: 32, height: 1.2)),
                          SizedBox(height: 6),
                          Text('LEARN', style: TextStyle(
                            fontSize:   20,
                            fontWeight: FontWeight.w900,
                            color:      Color(0xFF4A148C),
                            letterSpacing: 3,
                          )),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Loading bar
              FadeTransition(
                opacity: _logoFade,
                child: Container(
                  width: 220, height: 14,
                  decoration: BoxDecoration(
                    color:        Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: _barWidth.value,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF8A00),Color(0xFF7B1FA2), Color(0xFF80CBC4)],
                          ),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Title — updated to "Learn & Play"
              FadeTransition(
                opacity: _textFade,
                child: const Text(
                  'Learn & Play',
                  style: TextStyle(
                    fontSize:      32,
                    fontWeight:    FontWeight.w900,
                    color:         Colors.white,
                    letterSpacing: 1.2,
                    shadows: [
                      Shadow(
                        color:      Color(0xFF7C4DFF),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}