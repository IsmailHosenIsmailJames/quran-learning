import "dart:async";
import "dart:io";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";
import "package:just_audio/just_audio.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";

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
  int _repeatCount = 1;
  int _currentIteration = 0;
  bool _isDisposed = false;
  bool _isSequencePlaying = false;
  int _playRequestSeq = 0;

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

  // ─── Single Item Playback (Cache-First, Single-Flight) ──────────────────

  Future<bool> playItem({
    String reciterId = "default",
    String? trackId,
    required String lessonId,
    required String itemId,
    String? audioUrl,
    int version = 1,
    String ext = "m4a",
    double? temporarySpeed,
  }) async {
    final requestToken = ++_playRequestSeq;
    final resolvedTrack =
        trackId ?? QaidaAudioCacheDataSource.inferTrackId(lessonId);

    await _hostBridge.pauseExternalAudio();

    if (_isSequencePlaying) {
      _isSequencePlaying = false;
    }

    _currentlyPlayingItemId = itemId;
    _currentIteration = 1;
    if (!_isDisposed) _activeItemIdController.add(itemId);

    try {
      if (kIsWeb) {
        if (audioUrl != null && audioUrl.isNotEmpty) {
          await _player.stop();
          await _player.setUrl(audioUrl);
          await _player.setSpeed(temporarySpeed ?? _currentSpeed);
          await _player.play();
          return true;
        }
        _currentlyPlayingItemId = null;
        if (!_isDisposed) _activeItemIdController.add(null);
        return false;
      }

      // 1. Check local teacher recording OR local disk cache first
      File? localFile;
      try {
        localFile = await _cacheDataSource.resolvePlayableFile(
          reciterId: reciterId,
          preferLocalRecording: reciterId == "default",
          trackId: resolvedTrack,
          lessonId: lessonId,
          itemId: itemId,
          version: version,
          ext: ext,
        );
      } catch (e) {
        debugPrint("Local audio lookup skipped ($itemId): $e");
      }

      if (requestToken != _playRequestSeq || _isDisposed) return false;

      if (localFile != null) {
        await _playFromFile(
          localFile,
          speed: temporarySpeed ?? _currentSpeed,
        );
        return true;
      }

      // 2. If not cached and URL exists, download via single-flight cache first
      if (audioUrl != null && audioUrl.isNotEmpty) {
        try {
          localFile = await _cacheDataSource
              .downloadAndCacheAudio(
                url: audioUrl,
                reciterId: reciterId,
                trackId: resolvedTrack,
                lessonId: lessonId,
                itemId: itemId,
                version: version,
                ext: ext,
              )
              .timeout(const Duration(seconds: 6));

          if (requestToken != _playRequestSeq || _isDisposed) return false;

          await _playFromFile(
            localFile,
            speed: temporarySpeed ?? _currentSpeed,
          );
          return true;
        } catch (_) {
          if (requestToken != _playRequestSeq || _isDisposed) return false;
          // Fallback to direct stream if cache download timed out or failed
          await _player.stop();
          await _player.setUrl(audioUrl);
          await _player.setSpeed(temporarySpeed ?? _currentSpeed);
          await _player.play();
          return true;
        }
      }

      _currentlyPlayingItemId = null;
      if (!_isDisposed) _activeItemIdController.add(null);
      return false;
    } catch (e) {
      debugPrint("Error playing Qaida audio ($itemId): $e");
      if (requestToken == _playRequestSeq && !_isDisposed) {
        _currentlyPlayingItemId = null;
        _activeItemIdController.add(null);
      }
      return false;
    }
  }

  Future<void> _playFromFile(File file, {required double speed}) async {
    await _player.stop();
    await _player.setFilePath(file.path);
    await _player.setSpeed(speed);
    await _player.play();
  }

  void _handlePlaybackCompleted() async {
    if (_isSequencePlaying || _isDisposed) return;

    if (_repeatCount == -1 || _currentIteration < _repeatCount) {
      _currentIteration++;
      try {
        await _player.seek(Duration.zero);
        await _player.play();
        return;
      } catch (_) {}
    }

    _currentlyPlayingItemId = null;
    if (!_isDisposed) _activeItemIdController.add(null);
  }

  // ─── Sequence Auto-Play with Lookahead Prefetch ─────────────────────────

  Future<void> playLessonSequence({
    String defaultReciterId = "default",
    String? trackId,
    required String lessonId,
    required List<String> itemIds,
    required Map<String, String?> itemAudioUrls,
    Map<String, int>? itemVersions,
    Map<String, String>? itemReciterIds,
    void Function(String currentItemId)? onItemStarted,
    void Function()? onSequenceCompleted,
  }) async {
    if (itemIds.isEmpty) return;
    final resolvedTrack =
        trackId ?? QaidaAudioCacheDataSource.inferTrackId(lessonId);
    final seqToken = ++_playRequestSeq;

    await _hostBridge.pauseExternalAudio();
    _isSequencePlaying = true;

    for (int i = 0; i < itemIds.length; i++) {
      if (!_isSequencePlaying || seqToken != _playRequestSeq || _isDisposed) {
        break;
      }

      final id = itemIds[i];
      final url = itemAudioUrls[id];
      final version = itemVersions?[id] ?? 1;
      final reciterId = itemReciterIds?[id] ?? defaultReciterId;

      onItemStarted?.call(id);
      _currentlyPlayingItemId = id;
      if (!_isDisposed) _activeItemIdController.add(id);

      // Silently prefetch next 2 items in background
      if (!kIsWeb) {
        _prefetchAhead(
          defaultReciterId: defaultReciterId,
          trackId: resolvedTrack,
          lessonId: lessonId,
          itemIds: itemIds,
          startIndex: i + 1,
          count: 2,
          itemAudioUrls: itemAudioUrls,
          itemVersions: itemVersions,
          itemReciterIds: itemReciterIds,
        );
      }

      File? localFile;
      if (!kIsWeb) {
        try {
          localFile = await _cacheDataSource.resolvePlayableFile(
            reciterId: reciterId,
            preferLocalRecording: reciterId == "default",
            trackId: resolvedTrack,
            lessonId: lessonId,
            itemId: id,
            version: version,
          );
        } catch (_) {}
      }

      if (!_isSequencePlaying || seqToken != _playRequestSeq || _isDisposed) {
        break;
      }

      try {
        if (!kIsWeb && localFile == null && url != null && url.isNotEmpty) {
          localFile = await _cacheDataSource.downloadAndCacheAudio(
            url: url,
            reciterId: reciterId,
            trackId: resolvedTrack,
            lessonId: lessonId,
            itemId: id,
            version: version,
          );
        }

        if (!_isSequencePlaying || seqToken != _playRequestSeq || _isDisposed) {
          break;
        }

        await _player.stop();
        if (localFile != null) {
          await _player.setFilePath(localFile.path);
        } else if (url != null && url.isNotEmpty) {
          await _player.setUrl(url);
        } else {
          await Future.delayed(const Duration(milliseconds: 500));
          continue;
        }

        await _player.setSpeed(_currentSpeed);
        await _player.play();

        await _player.playerStateStream.firstWhere(
          (s) =>
              s.processingState == ProcessingState.completed ||
              !_isSequencePlaying ||
              seqToken != _playRequestSeq,
        );

        if (_isSequencePlaying && seqToken == _playRequestSeq) {
          await Future.delayed(const Duration(milliseconds: 300));
        }
      } catch (e) {
        debugPrint("Sequence item error ($id): $e");
      }
    }

    if (seqToken == _playRequestSeq) {
      _isSequencePlaying = false;
      _currentlyPlayingItemId = null;
      if (!_isDisposed) _activeItemIdController.add(null);
      onSequenceCompleted?.call();
    }
  }

  void _prefetchAhead({
    required String defaultReciterId,
    required String trackId,
    required String lessonId,
    required List<String> itemIds,
    required int startIndex,
    required int count,
    required Map<String, String?> itemAudioUrls,
    Map<String, int>? itemVersions,
    Map<String, String>? itemReciterIds,
  }) {
    final end = (startIndex + count).clamp(0, itemIds.length);
    for (int j = startIndex; j < end; j++) {
      final nextId = itemIds[j];
      final nextUrl = itemAudioUrls[nextId];
      if (nextUrl != null && nextUrl.isNotEmpty) {
        final nextVer = itemVersions?[nextId] ?? 1;
        final nextReciter = itemReciterIds?[nextId] ?? defaultReciterId;
        _cacheDataSource
            .downloadAndCacheAudio(
              url: nextUrl,
              reciterId: nextReciter,
              trackId: trackId,
              lessonId: lessonId,
              itemId: nextId,
              version: nextVer,
            )
            .catchError((_) => File(""));
      }
    }
  }

  void stopSequence() {
    _playRequestSeq++;
    _isSequencePlaying = false;
    _player.stop();
    _currentlyPlayingItemId = null;
    if (!_isDisposed) _activeItemIdController.add(null);
  }

  Future<void> pause() async => _player.pause();
  Future<void> resume() async => _player.play();

  Future<void> stop() async {
    stopSequence();
    await _player.stop();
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
