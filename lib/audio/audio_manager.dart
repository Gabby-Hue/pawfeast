import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  AudioManager._();

  static final AudioPlayer _bgmPlayer = AudioPlayer();
  static final AudioPlayer _sfxPlayer = AudioPlayer();

  static bool musicEnabled = true;
  static bool sfxEnabled = true;
  static final ValueNotifier<bool> musicEnabledNotifier =
      ValueNotifier<bool>(musicEnabled);
  static final ValueNotifier<bool> sfxEnabledNotifier =
      ValueNotifier<bool>(sfxEnabled);
  static final ValueNotifier<bool> audioEnabledNotifier =
      ValueNotifier<bool>(musicEnabled && sfxEnabled);

  static String? _currentBgm;
  static String? _requestedBgm;
  static double _requestedBgmVolume = 0.35;

  static void _syncAudioNotifier() {
    audioEnabledNotifier.value = musicEnabled && sfxEnabled;
  }

  // =========================
  // BGM
  // =========================

  static Future<void> _playBgm(
    String assetPath,
    double volume,
  ) async {
    _requestedBgm = assetPath;
    _requestedBgmVolume = volume;

    if (!musicEnabled) return;

    // Jangan reload kalau musik yang sama masih diputar
    if (_currentBgm == assetPath && _bgmPlayer.state == PlayerState.playing) {
      return;
    }

    _currentBgm = assetPath;

    await _bgmPlayer.stop();

    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.setVolume(volume);

    await _bgmPlayer.play(
      AssetSource(assetPath),
    );
  }

  static Future<void> playMenuBgm() async {
    await _playBgm(
      'audio/bgm/Paw_Feast_Menu.ogg',
      0.35,
    );
  }

  static Future<void> playGameplayBgm() async {
    await _playBgm(
      'audio/bgm/Paw_Feast_Gameplay.ogg',
      0.45,
    );
  }

  static Future<void> stopBgm() async {
    _currentBgm = null;
    await _bgmPlayer.stop();
  }

  // =========================
  // MUSIC SETTINGS
  // =========================

  static Future<void> setMusicEnabled(bool value) async {
    musicEnabled = value;
    musicEnabledNotifier.value = value;
    _syncAudioNotifier();

    if (!value) {
      await stopBgm();
      return;
    }

    if (_requestedBgm != null) {
      await _playBgm(_requestedBgm!, _requestedBgmVolume);
    }
  }

  static void setSfxEnabled(bool value) {
    sfxEnabled = value;
    sfxEnabledNotifier.value = value;
    _syncAudioNotifier();
  }

  static Future<void> setAudioEnabled(bool value) async {
    setSfxEnabled(value);
    await setMusicEnabled(value);
  }

  // =========================
  // SFX
  // =========================

  static Future<void> _playSfx(String assetPath) async {
    if (!sfxEnabled) return;

    await _sfxPlayer.stop();

    await _sfxPlayer.play(
      AssetSource(assetPath),
      mode: PlayerMode.lowLatency,
    );
  }

  static Future<void> playShield() => _playSfx('audio/sfx/shield.mp3');

  static Future<void> playMagnet() => _playSfx('audio/sfx/magnet.mp3');

  static Future<void> playButton() => _playSfx('audio/sfx/UI_Click.ogg');

  static Future<void> playEat() => _playSfx('audio/sfx/food_kemakan.ogg');

  static Future<void> playMiss() => _playSfx('audio/sfx/food_kelewatt.ogg');

  static Future<void> playWin() => _playSfx('audio/sfx/sfx_menang.ogg');

  static Future<void> playLose() => _playSfx('audio/sfx/sfx_kalah.ogg');

  static Future<void> playCoin() => _playSfx('audio/sfx/Coin_Cling.ogg');
}
