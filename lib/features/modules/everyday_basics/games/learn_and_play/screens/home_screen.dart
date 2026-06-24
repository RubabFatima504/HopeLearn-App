// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../audio/audio_manager.dart';
import '../game/tts_service.dart';
import '../utils/constants.dart';
import '../utils/game_state.dart';
import 'level1_colors_screen.dart';
import 'level2_shapes_screen.dart';
import 'level3_trace_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _fade, _slide;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    try { AudioManager.playBgm(); } catch (_) {}
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
    _fade  = CurvedAnimation(parent: _c, curve: Curves.easeIn);
    _slide = Tween<double>(begin: 40, end: 0)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end:   Alignment.bottomRight,
            colors: [
              Color.fromARGB(255, 112, 11, 62),
              Color.fromARGB(255, 166, 22, 113),
              Color.fromARGB(255, 209, 12, 147),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              AnimatedBuilder(
                animation: _c,
                builder: (_, __) => Opacity(
                  opacity: _fade.value,
                  child: Transform.translate(
                    offset: Offset(0, _slide.value),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        const Text(
                          'Learn & Play',
                          style: TextStyle(
                            fontSize:      42,
                            fontWeight:    FontWeight.w900,
                            color:         Colors.white,
                            letterSpacing: 1.5,
                            shadows: [
                              Shadow(color: Color(0xFF7C4DFF), blurRadius: 24),
                              Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '⭐ ⭐ ⭐',
                          style: TextStyle(fontSize: 22, letterSpacing: 6),
                        ),
                        const SizedBox(height: 28),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _LevelCard(
                                  info: LevelInfo.all[0],
                                  onTap: () => _go(1),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFFFF8A00), Color(0xFFE53935)],
                                  ),
                                  glowColor: const Color(0xFFFF8A00),
                                ),
                                _LevelCard(
                                  info: LevelInfo.all[1],
                                  onTap: () => _go(2),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFF7B1FA2), Color(0xFF4A148C)],
                                  ),
                                  glowColor: const Color(0xFFCE93D8),
                                ),
                                _LevelCard(
                                  info: LevelInfo.all[2],
                                  onTap: () => _go(3),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFF00695C), Color(0xFF1565C0)],
                                  ),
                                  glowColor: const Color(0xFF80CBC4),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Back arrow — pops directly to EverydayBasicsScreen.
              // Chain is EverydayBasicsScreen --push--> SplashScreen
              // --pushReplacement--> HomeScreen, so SplashScreen already
              // replaced itself out of the stack. A single pop() here lands
              // straight on EverydayBasicsScreen, same pattern as Match
              // Pieces' HomeScreen back arrow.
              Positioned(
                top: 10,
                left: 16,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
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
        ),
      ),
    );
  }

  // ✅ FIX 2: Read GameState BEFORE any await so context is still valid.
  //    Also removed the 900ms delay before navigation — TtsService.speak()
  //    is non-blocking (fire-and-forget), so navigation can happen immediately.
  // Speak the level title fully BEFORE navigating, so it isn't cut off
  // when the level screen takes over (flutter_tts' speak() Future resolves
  // once the engine accepts the request — not once audio finishes playing —
  // so we add a short buffer matched to how long a short title takes to say).
  Future<void> _go(int level) async {
    // Read GameState synchronously — no await before this line
    final gs = context.read<GameState>();
    gs.fullReset();

    final title = LevelInfo.forLevel(level).title;
    await TtsService.instance.speak(title);
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;

    Widget screen;
    switch (level) {
      case 1:  screen = const Level1ColorsScreen(); break;
      case 2:  screen = const Level2ShapesScreen(); break;
      default: screen = const Level3TraceScreen();
    }
   Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider.value(
        value: gs,
        child: screen,
      ),
    ));
  }
}

// ── Level card ────────────────────────────────────────────────────────────────
class _LevelCard extends StatefulWidget {
  final LevelInfo      info;
  final VoidCallback   onTap;
  final LinearGradient gradient;
  final Color          glowColor;

  const _LevelCard({
    required this.info,
    required this.onTap,
    required this.gradient,
    required this.glowColor,
  });

  @override
  State<_LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<_LevelCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 130));
    _scale = Tween<double>(begin: 1.0, end: 0.93)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) => _c.forward(),
      onTapUp:     (_) { _c.reverse(); widget.onTap(); },
      onTapCancel: ()  => _c.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width:  220,
          height: double.infinity,
          constraints: const BoxConstraints(maxHeight: 300),
          decoration: BoxDecoration(
            gradient:     widget.gradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color:       widget.glowColor.withOpacity(0.45),
                blurRadius:  24,
                spreadRadius: 2,
                offset:      const Offset(0, 6),
              ),
              BoxShadow(
                color:      Colors.black.withOpacity(0.40),
                blurRadius: 12,
                offset:     const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: -20, right: -20,
                child: Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.06),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment:  MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.35), width: 2.5),
                      ),
                      child: Center(
                        child: Text(widget.info.emoji,
                            style: const TextStyle(fontSize: 44)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        widget.info.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize:   18,
                          color:      Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_arrow_rounded,
                              color: Colors.white, size: 18),
                          SizedBox(width: 4),
                          Text('Play', style: TextStyle(
                            color:      Colors.white,
                            fontSize:   14,
                            fontWeight: FontWeight.w800,
                          )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}