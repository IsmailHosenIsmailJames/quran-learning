import "dart:async";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/download_qaida_lesson_usecase.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/save_lesson_progress_usecase.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/watch_audio_manifest_usecase.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";

@injectable
class QaidaLessonCubit extends Cubit<QaidaLessonState> {
  final IQaidaRepository _repository;
  final QaidaAudioEngine _audioEngine;
  final WatchAudioManifestUseCase _watchAudioManifestUseCase;
  final SaveLessonProgressUseCase _saveLessonProgressUseCase;
  final DownloadQaidaLessonUseCase _downloadQaidaLessonUseCase;

  StreamSubscription<String?>? _activeItemSub;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<Map<String, QaidaAudioEntry>>? _manifestSub;
  CancelToken? _downloadCancelToken;

  QaidaLessonCubit(
    this._repository,
    this._audioEngine,
    this._watchAudioManifestUseCase,
    this._saveLessonProgressUseCase,
    this._downloadQaidaLessonUseCase,
  ) : super(const QaidaLessonState()) {
    _initEngineSubscriptions();
  }

  void _initEngineSubscriptions() {
    _activeItemSub = _audioEngine.activeItemIdStream.listen((itemId) {
      if (!isClosed) {
        emit(
          state.copyWith(
            activePlayingItemId: itemId,
            isSequencePlaying: _audioEngine.isSequencePlaying,
          ),
        );
      }
    });

    _playingSub = _audioEngine.isPlayingStream.listen((playing) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isPlaying: playing,
            isSequencePlaying: _audioEngine.isSequencePlaying,
          ),
        );
      }
    });
  }

  Future<void> initLesson(QaidaLesson lesson) async {
    emit(state.copyWith(lesson: lesson, isLoading: true));

    // Fetch any custom items already registered for this lesson
    QaidaLesson effectiveLesson = lesson;
    try {
      final customItems = await _repository.getCustomLessonItems(
        trackId: lesson.trackId,
        lessonId: lesson.lessonId,
      );
      if (customItems.isNotEmpty) {
        final Map<String, QaidaItem> itemMap = {};
        for (final item in lesson.items) {
          itemMap[item.itemId] = item;
        }
        for (final item in customItems) {
          itemMap[item.itemId] = item;
        }
        final mergedItems = itemMap.values.toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
        effectiveLesson = lesson.copyWith(items: mergedItems);
      }
    } catch (e) {
      debugPrint("Initial custom items load error: $e");
    }

    final script = await _repository.getPreferredScript();
    final speed = await _repository.getSavedPlaybackSpeed();
    final progress = await _saveLessonProgressUseCase.getProgress(effectiveLesson.lessonId);

    // Initial one-time manifest load
    final manifest = await _watchAudioManifestUseCase.getOnce(effectiveLesson.lessonId);
    final isFullyCached = await _checkDownloadStatus(effectiveLesson, manifest);

    emit(
      state.copyWith(
        isLoading: false,
        lesson: effectiveLesson,
        scriptType: script,
        playbackSpeed: speed,
        progress: progress,
        manifest: manifest,
        isFullyDownloaded: isFullyCached,
      ),
    );

    // Set engine speed
    await _audioEngine.setSpeed(speed);

    // Subscribe to live manifest changes
    _manifestSub?.cancel();
    _manifestSub = _watchAudioManifestUseCase(effectiveLesson.lessonId).listen((newManifest) async {
      if (!isClosed) {
        final isDownloaded = await _checkDownloadStatus(effectiveLesson, newManifest);
        emit(
          state.copyWith(
            manifest: newManifest,
            isFullyDownloaded: isDownloaded,
          ),
        );
      }
    });
  }

  Future<void> addOrUpdateCustomItem(QaidaItem item) async {
    if (state.lesson == null) return;
    try {
      final savedItem = await _repository.saveCustomLessonItem(
        trackId: state.lesson!.trackId,
        lessonId: state.lesson!.lessonId,
        item: item,
      );

      final currentItems = List<QaidaItem>.from(state.lesson!.items);
      final index = currentItems.indexWhere((i) => i.itemId == savedItem.itemId);
      if (index >= 0) {
        currentItems[index] = savedItem;
      } else {
        currentItems.add(savedItem);
      }
      currentItems.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

      final updatedLesson = state.lesson!.copyWith(items: currentItems);
      final isDownloaded = await _checkDownloadStatus(updatedLesson, state.manifest);

      emit(
        state.copyWith(
          lesson: updatedLesson,
          isFullyDownloaded: isDownloaded,
        ),
      );
    } catch (e) {
      debugPrint("Error in addOrUpdateCustomItem: $e");
      rethrow;
    }
  }

  Future<void> removeCustomItem(String itemId) async {
    if (state.lesson == null) return;
    try {
      await _repository.deleteCustomLessonItem(
        trackId: state.lesson!.trackId,
        lessonId: state.lesson!.lessonId,
        itemId: itemId,
      );

      final currentItems = List<QaidaItem>.from(state.lesson!.items);
      currentItems.removeWhere((i) => i.itemId == itemId);

      final updatedLesson = state.lesson!.copyWith(items: currentItems);
      final isDownloaded = await _checkDownloadStatus(updatedLesson, state.manifest);

      emit(
        state.copyWith(
          lesson: updatedLesson,
          isFullyDownloaded: isDownloaded,
        ),
      );
    } catch (e) {
      debugPrint("Error in removeCustomItem: $e");
      rethrow;
    }
  }

  Future<void> reloadLessonItems() async {
    if (state.lesson == null) return;
    try {
      final customItems = await _repository.getCustomLessonItems(
        trackId: state.lesson!.trackId,
        lessonId: state.lesson!.lessonId,
      );

      if (customItems.isNotEmpty) {
        final Map<String, QaidaItem> itemMap = {};
        for (final item in state.lesson!.items) {
          itemMap[item.itemId] = item;
        }
        for (final item in customItems) {
          itemMap[item.itemId] = item;
        }
        final mergedItems = itemMap.values.toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        emit(state.copyWith(lesson: state.lesson!.copyWith(items: mergedItems)));
      }
    } catch (e) {
      debugPrint("Error reloading lesson items: $e");
    }
  }

  Future<bool> _checkDownloadStatus(
    QaidaLesson lesson,
    Map<String, QaidaAudioEntry> manifest,
  ) {
    final itemIds = lesson.items.map((i) => i.itemId).toList();
    final versions = {for (final e in manifest.entries) e.key: e.value.version};
    return _downloadQaidaLessonUseCase.isFullyDownloaded(
      lessonId: lesson.lessonId,
      itemIds: itemIds,
      versions: versions,
    );
  }

  // ─── Playback & Progress Actions ────────────────────────────────────────

  Future<bool> playItem(QaidaItem item) async {
    if (state.lesson == null) return false;
    final entry = state.manifest[item.itemId];

    return await _audioEngine.playItem(
      lessonId: state.lesson!.lessonId,
      itemId: item.itemId,
      audioUrl: entry?.url,
      version: entry?.version ?? 1,
    );
  }

  void toggleAutoPlaySequence() {
    if (state.lesson == null) return;

    if (_audioEngine.isSequencePlaying) {
      _audioEngine.stopSequence();
      emit(state.copyWith(isSequencePlaying: false));
    } else {
      final items = state.lesson!.items;
      final itemIds = items.map((i) => i.itemId).toList();
      final itemAudioUrls = {
        for (final item in items) item.itemId: state.manifest[item.itemId]?.url,
      };
      final itemVersions = {
        for (final item in items) item.itemId: state.manifest[item.itemId]?.version ?? 1,
      };

      _audioEngine.playLessonSequence(
        lessonId: state.lesson!.lessonId,
        itemIds: itemIds,
        itemAudioUrls: itemAudioUrls,
        itemVersions: itemVersions,
        onItemStarted: (_) {},
        onSequenceCompleted: () {
          if (!isClosed) {
            emit(state.copyWith(isSequencePlaying: false));
          }
        },
      );
      emit(state.copyWith(isSequencePlaying: true));
    }
  }

  Future<void> setSpeed(double speed) async {
    await _repository.setPlaybackSpeed(speed);
    await _audioEngine.setSpeed(speed);
    emit(state.copyWith(playbackSpeed: speed));
  }

  void setRepeatCount(int count) {
    _audioEngine.setRepeatCount(count);
    emit(state.copyWith(repeatCount: count));
  }

  void toggleScript() {
    final next = state.scriptType == "indopak" ? "uthmani" : "indopak";
    _repository.setPreferredScript(next);
    emit(state.copyWith(scriptType: next));
  }

  void toggleTransliteration() {
    emit(state.copyWith(showTransliteration: !state.showTransliteration));
  }

  void toggleTajweedColors() {
    emit(state.copyWith(showTajweedColors: !state.showTajweedColors));
  }

  // ─── Bulk Lesson Download ───────────────────────────────────────────────

  Future<void> downloadLessonAudio() async {
    if (state.lesson == null || state.isDownloading) return;

    _downloadCancelToken = CancelToken();
    emit(state.copyWith(isDownloading: true, downloadProgress: 0.0));

    try {
      await _downloadQaidaLessonUseCase(
        lessonId: state.lesson!.lessonId,
        entries: state.manifest,
        cancelToken: _downloadCancelToken,
        onProgress: (progress, downloaded, total) {
          if (!isClosed) {
            emit(state.copyWith(downloadProgress: progress));
          }
        },
      );

      final isFullyCached = await _checkDownloadStatus(state.lesson!, state.manifest);
      if (!isClosed) {
        emit(
          state.copyWith(
            isDownloading: false,
            isFullyDownloaded: isFullyCached,
            downloadProgress: 1.0,
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(isDownloading: false, errorMessage: e.toString()));
      }
    }
  }

  void cancelDownload() {
    _downloadCancelToken?.cancel();
    emit(state.copyWith(isDownloading: false));
  }

  @override
  Future<void> close() {
    _activeItemSub?.cancel();
    _playingSub?.cancel();
    _manifestSub?.cancel();
    _downloadCancelToken?.cancel();
    _audioEngine.stop();
    return super.close();
  }
}
