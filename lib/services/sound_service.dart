import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'stats_service.dart';

/// Lightweight sound + haptic feedback. Honors the user's sound toggle.
/// Assets live under assets/sounds/ (audioplayers prepends "assets/").
class SoundService {
  SoundService._();

  static final AudioPlayer _player = AudioPlayer();
  static final AudioPlayer _music = AudioPlayer();
  static bool _musicStarted = false;

  static bool get enabled => StatsService.soundOn;

  // ---- Background music (looping, low volume) ----

  static Future<void> startMusic() async {
    if (!StatsService.musicOn) return;
    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.play(AssetSource('sounds/music.wav'), volume: 0.22);
      _musicStarted = true;
    } catch (_) {}
  }

  static Future<void> stopMusic() async {
    try {
      await _music.stop();
    } catch (_) {}
    _musicStarted = false;
  }

  /// Toggle music on/off and persist.
  static Future<void> setMusic(bool on) async {
    await StatsService.setMusicOn(on);
    if (on) {
      await startMusic();
    } else {
      await stopMusic();
    }
  }

  static bool get musicStarted => _musicStarted;

  static Future<void> _play(String file, {double volume = 0.6}) async {
    if (!enabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/$file'), volume: volume);
    } catch (_) {
      // Ignore audio failures (e.g. OEMs without a usable player).
    }
  }

  static void tap() {
    HapticFeedback.selectionClick();
    _play('tap.wav', volume: 0.4);
  }

  static void correct() => _play('correct.wav');

  static void win() {
    HapticFeedback.mediumImpact();
    _play('win.wav', volume: 0.7);
  }

  static void lose() => _play('lose.wav', volume: 0.6);
}
