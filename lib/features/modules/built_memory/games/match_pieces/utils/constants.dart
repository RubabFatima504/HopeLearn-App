// lib/utils/constants.dart
//
// Single source of truth for every colour, size, duration, and symbol.
// Import this file wherever you need design tokens.

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// COLOURS
// ─────────────────────────────────────────────────────────────────────────────
class AppColors {
  // Background — warm yellow 
  static const Color bgYellow      = Color(0xFFFFCC00);
  static const Color bgYellowLight = Color(0xFFFFD740);  // lighter stripe
  static const Color bgYellowDark  = Color(0xFFE6A800);  // darker stripe / shadow

  // Level 2 background 
  static const Color bgPink        = Color(0xFFF8BBD0);
  static const Color bgPinkLight   = Color(0xFFFCE4EC);
  static const Color bgPinkDark    = Color(0xFFF48FB1);

  // Level 3 background (soft lavender for variety)
  static const Color bgLavender      = Color(0xFFE8D5F5);
  static const Color bgLavenderLight = Color(0xFFF3E5FF);
  static const Color bgLavenderDark  = Color(0xFFCE93D8);

  // Card back face — the grey metallic "?" card 
  static const Color cardBack      = Color.fromARGB(255, 155, 148, 106);
  static const Color cardBackLight = Color(0xFFBDBDBD);
  static const Color cardBackDark  = Color(0xFF757575);
  static const Color cardFace      = Color.fromARGB(255, 231, 230, 203); 

  // Stars / lives — hollow hexagons 
  static const Color starFilled    = Color(0xFFFFD600);
  static const Color starHollow    = Color(0xCCFFFFFF); // translucent white outline
  static const Color starShadow    = Color(0x44000000);

  // Feedback colours
  static const Color correctGlow   = Color.fromARGB(255, 255, 200, 3); // green glow on match
  static const Color wrongRed      = Color(0xFFFF1744); // red tint on mismatch

  // Menu button — red circle (reference video top-right)
  static const Color menuBtn       = Color(0xFFE53935);

  // Confetti palette
  static const List<Color> confetti = [
    Color(0xFFFF1744), Color(0xFF2979FF), Color(0xFF00E676),
    Color(0xFFFFD600), Color(0xFFFF6D00), Color(0xFFAA00FF),
    Color(0xFF00B0FF), Color(0xFFFF4081),
  ];

  // Balloon palette (level-complete celebration — reference frame_055)
  static const List<Color> balloons = [
    Color(0xFF7C4DFF), Color(0xFF00BCD4), Color(0xFF4CAF50),
    Color(0xFFFF5722), Color(0xFFE91E63), Color(0xFF2196F3),
    Color(0xFF9C27B0), Color(0xFF009688),
  ];

  // Overlay / panel
  static const Color overlayDark   = Color(0xCC1A1A1A);
  static const Color panelWhite    = Color(0xFFFFF8E1);
  static const Color panelBorder   = Color(0xFFFFCC00);

  // Text
  static const Color objectName    = Color(0xFFE53935); // red italic name label
}

// ─────────────────────────────────────────────────────────────────────────────
// DURATIONS
// ─────────────────────────────────────────────────────────────────────────────
class AppDurations {
  static const Duration cardFlip       = Duration(milliseconds: 380);
  static const Duration peekMismatch   = Duration(milliseconds: 900);
  static const Duration shakeWrong     = Duration(milliseconds: 480);
  static const Duration flyTogether    = Duration(milliseconds: 600);
  static const Duration confettiLife   = Duration(milliseconds: 1800);
  static const Duration balloonRise    = Duration(milliseconds: 3000);
  static const Duration levelBanner    = Duration(milliseconds: 2200);
  static const Duration splashTotal    = Duration(milliseconds: 2600);
  static const Duration badgeReveal    = Duration(milliseconds: 3500);
}

// ─────────────────────────────────────────────────────────────────────────────
// SIZES
// ─────────────────────────────────────────────────────────────────────────────
class AppSizes {
  static const double cardGapFraction  = 0.014; // gap as fraction of grid width
  static const double cardRadius       = 14.0;
  static const double menuBtnSize      = 46.0;
  static const double starSize         = 26.0;
  static const double starGap          = 6.0;
}

// ─────────────────────────────────────────────────────────────────────────────
// LEVEL CONFIG
// ─────────────────────────────────────────────────────────────────────────────
class LevelConfig {
  final int level;
  final int cols;
  final int rows;        // rows × cols must be even
  final Color bgColor;
  final Color bgLight;
  final Color bgDark;

  const LevelConfig({
    required this.level,
    required this.cols,
    required this.rows,
    required this.bgColor,
    required this.bgLight,
    required this.bgDark,
  });

  int get totalCards => cols * rows;
  int get totalPairs => totalCards ~/ 2;

  static const List<LevelConfig> all = [
    LevelConfig(
      level: 1, cols: 3, rows: 2,            // 8 cards = 4 pairs
      bgColor: Color.fromARGB(255, 205, 126, 239),
      bgLight: Color.fromARGB(255, 194, 70, 218),
      bgDark:  Color.fromARGB(255, 107, 14, 150),
    ),
    LevelConfig(
      level: 2, cols: 4, rows: 2,            // 12 cards = 6 pairs  (pink bg)
      bgColor: Color.fromARGB(255, 234, 159, 185),
      bgLight: Color.fromARGB(255, 247, 114, 187),
      bgDark:  Color.fromARGB(255, 244, 62, 135),
    ),
    LevelConfig(
      level: 3, cols: 4, rows: 3,            // 18 cards = 9 pairs  (lavender)
      bgColor: Color.fromARGB(255, 163, 217, 222),
      bgLight: Color.fromARGB(255, 84, 203, 199),
      bgDark:  Color.fromARGB(255, 69, 158, 161),
    ),
  ];

  static LevelConfig forLevel(int n) =>
      all[(n - 1).clamp(0, all.length - 1)];
}

// ─────────────────────────────────────────────────────────────────────────────
// GAME ITEMS  (Step 6 — name field for TTS)
// Each GameItem has an emoji + spoken name.
// ─────────────────────────────────────────────────────────────────────────────
class GameItem {
  final String emoji;
  final String name;  // spoken by TTS on tap (Step 5)
  const GameItem(this.emoji, this.name);
}

class GameItems {
  static const List<GameItem> all = [
    GameItem('🍎', 'Apple'),
    GameItem('🍊', 'Orange'),
    GameItem('🍋', 'Lemon'),
    GameItem('🍇', 'Grapes'),
    GameItem('🍓', 'Strawberry'),
    GameItem('🍒', 'Cherry'),
    GameItem('🍑', 'Peach'),
    GameItem('🫐', 'Blueberry'),
    GameItem('🥦', 'Broccoli'),
    GameItem('🥕', 'Carrot'),
    GameItem('🌽', 'Corn'),
    GameItem('🥑', 'Avocado'),
    GameItem('🫘', 'Beans'),
    GameItem('🥒', 'Cucumber'),
    GameItem('🍆', 'Eggplant'),
    GameItem('🧅', 'Onion'),
    GameItem('🍕', 'Pizza'),
    GameItem('🍔', 'Burger'),
    GameItem('🌮', 'Taco'),
    GameItem('🍩', 'Donut'),
    GameItem('🎂', 'Cake'),
    GameItem('🍭', 'Lollipop'),
    GameItem('🍦', 'Ice Cream'),
    GameItem('🧁', 'Cupcake'),
  ];

  /// Returns [count] unique shuffled items.
  static List<GameItem> pickRandom(int count) {
    final copy = List<GameItem>.from(all)..shuffle();
    return copy.take(count).toList();
  }
}
