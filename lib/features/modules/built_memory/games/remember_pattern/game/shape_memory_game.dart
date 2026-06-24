import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'models/shape_model.dart';
import 'models/level_config.dart';
import 'components/background_component.dart';
import 'components/airplane_component.dart';

enum GamePhase { loading, showing, waiting, answering, result }

class ShapeMemoryGame extends FlameGame with ChangeNotifier {
  final DateTime startTime = DateTime.now();

  int currentLevel = 1;
  int tries = 3;
  static const int maxTries = 3;
  int score = 0;

  GamePhase phase = GamePhase.loading;
  List<ShapeModel> currentPattern = [];
  List<ShapeModel> playerAnswer = [];
  bool lastAnswerCorrect = false;
  bool gameCompleted = false;

  AirplaneComponent? _activeAirplane;

  late ui.Image airplaneImage;
  late Map<String, ui.Image> shapeImages;

  final Random _rng = Random();

  static const String _prefix = 'modules/built_memory/remember_pattern/';

  @override
  Color backgroundColor() => const Color(0xFF87CEEB);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;

    images.prefix = 'assets/images/modules/built_memory/remember_pattern/';
    airplaneImage = await images.load('airplane.png');
    shapeImages = {};
    for (final shape in ShapeModel.kGameShapes) {
      shapeImages[shape.assetName] = await images.load(shape.flamePath);
    }

    await FlameAudio.audioCache.loadAll([
      '${_prefix}airplane.wav',
      '${_prefix}thinking.mp3',
      '${_prefix}correct.wav',
      '${_prefix}wrong.wav',
    ]);

    await add(BackgroundComponent());
    overlays.add('hud');
    _startLevel();
  }

  void _removeActiveAirplane() {
    if (_activeAirplane != null) {
      _activeAirplane!.removeFromParent();
      _activeAirplane = null;
    }
  }

  void _startLevel() {
    _removeActiveAirplane();
    FlameAudio.bgm.stop();

    phase = GamePhase.showing;
    playerAnswer = [];
    gameCompleted = false;
    currentPattern = _generatePattern();

    overlays.remove('answer');
    overlays.remove('result');
    overlays.remove('wrong');
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 350), () {
      if (!isMounted) return;
      _spawnAirplane();
    });
  }

  void _spawnAirplane() {
    _removeActiveAirplane();

    // Airplane aaya — airplane sound shuru
    FlameAudio.bgm.play('${_prefix}airplane.wav', volume: 0.8);

    final config = LevelConfig.forLevel(currentLevel);
    final plane = AirplaneComponent(
      pattern: currentPattern,
      onExit: _onAirplaneExit,
      speed: config.airplaneSpeed,
    );
    _activeAirplane = plane;
    add(plane);
  }

  void _onAirplaneExit() {
    _activeAirplane = null;

    // Airplane gaya — airplane sound band
    FlameAudio.bgm.stop();

    phase = GamePhase.waiting;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!isMounted) return;
      phase = GamePhase.answering;
      overlays.add('answer');
      notifyListeners();

      // User pattern enter kar raha hai — thinking sound shuru
      FlameAudio.bgm.play('${_prefix}thinking.mp3', volume: 0.6);
    });
  }

  void submitAnswer(List<ShapeModel> answer) {
    playerAnswer = answer;
    lastAnswerCorrect = _checkAnswer();

    // Thinking band karo
    FlameAudio.bgm.stop();

    if (lastAnswerCorrect) {
      // Sahi jawab — win sound
      FlameAudio.play('${_prefix}correct.wav', volume: 1.0);

      score += 10 * currentLevel;
      overlays.remove('answer');

      if (LevelConfig.forLevel(currentLevel).isFinalLevel) {
        gameCompleted = true;
      }
      phase = GamePhase.result;
      overlays.add('result');
      notifyListeners();
    } else {
      tries--;
      notifyListeners();

      // Galat jawab — lose sound
      FlameAudio.play('${_prefix}wrong.wav', volume: 1.0);

      if (tries <= 0) {
        phase = GamePhase.result;
        overlays.remove('answer');
        overlays.add('result');
      } else {
        overlays.remove('answer');
        overlays.add('wrong');
        phase = GamePhase.showing;

        Future.delayed(const Duration(milliseconds: 1500), () {
          if (!isMounted) return;
          overlays.remove('wrong');
          notifyListeners();
          Future.delayed(const Duration(milliseconds: 400), () {
            if (!isMounted) return;
            _spawnAirplane();
          });
        });
      }
    }
  }

  bool _checkAnswer() {
    if (playerAnswer.length != currentPattern.length) return false;
    for (int i = 0; i < currentPattern.length; i++) {
      if (playerAnswer[i] != currentPattern[i]) return false;
    }
    return true;
  }

  void nextLevel() {
    currentLevel++;
    tries = maxTries;
    _startLevel();
  }

  void retryLevel() {
    tries = maxTries;
    _startLevel();
  }

  void jumpToLevel(int level) {
    currentLevel = level;
    tries = maxTries;
    _startLevel();
  }

  void restartGame() {
    currentLevel = 1;
    tries = maxTries;
    score = 0;
    gameCompleted = false;
    _startLevel();
  }

  @override
  void onRemove() {
    FlameAudio.bgm.stop();
    super.onRemove();
  }

  List<ShapeModel> _generatePattern() {
    final count = LevelConfig.forLevel(currentLevel).shapeCount;
    return List.generate(
      count,
      (_) => ShapeModel.kGameShapes[_rng.nextInt(ShapeModel.kGameShapes.length)],
    );
  }
}
