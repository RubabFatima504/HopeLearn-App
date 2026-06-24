// lib/screens/level_complete_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../audio/audio_manager.dart';
import '../components/wave_painter.dart';
import '../utils/constants.dart';
import '../utils/game_state.dart';
import 'level1_colors_screen.dart';
import 'level2_shapes_screen.dart';
import 'level3_trace_screen.dart';

class LevelCompleteScreen extends StatefulWidget {
  final int level;
  const LevelCompleteScreen({super.key, required this.level});
  @override
  State<LevelCompleteScreen> createState() => _LevelCompleteScreenState();
}

class _LevelCompleteScreenState extends State<LevelCompleteScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double>   _scale, _fade;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
      ..forward();
    _scale = Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _c, curve: Curves.elasticOut));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeIn);
  }

  @override
void dispose() {
  AudioManager.stopApplause(); // 🔴 safety stop
  _c.dispose();
  super.dispose();
}

  @override
  Widget build(BuildContext context) {
    final gs        = context.watch<GameState>();
    final isLast    = widget.level >= 3;
    final nextLevel = widget.level + 1;
    final info      = LevelInfo.forLevel(widget.level);
    final nextInfo  = isLast ? info : LevelInfo.forLevel(nextLevel);

    return Scaffold(
      backgroundColor: nextInfo.bgColor,
      body: AnimatedWaveBg(
        base: nextInfo.bgColor, light: nextInfo.bgLight, dark: nextInfo.bgDark,
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Container(
           width:   270,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
          decoration: BoxDecoration(
            color:        Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Color.fromARGB(255, 247, 199, 27), width: 3),
            boxShadow: [
              BoxShadow(
                color:      Colors.black.withOpacity(0.35),
                blurRadius: 20,
                offset:     const Offset(0, 8),
              ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(isLast ? '🏆' : '🎉',
                        style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 18),
                    Text(
                      isLast ? 'All Done! You\'re Amazing!'
                             : 'Level ${widget.level} Complete!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600,
                          color: Color(0xFF333333)),
                    ),
                    const SizedBox(height: 8),
                    Text('Score: ${gs.score}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500,
                          color: Color(0xFF666666))),
                    const SizedBox(height: 6),
                    Text('Best: ${gs.best}',
                      style: const TextStyle(fontSize: 14, color: Color(0xFF999999))),
                    const SizedBox(height: 8),

                    if (!isLast) ...[
                      _Btn('▶  Next Level', const Color(0xFF43A047), () async {
                        gs.resetForLevel();
                        await AudioManager.stopApplause();

                        AudioManager.resumeBgm();
                        Widget screen;
                        switch (nextLevel) {
                          case 2: screen = const Level2ShapesScreen(); break;
                          default: screen = const Level3TraceScreen();
                        }
                        // Use pushReplacement (not pushAndRemoveUntil with
                        // r.isFirst) — that predicate pops EverydayBasicsScreen
                        // itself, which owns the module's landscape orientation
                        // lock, causing the next screen to build in portrait.
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => ChangeNotifierProvider.value(
                              value: gs,
                              child: screen,
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 12),
                    ],

                    _Btn('🔄  Play Again', const Color(0xFF2196F3), () async {
                      gs.fullReset();
                      await AudioManager.stopApplause();

                      AudioManager.resumeBgm();
                      Widget screen;
                      switch (widget.level) {
                        case 2: screen = const Level2ShapesScreen(); break;
                        case 3: screen = const Level3TraceScreen();  break;
                        default: screen = const Level1ColorsScreen();
                      }
                      // Pop the stale level screen (Level1/2/3) first, THEN
                      // push a fresh one — pushReplacement alone only swaps
                      // out LevelCompleteScreen and leaves the OLD level
                      // screen buried underneath, growing the stack by one
                      // extra dead screen on every replay.
                      final navigator = Navigator.of(context);
                      navigator.pop();
                      navigator.pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider.value(
                            value: gs,
                            child: screen,
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),

                    _Btn('🏠  Home', const Color(0xFFFF6D00), () async {
                      await AudioManager.stopApplause();

                      // Pop back to the ORIGINAL HomeScreen already sitting
                      // in the stack (pushed before the level screen),
                      // instead of pushReplacement — which only swapped out
                      // LevelCompleteScreen and left the level screen
                      // (Level1/2/3) buried underneath. That made HomeScreen's
                      // own back arrow traverse the buried level screen
                      // before reaching EverydayBasicsScreen, instead of
                      // going straight there.
                      // Stack here is always:
                      //   [..., EverydayBasicsScreen, HomeScreen, Level1/2/3Screen, LevelCompleteScreen]
                      // so popping exactly twice removes LevelCompleteScreen
                      // and the level screen, landing cleanly on HomeScreen.
                      final navigator = Navigator.of(context);
                      navigator.pop();
                      navigator.pop();
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final String label; final Color color; final VoidCallback onTap;
  const _Btn(this.label, this.color, this.onTap);
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color, foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 13), elevation: 4,
        ),
        child: Text(label, style: const TextStyle(
            fontSize: 15, fontWeight: FontWeight.w800)),
      ),
    );
  }
}