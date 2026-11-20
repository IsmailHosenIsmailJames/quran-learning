import "dart:async";
import "dart:io";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";
import "package:just_audio/just_audio.dart";

@lazySingleton
class QaidaAudioEngine {
  final QaidaHostBridge _hostBridge;
  final QaidaAudioCacheDataSource _cacheDataSource;

  final AudioPlayer _player = AudioPlayer();

  final StreamController<String?> _activeItemIdController =
      StreamController<String?>.broadcast();
  final StreamController<int> _repeatCountController =
      StreamController<int>.broadcast();
  final StreamController<double> _speedController =
      StreamController<double>.broadcast();

  String? _currentlyPlayingItemId;
  double _currentSpeed = 1.0;
  int _repeatCount = 1; // 1 = play once, 3 = 3x, 5 = 5x, -1 = infinite
  int _currentIteration = 0;
  bool _isDisposed = false;
  bool _isSequencePlaying = false;
  Completer<void>? _sequenceCompleter;

  QaidaAudioEngine(this._hostBridge, this._cacheDataSource) {
    _initListeners();
  }

  void _initListeners() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _handlePlaybackCompleted();
      }
    });
  }

  // ─── Streams & Getters ──────────────────────────────────────────────────

  Stream<String?> get activeItemIdStream => _activeItemIdController.stream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<bool> get isPlayingStream => _player.playingStream;
  Stream<double> get speedStream => _speedController.stream;
  Stream<int> get repeatCountStream => _repeatCountController.stream;

  String? get currentlyPlayingItemId => _currentlyPlayingItemId;
  bool get isPlaying => _player.playing;
  double get currentSpeed => _currentSpeed;
  int get repeatCount => _repeatCount;
  bool get isSequencePlaying => _isSequencePlaying;

  // ─── Speed & Repeat Controls ────────────────────────────────────────────

  Future<void> setSpeed(double speed) async {
    _currentSpeed = speed.clamp(0.5, 2.0);
    await _player.setSpeed(_currentSpeed);
    if (!_isDisposed) {
      _speedController.add(_currentSpeed);
    }
  }

  void setRepeatCount(int count) {
    _repeatCount = count;
    if (!_isDisposed) {
      _repeatCountController.add(_repeatCount);
    }
  }

  // ─── Single Item Playback ───────────────────────────────────────────────

  /// Plays a single Qaida item pronunciation.
  /// Resolves from local cache if available; otherwise streams and caches in background.
  Future<bool> playItem({
    required String lessonId,
    required String itemId,
    String? audioUrl,
    int version = 1,
    String ext = "m4a",
  }) async {
    // 1. Pause any running Quran recitation in the host app
    await _hostBridge.pauseExternalAudio();

    // 2. Stop sequence playback if another single item is tapped
    if (_isSequencePlaying) {
      stopSequence();
    }

    _currentlyPlayingItemId = itemId;
    _currentIteration = 1;
    _activeItemIdController.add(itemId);

    try {
      // Check local cache first
      final File? cachedFile = await _cacheDataSource.getCachedAudioFile(
        lessonId: lessonId,
        itemId: itemId,
        version: version,
        ext: ext,
      );

      if (cachedFile != null) {
        await _player.stop();
        await _player.setFilePath(cachedFile.path);
        await _player.setSpeed(_currentSpeed);
        await _player.play();
        return true;
      }

      // If not cached, but URL is provided, stream and cache simultaneously
      if (audioUrl != null && audioUrl.isNotEmpty) {
        await _player.stop();
        await _player.setUrl(audioUrl);
        await _player.setSpeed(_currentSpeed);
        await _player.play();

        // Background download into local cache for next time
        _cacheDataSource
            .downloadAndCacheAudio(
              url: audioUrl,
              lessonId: lessonId,
              itemId: itemId,
              version: version,
              ext: ext,
            )
            .catchError((e) {
              debugPrint("Background audio caching error ($itemId): $e");
              return File("");
            });
        return true;
      }

      // No audio available
      _currentlyPlayingItemId = null;
      _activeItemIdController.add(null);
      return false;
    } catch (e) {
      debugPrint("Error playing Qaida audio ($itemId): $e");
      _currentlyPlayingItemId = null;
      _activeItemIdController.add(null);
      return false;
    }
  }

  void _handlePlaybackCompleted() async {
    if (_isSequencePlaying) return; // Handled by sequence loop

    // Check repeat logic for single item
    if (_repeatCount == -1 || _currentIteration < _repeatCount) {
      _currentIteration++;
      try {
        await _player.seek(Duration.zero);
        await _player.play();
        return;
      } catch (_) {}
    }

    // Finished all repeats
    _currentlyPlayingItemId = null;
    _activeItemIdController.add(null);
  }

  // ─── Sequence Auto-Play ─────────────────────────────────────────────────

  /// Plays a sequence of tiles automatically (Lesson Auto-Play).
  Future<void> playLessonSequence({
    required String lessonId,
    required List<String> itemIds,
    required Map<String, String?> itemAudioUrls,
    Map<String, int>? itemVersions,
    void Function(String currentItemId)? onItemStarted,
    void Function()? onSequenceCompleted,
  }) async {
    if (itemIds.isEmpty) return;
    await _hostBridge.pauseExternalAudio();

    _isSequencePlaying = true;
    _sequenceCompleter = Completer<void>();

    for (final id in itemIds) {
      if (!_isSequencePlaying) break;

      final url = itemAudioUrls[id];
      final version = itemVersions?[id] ?? 1;

      onItemStarted?.call(id);
      _currentlyPlayingItemId = id;
      _activeItemIdController.add(id);

      File? cachedFile = await _cacheDataSource.getCachedAudioFile(
        lessonId: lessonId,
        itemId: id,
        version: version,
      );

      try {
        await _player.stop();
        if (cachedFile != null) {
          await _player.setFilePath(cachedFile.path);
        } else if (url != null && url.isNotEmpty) {
          await _player.setUrl(url);
          // Background cache
          _cacheDataSource.downloadAndCacheAudio(
            url: url,
            lessonId: lessonId,
            itemId: id,
            version: version,
          ).catchError((_) => File(""));
        } else {
          // Skip if missing audio
          await Future.delayed(const Duration(milliseconds: 600));
          continue;
        }

        await _player.setSpeed(_currentSpeed);
        await _player.play();

        // Wait until completion or cancelled
        await _player.playerStateStream.firstWhere(
          (s) =>
              s.processingState == ProcessingState.completed ||
              !_isSequencePlaying,
        );

        // Gentle pause between tiles
        if (_isSequencePlaying) {
          await Future.delayed(const Duration(milliseconds: 350));
        }
      } catch (e) {
        debugPrint("Sequence item error ($id): $e");
      }
    }

    _isSequencePlaying = false;
    _currentlyPlayingItemId = null;
    _activeItemIdController.add(null);
    onSequenceCompleted?.call();
    _sequenceCompleter?.complete();
  }

  void stopSequence() {
    _isSequencePlaying = false;
    _player.stop();
    _currentlyPlayingItemId = null;
    _activeItemIdController.add(null);
  }

  // ─── Basic Playback Controls ────────────────────────────────────────────

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    await _player.play();
  }

  Future<void> stop() async {
    stopSequence();
    await _player.stop();
    _currentlyPlayingItemId = null;
    _activeItemIdController.add(null);
  }

  Future<void> dispose() async {
    _isDisposed = true;
    stopSequence();
    await _player.dispose();
    await _activeItemIdController.close();
    await _repeatCountController.close();
    await _speedController.close();
  }
}
