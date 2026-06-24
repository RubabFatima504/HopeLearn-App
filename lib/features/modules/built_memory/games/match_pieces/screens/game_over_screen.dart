import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../audio/audio_manager.dart';
import '../utils/game_state.dart';
import 'game_screen.dart';

class GameOverScreen extends StatefulWidget {
  final int    score;
  final String reason;
  const GameOverScreen({super.key, required this.score, this.reason = 'Game Over'});
  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 650))..forward();
  }
  @override void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    return Scaffold(
      backgroundColor: const Color(0xFF880E4F),
       body: Center(
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('⏰', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 10),
              Text(widget.reason, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 6),
              const Text('Better luck next time!', style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 20),
              _Row(label: 'Score', value: '${widget.score}'),
              const SizedBox(height: 6),
              _Row(label: 'Best',  value: '${gs.best}'),
              const SizedBox(height: 26),
              _Btn(label: '🔄  Try Again', color: const Color(0xFF4CAF50), onTap: () {
                gs.fullReset(); AudioManager.resumeBgm();
                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const GameScreen()));
              }),
            ]),
          ),
       )
        );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  const _Row({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 15)),
      Text(value,  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
    ]);
  }
}

class _Btn extends StatelessWidget {
  final String label; final Color color; final VoidCallback onTap;
  const _Btn({required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: double.infinity, child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color, foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 12), elevation: 4,
      ),
      child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
    ));
  }
}
