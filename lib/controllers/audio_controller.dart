import 'dart:developer' as developer;

import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimate_tic_tac_toe/data/pref_keys.dart';

class AudioController {
  static final AudioController _singleton = AudioController._internal();

  /// Whether sounds are on. Defaults to on until the saved setting is read.
  bool soundSetting = true;

  factory AudioController() {
    return _singleton;
  }

  AudioController._internal();

  SoLoud? _soLoud;
  SoundHandle? soundHandle;
  final Map<String, AudioSource> _loadedSounds = {};

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    soundSetting = prefs.getBool(PrefKeys.soundSetting) ?? true;

    _soLoud = SoLoud.instance;
    await _soLoud!.init(bufferSize: 256);
    await _loadSounds();
  }

  Future<void> _loadSounds() async {
    final soundAssets = ["assets/sounds/tap.wav"];

    for (final asset in soundAssets) {
      final source = await _soLoud!.loadAsset(asset);
      _loadedSounds[asset] = source;
    }
  }

  void dispose() {
    for (var source in _loadedSounds.values) {
      _soLoud?.disposeSource(source);
    }
    _soLoud?.deinit();
  }

  void toggleSound() async {
    soundSetting = !soundSetting;
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool(PrefKeys.soundSetting, soundSetting);
  }

  /// Plays a loaded sound when sounds are on.
  ///
  /// A sound that cannot play, for example because the audio device failed,
  /// is logged and skipped, so a tap in the game never fails because of it.
  void playSound(String assetKey) {
    final source = _loadedSounds[assetKey];
    final soLoud = _soLoud;
    if (!soundSetting || source == null || soLoud == null) return;
    try {
      soLoud.play(source);
    } on Exception catch (error, stackTrace) {
      developer.log(
        'Could not play $assetKey',
        name: 'AudioController',
        level: 900,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
