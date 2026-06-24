// lib/audio/audio_manager.dart
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

class AudioManager {
  static final AudioPlayer _applausePlayer = AudioPlayer();
  static bool _muted      = false;
  static bool _bgmPlaying = false;

  static bool get muted => _muted;

  static void setMuted(bool v) {
    _muted = v;
    if (_muted) { _stopBgm(); } else { playBgm(); }
  }

  static Future<void> playBgm() async {
    if (_muted || _bgmPlaying) return;
    try {
      await FlameAudio.bgm.play(
        'modules/everyday_basics/learn_and_play/bgm.mp3',
        volume: 0.35,
      );
      _bgmPlaying = true;
    }
    catch (e) { debugPrint('BGM: $e'); }
  }

  static Future<void> _stopBgm() async {
    try { await FlameAudio.bgm.stop(); _bgmPlaying = false; } catch (_) {}
  }

  static Future<void> pauseBgm()  async { try { await FlameAudio.bgm.pause(); } catch (_) {} }
  static Future<void> resumeBgm() async { if (_muted) return; try { await FlameAudio.bgm.resume(); } catch (_) {} }

  static Future<void> _sfx(String f, {double vol = 0.9}) async {
    if (_muted) return;
    try {
      await FlameAudio.play(
        'modules/everyday_basics/learn_and_play/$f',
        volume: vol,
      );
    }
    catch (e) { debugPrint('SFX $f: $e'); }
  }

  static Future<void> correct()   => _sfx('correct.mp3',   vol: 1.0);
  static Future<void> wrong()     => _sfx('wrong.mp3',     vol: 0.9);
  static Future<void> levelUp()   => _sfx('level_up.mp3',  vol: 1.0);
  static Future<void> applause() async {
  if (_muted) return;

  try {
    await _applausePlayer.stop(); // pehle se chal rahi ho to band
    await _applausePlayer.play(
      AssetSource('audio/modules/everyday_basics/learn_and_play/applause.mp3'),
    );
  } catch (e) {
    debugPrint('Applause error: $e');
  }
}
static Future<void> stopApplause() async {
  try {
    await _applausePlayer.stop();
  } catch (_) {}
}
  static Future<void> gameOver()  => _sfx('game_over.mp3', vol: 1.0);
  static Future<void> pop()       => _sfx('balloon_pop.mp3', vol: 0.7);
  static Future<void> pencil()    => _sfx('pencil.mp3',    vol: 0.8);
}
