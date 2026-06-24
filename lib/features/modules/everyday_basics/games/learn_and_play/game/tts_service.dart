// lib/game/tts_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  Future<void>? _initFuture;

  Future<void> _ensureInit() {
    return _initFuture ??= _doInit();
  }

  Future<void> _doInit() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.46);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.15);
      _ready = true;
    } catch (e) {
      debugPrint('TTS init: $e');
    }
  }

  Future<void> speak(String text) async {
    await _ensureInit(); // 👈 khud-ba-khud init ho jayega first call pe
    if (!_ready) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS speak: $e');
    }
  }

  Future<void> speakUrdu(String text) async {
    await _ensureInit();
    if (!_ready) return;
    try {
      await _tts.stop();
      await _tts.setLanguage('ur-PK');
      await _tts.speak(text);
      await Future.delayed(const Duration(milliseconds: 800));
      await _tts.setLanguage('en-US');
    } catch (e) {
      debugPrint('TtsService.speakUrdu("$text") error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
