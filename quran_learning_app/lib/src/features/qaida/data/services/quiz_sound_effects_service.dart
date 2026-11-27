import "package:injectable/injectable.dart";
import "package:just_audio/just_audio.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";

/// Dedicated lightweight feedback tone player for quiz interactions.
/// Uses a separate [AudioPlayer] so gentle chimes never interrupt Qari recitation.
@lazySingleton
class QuizSoundEffectsService {
  final QaidaProgressHiveDataSource _hiveDs;
  AudioPlayer? _player;
  bool _isMuted = false;

  QuizSoundEffectsService(this._hiveDs);

  bool get isMuted => _isMuted;

  Future<bool> loadMuteState() async {
    try {
      _isMuted = await _hiveDs.getQuizSfxMuted();
    } catch (_) {
      _isMuted = false;
    }
    return _isMuted;
  }

  Future<void> setMuted(bool muted) async {
    _isMuted = muted;
    try {
      await _hiveDs.setQuizSfxMuted(muted);
    } catch (_) {}
  }

  Future<void> _playAsset(String assetPath, {double volume = 0.42}) async {
    if (_isMuted) return;
    try {
      final player = _player ??= AudioPlayer();
      await player.setAsset(assetPath);
      await player.setVolume(volume);
      await player.seek(Duration.zero);
      await player.play();
    } catch (_) {
      // Silently ignore in headless tests or unsupported environments.
    }
  }

  Future<void> playTap() =>
      _playAsset("assets/audio/sfx/tap.wav", volume: 0.35);

  Future<void> playCorrect() =>
      _playAsset("assets/audio/sfx/correct.wav", volume: 0.45);

  Future<void> playWrong() =>
      _playAsset("assets/audio/sfx/wrong.wav", volume: 0.36);

  Future<void> playComplete() =>
      _playAsset("assets/audio/sfx/complete.wav", volume: 0.48);

  Future<void> dispose() async {
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}
