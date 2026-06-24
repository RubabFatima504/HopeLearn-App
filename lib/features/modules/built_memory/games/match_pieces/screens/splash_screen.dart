// lib/screens/splash_screen.dart
//
// Animated yellow splash screen matching the reference video opening:
//   • Full yellow wave background (Step 2)
//   • Card logo bounces in with elasticOut
//   • "Memory Match" fades in
//   • Navigates to HomeScreen after 2.6 s
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _logoScale;
  late Animation<double>   _logoFade;
  late Animation<double>   _textFade;

  @override
  void initState() {
    super.initState();
    
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1600),
    )..forward();

    _logoScale = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve:  const Interval(0.0, 0.65, curve: Curves.elasticOut),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _ctrl,
      curve:  const Interval(0.0, 0.35, curve: Curves.easeIn),
    );
    _textFade = CurvedAnimation(
      parent: _ctrl,
      curve:  const Interval(0.5, 1.0, curve: Curves.easeIn),
    );

    Future.delayed(AppDurations.splashTotal, _goHome);
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = LevelConfig.forLevel(1);
    return Scaffold(
      backgroundColor: cfg.bgColor,
      body: Container(
        color: cfg.bgColor,
        child: Center(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo circle
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Container(
                      width:  120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:      Colors.black.withOpacity(0.18),
                            blurRadius: 22,
                            offset:     const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text('🃏',
                            style: TextStyle(fontSize: 60)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                FadeTransition(
                  opacity: _textFade,
                  child: const Text(
                    'Memory Match',
                    style: TextStyle(
                      fontSize:      34,
                      fontWeight:    FontWeight.w900,
                      color:         Colors.white,
                      letterSpacing: 1.5,
                      shadows: [
                        Shadow(
                          color:      Colors.black38,
                          blurRadius: 10,
                          offset:     Offset(2, 3),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: _textFade,
                  child: const Text(
                    'Find all the pairs!',
                    style: TextStyle(
                      fontSize:   16,
                      color:      Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
