// lib/game/game_controller.dart
//
// Step 10 — Game logic rewrite:
//   • Lives system (fill a star on correct match, record wrong on mismatch)
//   • Tracks firstFlipped / secondFlipped for pair matching
//   • Returns typed FlipResult so the UI can react correctly
//   • Pure Dart ChangeNotifier — no widgets, no Flame

import 'package:flutter/foundation.dart';
import '../utils/constants.dart';
import 'card_model.dart';

// What the UI receives after each tap
enum FlipResult {
  flipped,      // First card of pair revealed — wait for second
  matched,      // Both cards match → animate fly-together + confetti
  mismatched,   // Cards don't match → shake + hide after peek delay
  ignored,      // Tap rejected (card busy / already matched / board locked)
}

class GameController extends ChangeNotifier {
  // ── Board state ────────────────────────────────────────────────────────────
  List<CardModel> _cards = [];
  List<CardModel> get cards => List.unmodifiable(_cards);

  int _cols = 4;
  int _rows = 2;
  int get cols => _cols;
  int get rows => _rows;

  // ── Flip tracking ──────────────────────────────────────────────────────────
  CardModel? _firstFlipped;
  bool       _locked = false;  // true while mismatch animation runs

  // ── Stats ──────────────────────────────────────────────────────────────────
  int _matchesMade = 0;
  int get matchesMade  => _matchesMade;
  int get totalPairs   => (_cols * _rows) ~/ 2;
  bool get isComplete  => _matchesMade >= totalPairs;

  // Last matched pair (used for fly-together animation)
  CardModel? lastMatchA;
  CardModel? lastMatchB;

  // Points for last successful match
  int lastPoints = 0;
  static const int _basePoints    = 100;
  static const int _effortBonus   = 20;  // bonus if found within first half of pairs

  // ── Build a fresh board ────────────────────────────────────────────────────
  void buildBoard(LevelConfig cfg) {
    _cols         = cfg.cols;
    _rows         = cfg.rows;
    _matchesMade  = 0;
    _firstFlipped = null;
    _locked       = false;
    lastMatchA    = null;
    lastMatchB    = null;

    final items = GameItems.pickRandom(cfg.totalPairs);

    // Create pairs then shuffle into final positions
    final raw = <CardModel>[];
    for (int i = 0; i < items.length; i++) {
      raw.add(CardModel(index: 0, item: items[i], pairId: i));
      raw.add(CardModel(index: 0, item: items[i], pairId: i));
    }
    raw.shuffle();

    _cards = List.generate(
      raw.length,
      (i) => CardModel(index: i, item: raw[i].item, pairId: raw[i].pairId),
    );

    notifyListeners();
  }

  // ── Core flip ──────────────────────────────────────────────────────────────
  FlipResult flipCard(int index) {
    if (_locked) return FlipResult.ignored;

    final card = _cards[index];
    if (card.isMatched)  return FlipResult.ignored;
    if (card.isFaceUp)   return FlipResult.ignored;

    card.isFaceUp = true;
    notifyListeners();

    if (_firstFlipped == null) {
      _firstFlipped = card;
      return FlipResult.flipped;           // waiting for second card
    }

    // Second card tapped
    final first = _firstFlipped!;
    _firstFlipped = null;

    if (first.pairId == card.pairId) {
      // ── Correct match ──────────────────────────────────────────────────────
      first.isMatched = true;
      card.isMatched  = true;
      _matchesMade++;

      lastMatchA  = first;
      lastMatchB  = card;
      lastPoints  = (_matchesMade <= totalPairs ~/ 2)
          ? _basePoints + _effortBonus
          : _basePoints;

      notifyListeners();
      return FlipResult.matched;

    } else {
      // ── Mismatch ───────────────────────────────────────────────────────────
      // Board locked; UI calls hideUnmatched() after the peek delay
      _locked = true;
      notifyListeners();
      return FlipResult.mismatched;
    }
  }

  /// Called by UI after the mismatch "peek" delay expires.
  void hideUnmatched() {
    for (final c in _cards) {
      if (c.isFaceUp && !c.isMatched) c.isFaceUp = false;
    }
    _firstFlipped = null;
    _locked       = false;
    notifyListeners();
  }

  /// Quick peek — briefly reveal all cards (hint / dev tool).
  Future<void> peekAll(Duration duration) async {
    _locked = true;
    for (final c in _cards) { if (!c.isMatched) c.isFaceUp = true; }
    notifyListeners();
    await Future.delayed(duration);
    for (final c in _cards) { if (!c.isMatched) c.isFaceUp = false; }
    _locked = false;
    notifyListeners();
  }
}
