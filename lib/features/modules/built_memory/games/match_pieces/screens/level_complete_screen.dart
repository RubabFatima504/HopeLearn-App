// lib/screens/level_complete_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../audio/audio_manager.dart';
import '../utils/constants.dart';
import '../utils/game_state.dart';
import 'game_screen.dart';

class LevelCompleteScreen extends StatefulWidget {
  final int  level;
  final int  score;
  final bool isLastLevel;

  const LevelCompleteScreen({
    super.key,
    required this.level,
    required this.score,
    required this.isLastLevel,
  });

  @override
  State<LevelCompleteScreen> createState() => _LevelCompleteScreenState();
}

class _LevelCompleteScreenState extends State<LevelCompleteScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;
  late Animation<double>   _fade;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _scale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
  }

  @override
  void dispose() { 
   _ctrl.dispose();
   super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final nextLevel = (widget.level + 1).clamp(1, 3);
    final cfg = LevelConfig.forLevel(widget.isLastLevel ? widget.level : nextLevel);

    return Scaffold(
      backgroundColor: cfg.bgColor,
      body: Container(
        color: cfg.bgColor,
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
               child: Container(
          width:   270,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
          decoration: BoxDecoration(
            color:        AppColors.panelWhite,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.panelBorder, width: 3),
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
                    Text(
                      widget.isLastLevel ? '🏆' : '🎉',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      widget.isLastLevel ? 'You Win!' : 'Level ${widget.level} Complete!',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF333333)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Score: ${widget.score}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF666666)),
                    ),
                    const SizedBox(height: 8),

                    // Next Level — pops with true so game_screen knows to advance
                    if (!widget.isLastLevel) ...[
                      _Btn(
                        label: '▶  Next Level',
                        color: const Color.fromARGB(255, 76, 116, 175),
                        onTap: () async {
                          await AudioManager.stopApplause();
                          
                          Navigator.of(context).pop(true);
                        } // Fix #2/#3
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Play Again — always starts fresh from Level 1
                    _Btn(
                      label: '🔄  Play Again',
                      color: const Color.fromARGB(255, 243, 33, 33),
                      onTap: () async {
                        final gs = context.read<GameState>();
                        gs.fullReset();
                        await AudioManager.stopApplause(); // level back to 1
                        AudioManager.resumeBgm();

                        // Pop LevelCompleteScreen + the OLD GameScreen first
                        // (stack is [..., HomeScreen, GameScreen(old),
                        // LevelCompleteScreen]), THEN push a fresh GameScreen.
                        // pushReplacement alone only swapped out
                        // LevelCompleteScreen and left the old GameScreen
                        // buried underneath — harmless once, but it grows the
                        // stack by one extra dead GameScreen on every replay,
                        // and made the back arrow land on a stale screen
                        // instead of HomeScreen.
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        navigator.pushReplacement(
                          MaterialPageRoute(builder: (_) => const GameScreen()),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    _Btn(
                      label: '🏠  Home',
                      color: const Color(0xFF9E9E9E),
                      onTap: () async {
                        final gs = context.read<GameState>();
                        gs.fullReset();
                        await AudioManager.stopApplause();

                        // Pop back to the ORIGINAL HomeScreen that's already
                        // sitting in the stack (pushed before GameScreen),
                        // instead of pushReplacement — which only swapped out
                        // LevelCompleteScreen and left GameScreen buried
                        // underneath, causing the back arrow to traverse
                        // GameScreen -> old HomeScreen -> BuiltMemoryScreen
                        // instead of going straight to BuiltMemoryScreen.
                        // Stack here is always:
                        //   [..., BuiltMemoryScreen, HomeScreen, GameScreen, LevelCompleteScreen]
                        // so popping exactly twice removes LevelCompleteScreen
                        // and GameScreen, landing cleanly on HomeScreen.
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        navigator.pop();
                      },
                    ),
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
  const _Btn({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 13),
          elevation: 4,
        ),
        child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
      ),
    );
  }
}