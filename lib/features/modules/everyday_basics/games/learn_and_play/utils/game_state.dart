// lib/utils/game_state.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GameState extends ChangeNotifier {
  int _level = 1;
  int _score = 0;
  int _best  = 0;
  int _stars = 0;       // correct answers in current level (max 5 shown)
  bool _muted = false;

  int  get level => _level;
  int  get score => _score;
  int  get best  => _best;
  int  get stars => _stars;
  bool get muted => _muted;
  bool get isLastLevel => _level >= 3;

  void addScore(int pts) {
    _score += pts;
    if (_score > _best) { _best = _score; _saveBest(); }
    notifyListeners();
  }

  void addStar(int maxStars) {
    if (_stars < maxStars) 
    {
      _stars++;
    notifyListeners();
    }
  }

  void nextLevel() {
    if (_level < 3) { _level++; _stars = 0; notifyListeners(); }
  }

  void resetForLevel() { _stars = 0; notifyListeners(); }

  void fullReset() { _level = 1; _score = 0; _stars = 0; notifyListeners(); }

  void toggleMute() { _muted = !_muted; notifyListeners(); }

  GameState() { _loadBest(); }
  Future<void> _loadBest() async {
    final p = await SharedPreferences.getInstance();
    _best = p.getInt('learn_best') ?? 0;
    notifyListeners();
  }
  Future<void> _saveBest() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('learn_best', _best);
  }
}
