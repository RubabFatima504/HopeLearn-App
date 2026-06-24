import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game/shape_memory_game.dart';
import 'game/overlays/hud_overlay.dart';
import 'game/overlays/answer_overlay.dart';
import 'game/overlays/result_overlay.dart';
import 'game/overlays/wrong_answer_overlay.dart';

/// Wraps the Flame GameWidget with all overlays registered.
class GameScreen extends StatelessWidget {
  final ShapeMemoryGame game;
  const GameScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<ShapeMemoryGame>(
        game: game,
        overlayBuilderMap: {
          'hud': (ctx, g) => HudOverlay(game: g, context: ctx),
          'answer': (ctx, g) => AnswerOverlay(game: g),
          'result': (ctx, g) => ResultOverlay(game: g, context: ctx),
          'wrong': (ctx, g) => WrongAnswerOverlay(game: g),
        },
        initialActiveOverlays: const ['hud'],
      ),
    );
  }
}
