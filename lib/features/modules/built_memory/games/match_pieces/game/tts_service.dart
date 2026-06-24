// lib/game/tts_service.dart
//
// Step 5 — Text-to-speech service.
// Wraps flutter_tts so any screen can call TtsService.speak("Apple").
// Initialised once; singleton pattern via a static instance.

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  /// Call once at app start (inside main() or initState of root widget).
  Future<void> init() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.48);   // slightly slower — clearer for kids
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.1);          // slightly higher pitch — friendly tone
      _ready = true;
    } catch (e) {
      debugPrint('TtsService.init error: $e');
    }
  }

  /// Speak [text] aloud. Safe to call even if init hasn't completed.
  Future<void> speak(String text) async {
    if (!_ready) return;
    try {
      await _tts.stop();          // cancel any current speech first
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TtsService.speak("$text") error: $e');
    }
  }

  Future<void> stop() async {
    try { await _tts.stop(); } catch (_) {}
  }

  void dispose() {
    _tts.stop();
  }
}
