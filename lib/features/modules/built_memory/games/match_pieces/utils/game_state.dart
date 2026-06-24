// lib/utils/game_state.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GameState extends ChangeNotifier {
  // ── Score ──────────────────────────────────────────────────────────────────
  int _score = 0;
  int _best  = 0;
  int get score => _score;
  int get best  => _best;

  void addScore(int pts) {
    _score += pts;
    if (_score > _best) { _best = _score; _saveBest(); }
    notifyListeners();
  }

  // ── Level ──────────────────────────────────────────────────────────────────
  int _level = 1;
  int get level => _level;
  bool get isLastLevel => _level >= 3;

  void nextLevel() {
    if (_level < 3) { _level++; notifyListeners(); }
  }

  // ── Mute ───────────────────────────────────────────────────────────────────
  bool _muted = false;
  bool get muted => _muted;
  void toggleMute() { _muted = !_muted; notifyListeners(); }

  // ── Full reset ─────────────────────────────────────────────────────────────
  void fullReset() {
    _score = 0; _level = 1; notifyListeners();
  }

  void resetForNextLevel() { notifyListeners(); }

  // ── Persistence ────────────────────────────────────────────────────────────
  GameState() { _loadBest(); }

  Future<void> _loadBest() async {
    final p = await SharedPreferences.getInstance();
    _best = p.getInt('best_score') ?? 0;
    notifyListeners();
  }

  Future<void> _saveBest() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('best_score', _best);
  }
}
