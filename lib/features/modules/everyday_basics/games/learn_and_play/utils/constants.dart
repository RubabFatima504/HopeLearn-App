// lib/utils/constants.dart
// Changes:
//  1. Removed wave painter bg — all bg colors are now plain solid Colors
//  2. Added 10 more ColorItems (total ~20)
//  3. Added 8 more ShapeItems (total 18)
//  4. All 26 letters already present in level3_trace_screen — no change needed there

import 'package:flutter/material.dart';

// ─── Durations ────────────────────────────────────────────────────────────────
class AppDurations {
  // Fix issue 3: slow down correct audio — was 1800ms, now 2400ms
  static const correct  = Duration(milliseconds: 2400);
  static const wrong    = Duration(milliseconds: 700);
  static const splash   = Duration(milliseconds: 2400);
  static const levelBanner = Duration(milliseconds: 2000);
  static const splashTotal = Duration(milliseconds: 2600);
  static const peekMismatch = Duration(milliseconds: 900);
  static const balloon = Duration(milliseconds: 2900);
}

// ─── Sizes ────────────────────────────────────────────────────────────────────
class AppSizes {
  static const cardGapFraction = 0.014;
  static const cardRadius      = 14.0;
  static const double menuBtnSize  = 46.0;
  static const double starSize     = 28.0;
  static const double optionRadius = 22.0;
}


// ─── Colors ───────────────────────────────────────────────────────────────────
class AppColors {
  // Level backgrounds — PLAIN single colors (no wave, no gradient)
  static const bgYellow      = Color.fromARGB(255, 253, 191, 4);
  static const bgYellowDark  = Color.fromARGB(255, 244, 197, 57);
  static const bgYellowLight = Color.fromARGB(255, 252, 144, 3);

  static const bgPink        = Color(0xFFF48FB1);
  static const bgPinkLight   = Color(0xFFFCE4EC);
  static const bgPinkDark    = Color(0xFFE91E63);

  static const bgMint        = Color(0xFF80CBC4);
  static const bgMintLight   = Color(0xFFB2DFDB);
  static const bgMintDark    = Color(0xFF00897B);

  static const correctGlow   = Color(0xFF76FF03);
  static const wrongRed      = Color(0xFFFF1744);
  static const panelWhite    = Color(0xFFFFFDE7);
  static const panelBorder   = Color(0xFFFFCC00);

  static const bgBlue        = Color(0xFF42A5F5);
  static const bgBlueDark    = Color(0xFF1565C0);
  static const bgBlueLight   = Color(0xFF90CAF9);

// Confetti
  static const List<Color> confetti = [
    Color(0xFFFF1744), Color(0xFF2979FF), Color(0xFF00E676),
    Color(0xFFFFD600), Color(0xFFFF6D00), Color(0xFFAA00FF),
    Color(0xFF00B0FF), Color(0xFFFF4081), Color(0xFFFFFFFF),
  ];

    // Balloons
  static const List<Color> balloons = [
    Color(0xFFE91E63), Color(0xFF9C27B0), Color(0xFF2196F3),
    Color(0xFF4CAF50), Color(0xFFFF9800), Color(0xFF00BCD4),
  ];

  static const pauseBtn   = Color.fromARGB(255, 244, 28, 28);
  static const starFilled   = Color.fromARGB(255, 255, 210, 10);
  static const starEmpty  = Color.fromARGB(255, 255, 210, 10);
}

// ─── Level configs ────────────────────────────────────────────────────────────
// bgLight / bgDark kept for code compatibility but wave painter will be removed
class LevelInfo {
  final int    level;
  final String title;
  final String emoji;
  final Color  bgColor;
  final Color  bgLight;   // unused after wave removal, kept for compatibility
  final Color  bgDark;

  const LevelInfo({
    required this.level, required this.title, required this.emoji,
    required this.bgColor, required this.bgLight, required this.bgDark,
  });

  static const all = [
    LevelInfo(
      level: 1, title: 'Learn Colors', emoji: '🎨',
      bgColor: Color.fromRGBO(230, 153, 53, 1),
      bgLight: Color.fromRGBO(244, 141, 7, 1),
      bgDark:  Color.fromRGBO(240, 166, 69, 1),
    ),
    LevelInfo(
      level: 2, title: 'Learn Shapes', emoji: '🔷',
      bgColor: AppColors.bgPink,
      bgLight: AppColors.bgPinkLight,
      bgDark:  AppColors.bgPinkDark,
    ),
    LevelInfo(
      level: 3, title: 'Trace Letters', emoji: '✏️',
      bgColor: AppColors.bgMint,
      bgLight: AppColors.bgMintLight,
      bgDark:  AppColors.bgMintDark,
    ),
  ];

  static LevelInfo forLevel(int n) => all[(n - 1).clamp(0, all.length - 1)];
}

// ─── LEVEL 1: Colors ──────────────────────────────────────────────────────────
class ColorItem {
  final String name;
  final Color  color;
  final String urdu;
  final String urduAudio;
  const ColorItem(this.name, this.urdu, this.urduAudio, this.color);
}

// Extended to 20 colors
const List<ColorItem> kColors = [
  ColorItem('Red',  'سرخ', 'modules/everyday_basics/learn_and_play/urdu/red_ur.mp3',   Color(0xFFE53935)),
  ColorItem('Blue', 'نیلا', 'modules/everyday_basics/learn_and_play/urdu/blue_ur.mp3' ,   Color(0xFF1565C0)),
  ColorItem('Green', 'سبز','modules/everyday_basics/learn_and_play/urdu/green_ur.mp3' ,    Color(0xFF43A047)),
  ColorItem('Yellow', 'پیلا' , 'modules/everyday_basics/learn_and_play/urdu/yellow_ur.mp3' ,  Color(0xFFFDD835)),
  ColorItem('Orange', 'نارنجی' , 'modules/everyday_basics/learn_and_play/urdu/orange_ur.mp3'  , Color(0xFFFF6D00)),
  ColorItem('Purple','جامنی' , 'modules/everyday_basics/learn_and_play/urdu/purple_ur.mp3' ,   Color(0xFF7B1FA2)),
  ColorItem('Pink',  'گلابی' , 'modules/everyday_basics/learn_and_play/urdu/pink_ur.mp3' ,   Color(0xFFE91E63)),
  ColorItem('Brown', 'بھورا' , 'modules/everyday_basics/learn_and_play/urdu/brown_ur.mp3' ,   Color(0xFF6D4C41)),
  ColorItem('Black',  'کالا' , 'modules/everyday_basics/learn_and_play/urdu/black_ur.mp3'  ,  Color(0xFF212121)),
  ColorItem('White', 'سفید' , 'modules/everyday_basics/learn_and_play/urdu/white_ur.mp3'  ,   Color(0xFFF5F5F5)),
  // NEW ↓
  ColorItem('Grey',  'سرمئی' , 'modules/everyday_basics/learn_and_play/urdu/grey_ur.mp3' ,   Color(0xFF9E9E9E)),
  ColorItem('Indigo',  'نیلگوں' , 'modules/everyday_basics/learn_and_play/urdu/indigo_ur.mp3',  Color(0xFF3949AB)),
  ColorItem('Maroon', 'عنابی' ,'modules/everyday_basics/learn_and_play/urdu/maroon_ur.mp3' ,   Color(0xFF7B0000)),
  ColorItem('Gold',   'سنہری' , 'modules/everyday_basics/learn_and_play/urdu/gold_ur.mp3' ,  Color(0xFFFFD600)),
  ColorItem('Violet','بنفشی' ,  'modules/everyday_basics/learn_and_play/urdu/violet_ur.mp3' ,  Color(0xFF8E24AA)),
];

// ─── LEVEL 2: Shapes ─────────────────────────────────────────────────────────
enum ShapeType {
  circle, square, triangle, rectangle,
  pentagon, hexagon, star, diamond,
  oval, heart, arrow,cross,cloud, semicircle,
}

class ShapeItem {
  final String    name;
  final String    urdu;
  final ShapeType shape;
  const ShapeItem(this.name, this.urdu, this.shape);
}

// Extended to 18 shapes
const List<ShapeItem> kShapes = [
  ShapeItem('Circle', 'دائرہ' ,      ShapeType.circle),
  ShapeItem('Square',  'مربع' ,     ShapeType.square),
  ShapeItem('Triangle', 'مثلث' ,    ShapeType.triangle),
  ShapeItem('Rectangle', 'مستطیل' ,   ShapeType.rectangle),
  ShapeItem('Pentagon', 'پنج ضلعی' ,    ShapeType.pentagon),
  ShapeItem('Hexagon',  'شش ضلعی' ,    ShapeType.hexagon),
  ShapeItem('Star',   'ستارہ' ,      ShapeType.star),
  ShapeItem('Diamond', 'ہیرا' ,     ShapeType.diamond),
  ShapeItem('Oval',   'بیضوی' ,      ShapeType.oval),
  ShapeItem('Heart',  'دل' ,      ShapeType.heart),
  // NEW ↓
  ShapeItem('Arrow',  'تیر' ,      ShapeType.arrow),
  ShapeItem('Cross',   'جمع کا نشان' ,     ShapeType.cross),
  ShapeItem('Cloud',  'بادل' ,      ShapeType.cloud),
  ShapeItem('Semicircle', 'نصف دائرہ' ,  ShapeType.semicircle),
];