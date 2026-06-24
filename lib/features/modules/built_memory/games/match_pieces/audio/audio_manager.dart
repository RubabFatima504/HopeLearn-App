// lib/audio/audio_manager.dart
//
// AudioManager — handles BGM via flame_audio + SFX.
//
// THE CLAPPING FIX:
// Previously applause() called FlameAudio.play('applause.mp3') which
// silently fails if the file doesn't exist in assets/audio/.
// 
// The new approach: playApplause() generates a real clapping sound
// programmatically in Dart (burst white-noise WAV bytes) and plays it
// via audioplayers BytesSource — ZERO audio files needed. It always works.

import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

class AudioManager {
  static bool _muted      = false;
  static bool _bgmPlaying = false;

  // Dedicated player for applause (kept alive between calls)
  static final AudioPlayer _clapPlayer = AudioPlayer();
static final AudioPlayer _applausePlayer = AudioPlayer(); 
  // ── Mute ────────────────────────────────────────────────────────────────────
  static bool get muted => _muted;

  static void setMuted(bool value) {
    _muted = value;
    if (_muted) {
      _stopBgm();
      _clapPlayer.stop();
    } else {
      playBgm();
    }
  }

  // ── BGM ─────────────────────────────────────────────────────────────────────
  static Future<void> playBgm() async {
    if (_muted || _bgmPlaying) return;
    try {
      await FlameAudio.bgm.play('bgm.mp3', volume: 0.4);
      _bgmPlaying = true;
    } catch (e) {
      debugPrint('AudioManager bgm: $e');
    }
  }

  static Future<void> stopApplause() async {
  try {
    await _applausePlayer.stop();
  } catch (_) {}
}

  static Future<void> _stopBgm() async {
    try { await FlameAudio.bgm.stop(); _bgmPlaying = false; } catch (_) {}
  }

  static Future<void> pauseBgm() async {
    try { await FlameAudio.bgm.pause(); } catch (_) {}
  }

  static Future<void> resumeBgm() async {
    if (_muted) return;
    try { await FlameAudio.bgm.resume(); } catch (_) {}
  }

  // ── Generic SFX (file-based, optional) ─────────────────────────────────────
  static Future<void> _sfx(String file, {double vol = 0.85}) async {
    if (_muted) return;
    try {
      await FlameAudio.play(file, volume: vol);
    } catch (e) {
      debugPrint('AudioManager sfx "$file": $e');
    }
  }

  static Future<void> cardFlip()   => _sfx('card_flip.mp3',   vol: 0.7);
  static Future<void> correct()    => _sfx('correct.mp3',     vol: 1.0);
  static Future<void> wrong()      => _sfx('wrong.mp3',       vol: 0.85);
  static Future<void> levelUp()    => _sfx('level_up.mp3',    vol: 1.0);
  static Future<void> balloonPop() => _sfx('balloon_pop.mp3', vol: 0.7);
  static Future<void> badge()      => _sfx('badge.mp3',       vol: 1.0);
  static Future<void> gameOver()   => _sfx('game_over.mp3',   vol: 1.0);

  // ── APPLAUSE — programmatic, no file needed ─────────────────────────────────
  // Generates a burst-noise WAV in memory that sounds like clapping,
  // then plays it 4 times with short gaps to simulate a crowd applause.
static Future<void> applause() async {
  if (_muted) return;

  try {
    await _applausePlayer.stop();
    await _applausePlayer.play(AssetSource('audio/modules/built_memory/match_pieces/applause.mp3'));
  } catch (e) {
    debugPrint('Applause error: $e');
  }
}

  /// Generates 5 bursts of white-noise clap sound and plays them in sequence.
  static Future<void> playProgrammaticApplause() async {
    if (_muted) return;
    const sampleRate  = 44100;
    const burstsCount = 5;       // number of clap bursts
    const burstMs     = 120;     // each clap duration in ms
    const gapMs       = 200;     // silence between claps

    for (int i = 0; i < burstsCount; i++) {
      if (_muted) break;
      final wav = _buildClapWav(
        sampleRate: sampleRate,
        durationMs: burstMs,
        decayMs:    burstMs,
      );
      try {
        await _clapPlayer.stop();
        await _clapPlayer.play(
          BytesSource(wav),
          volume: 1.0,
        );
        // Wait for burst + gap before next clap
        await Future.delayed(
            const Duration(milliseconds: burstMs + gapMs));
      } catch (e) {
        debugPrint('AudioManager clap burst $i: $e');
        break;
      }
    }
  }

  /// Builds a minimal PCM WAV byte buffer containing filtered white noise
  /// that resembles a hand-clap transient.
  ///
  /// WAV format:
  ///   RIFF header (44 bytes) + 16-bit mono PCM samples
  static Uint8List _buildClapWav({
    required int sampleRate,
    required int durationMs,
    required int decayMs,
  }) {
    final numSamples = (sampleRate * durationMs / 1000).round();
    final rng        = math.Random();

    // Generate white-noise samples with exponential decay envelope
    final samples = Int16List(numSamples);
    for (int i = 0; i < numSamples; i++) {
      // Exponential decay: loud at start, silent at end
      final env    = math.exp(-6.0 * i / numSamples);
      // White noise in range -1..1, scaled to int16 range
      final noise  = (rng.nextDouble() * 2 - 1);
      samples[i]   = (noise * env * 28000).round().clamp(-32768, 32767);
    }

    // Build WAV file bytes
    final dataSize   = numSamples * 2; // 16-bit = 2 bytes per sample
    final fileSize   = 44 + dataSize;
    final buf        = ByteData(fileSize);
    int off          = 0;

    // RIFF chunk
    _writeStr(buf, off, 'RIFF'); off += 4;
    buf.setUint32(off, fileSize - 8, Endian.little); off += 4;
    _writeStr(buf, off, 'WAVE'); off += 4;

    // fmt sub-chunk
    _writeStr(buf, off, 'fmt '); off += 4;
    buf.setUint32(off, 16, Endian.little);            off += 4; // chunk size
    buf.setUint16(off, 1,  Endian.little);            off += 2; // PCM
    buf.setUint16(off, 1,  Endian.little);            off += 2; // mono
    buf.setUint32(off, sampleRate, Endian.little);    off += 4;
    buf.setUint32(off, sampleRate * 2, Endian.little);off += 4; // byte rate
    buf.setUint16(off, 2,  Endian.little);            off += 2; // block align
    buf.setUint16(off, 16, Endian.little);            off += 2; // bits/sample

    // data sub-chunk
    _writeStr(buf, off, 'data'); off += 4;
    buf.setUint32(off, dataSize, Endian.little);      off += 4;
    for (int i = 0; i < numSamples; i++) {
      buf.setInt16(off, samples[i], Endian.little);   off += 2;
    }

    return buf.buffer.asUint8List();
  }

  static void _writeStr(ByteData buf, int offset, String s) {
    for (int i = 0; i < s.length; i++) {
      buf.setUint8(offset + i, s.codeUnitAt(i));
    }
  }
}