import "dart:async";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_reciter.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/download_qaida_lesson_usecase.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/save_lesson_progress_usecase.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";

@injectable
class QaidaLessonCubit extends Cubit<QaidaLessonState> {
  final IQaidaRepository _repository;
  final QaidaAudioEngine _audioEngine;
  final SaveLessonProgressUseCase _saveLessonProgressUseCase;
  final DownloadQaidaLessonUseCase _downloadQaidaLessonUseCase;
  final QaidaProgressHiveDataSource _hiveDs;
  final QaidaManifestRemoteDataSource _manifestDs;

  StreamSubscription<String?>? _activeItemSub;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<Map<String, QaidaAudioEntry>>? _manifestSub;
  CancelToken? _downloadCancelToken;

  QaidaLessonCubit(
    this._repository,
    this._audioEngine,
    this._saveLessonProgressUseCase,
    this._downloadQaidaLessonUseCase,
    this._hiveDs,
    this._manifestDs,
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

  Future<void> initLesson(
    QaidaLesson lesson, {
    String? overrideReciterId,
    String? overrideReciterName,
  }) async {
    emit(state.copyWith(lesson: lesson, isLoading: true));
    await _hiveDs.setLastLessonId(lesson.trackId, lesson.lessonId);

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
    final showTrans = await _hiveDs.getShowTransliteration();
    final showTajweed = await _hiveDs.getShowTajweedColors();
    final speed = await _repository.getSavedPlaybackSpeed();
    final progress =
        await _saveLessonProgressUseCase.getProgress(effectiveLesson.lessonId);
    final practiceCounts =
        await _hiveDs.getLessonPracticeCounts(effectiveLesson.lessonId);

    final overrides = await _hiveDs.getLessonReciterOverrides();
    final globalReciterId = await _hiveDs.getSelectedReciterId();
    final isOverride =
        overrideReciterId == null && overrides.containsKey(effectiveLesson.lessonId);
    final activeReciterId = overrideReciterId ??
        overrides[effectiveLesson.lessonId] ??
        globalReciterId;
    final joinedReciter = _hiveDs.getJoinedReciterByIdSync(activeReciterId);
    final fallbackToDefault = await _hiveDs.getFallbackToDefaultAudio();
    final isOwnerRecording =
        _hiveDs.getLinkedReciterIdSync() == activeReciterId;
    final authToken =
        isOwnerRecording ? _hiveDs.getCloudSessionTokenSync() : null;

    final manifest = await _manifestDs.getLessonManifest(
      effectiveLesson.lessonId,
      trackId: effectiveLesson.trackId,
      reciterId: activeReciterId,
      joinCode: joinedReciter?.joinCode,
      authToken: authToken,
      fallbackToDefault: !isOwnerRecording && fallbackToDefault,
    );
    final isFullyCached = await _checkDownloadStatus(
      effectiveLesson,
      manifest,
      reciterId: activeReciterId,
    );

    emit(
      state.copyWith(
        isLoading: false,
        lesson: effectiveLesson,
        scriptType: script,
        showTransliteration: showTrans,
        showTajweedColors: showTajweed,
        playbackSpeed: speed,
        progress: progress,
        practiceCounts: practiceCounts,
        manifest: manifest,
        isFullyDownloaded: isFullyCached,
        activeReciterId: activeReciterId,
        isLessonReciterOverride: isOverride,
        activeReciterName: overrideReciterName ?? joinedReciter?.name,
      ),
    );

    await _audioEngine.setSpeed(speed);

    _subscribeManifest(
      effectiveLesson,
      reciterId: activeReciterId,
      joinCode: joinedReciter?.joinCode,
      authToken: authToken,
      fallbackToDefault: !isOwnerRecording && fallbackToDefault,
    );
  }

  void _subscribeManifest(
    QaidaLesson lesson, {
    required String reciterId,
    String? joinCode,
    String? authToken,
    required bool fallbackToDefault,
  }) {
    _manifestSub?.cancel();
    _manifestSub = _manifestDs
        .watchLessonManifest(
      lesson.lessonId,
      trackId: lesson.trackId,
      reciterId: reciterId,
      joinCode: joinCode,
      authToken: authToken,
      fallbackToDefault: fallbackToDefault,
    )
        .listen((newManifest) async {
      if (!isClosed) {
        final isDownloaded = await _checkDownloadStatus(
          lesson,
          newManifest,
          reciterId: reciterId,
        );
        emit(
          state.copyWith(
            manifest: newManifest,
            isFullyDownloaded: isDownloaded,
          ),
        );
      }
    });
  }

  Future<void> switchReciter({
    required String reciterId,
    required bool isOverride,
    QaidaReciter? reciterMeta,
  }) async {
    final lesson = state.lesson;
    if (lesson == null) return;
    await _audioEngine.stop();

    final joinedReciter = reciterMeta ?? _hiveDs.getJoinedReciterByIdSync(reciterId);
    final fallbackToDefault = await _hiveDs.getFallbackToDefaultAudio();
    final isOwnerRecording = _hiveDs.getLinkedReciterIdSync() == reciterId;
    final authToken =
        isOwnerRecording ? _hiveDs.getCloudSessionTokenSync() : null;

    final manifest = await _manifestDs.getLessonManifest(
      lesson.lessonId,
      trackId: lesson.trackId,
      reciterId: reciterId,
      joinCode: joinedReciter?.joinCode,
      authToken: authToken,
      fallbackToDefault: !isOwnerRecording && fallbackToDefault,
      forceRefresh: true,
    );
    final isDownloaded = await _checkDownloadStatus(
      lesson,
      manifest,
      reciterId: reciterId,
    );

    if (!isClosed) {
      emit(
        state.copyWith(
          activeReciterId: reciterId,
          isLessonReciterOverride: isOverride,
          activeReciterName: joinedReciter?.name,
          manifest: manifest,
          isFullyDownloaded: isDownloaded,
        ),
      );
    }

    _subscribeManifest(
      lesson,
      reciterId: reciterId,
      joinCode: joinedReciter?.joinCode,
      authToken: authToken,
      fallbackToDefault: !isOwnerRecording && fallbackToDefault,
    );
  }

  Future<void> refreshManifest() async {
    final lesson = state.lesson;
    if (lesson == null) return;
    final reciterId = state.activeReciterId;
    final joinedReciter = _hiveDs.getJoinedReciterByIdSync(reciterId);
    final fallbackToDefault = await _hiveDs.getFallbackToDefaultAudio();
    final isOwnerRecording = _hiveDs.getLinkedReciterIdSync() == reciterId;
    final authToken =
        isOwnerRecording ? _hiveDs.getCloudSessionTokenSync() : null;

    final manifest = await _manifestDs.getLessonManifest(
      lesson.lessonId,
      trackId: lesson.trackId,
      reciterId: reciterId,
      joinCode: joinedReciter?.joinCode,
      authToken: authToken,
      fallbackToDefault: !isOwnerRecording && fallbackToDefault,
      forceRefresh: true,
    );
    final isDownloaded = await _checkDownloadStatus(
      lesson,
      manifest,
      reciterId: reciterId,
    );
    if (!isClosed) {
      emit(
        state.copyWith(
          manifest: manifest,
          isFullyDownloaded: isDownloaded,
        ),
      );
    }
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
      final index =
          currentItems.indexWhere((i) => i.itemId == savedItem.itemId);
      if (index >= 0) {
        currentItems[index] = savedItem;
      } else {
        currentItems.add(savedItem);
      }
      currentItems.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

      final updatedLesson = state.lesson!.copyWith(items: currentItems);
      final isDownloaded =
          await _checkDownloadStatus(updatedLesson, state.manifest);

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
      final isDownloaded =
          await _checkDownloadStatus(updatedLesson, state.manifest);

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

  Future<bool> _checkDownloadStatus(
    QaidaLesson lesson,
    Map<String, QaidaAudioEntry> manifest, {
    String? reciterId,
  }) {
    final itemIds = lesson.items.map((i) => i.itemId).toList();
    final versions = {for (final e in manifest.entries) e.key: e.value.version};
    final itemReciterIds = {
      for (final e in manifest.entries) e.key: e.value.reciterId,
    };
    return _downloadQaidaLessonUseCase.isFullyDownloaded(
      reciterId: reciterId ?? state.activeReciterId,
      lessonId: lesson.lessonId,
      itemIds: itemIds,
      versions: versions,
      itemReciterIds: itemReciterIds,
    );
  }

  Future<void> refreshProgress() async {
    final lesson = state.lesson;
    if (lesson == null) return;
    final progress =
        await _saveLessonProgressUseCase.getProgress(lesson.lessonId);
    final practiceCounts =
        await _hiveDs.getLessonPracticeCounts(lesson.lessonId);
    if (!isClosed) {
      emit(
        state.copyWith(
          progress: progress,
          practiceCounts: practiceCounts,
        ),
      );
    }
  }

  // ─── Playback & Progress Actions ────────────────────────────────────────

  Future<bool> playItem(QaidaItem item, {double? temporarySpeed}) async {
    final lesson = state.lesson;
    if (lesson == null) return false;
    final entry = state.manifest[item.itemId];

    // Record local practice count & streak without prematurely marking Done (✓).
    // Quiz-verified mastery promotes items to `completedItemIds`.
    _hiveDs
        .incrementItemPracticeCount(lesson.lessonId, item.itemId)
        .then((counts) async {
      await _hiveDs.recordPracticeActivity(itemsIncrement: 1);
      if (!isClosed) {
        emit(state.copyWith(practiceCounts: counts));
      }
    });

    return _audioEngine.playItem(
      reciterId: entry?.reciterId ?? state.activeReciterId,
      trackId: lesson.trackId,
      lessonId: lesson.lessonId,
      itemId: item.itemId,
      audioUrl: entry?.url,
      version: entry?.version ?? 1,
      temporarySpeed: temporarySpeed,
    );
  }

  void toggleAutoPlaySequence() {
    final lesson = state.lesson;
    if (lesson == null) return;

    if (_audioEngine.isSequencePlaying) {
      _audioEngine.stopSequence();
      emit(state.copyWith(isSequencePlaying: false));
    } else {
      final items = lesson.items;
      final itemIds = items.map((i) => i.itemId).toList();
      final itemAudioUrls = {
        for (final item in items) item.itemId: state.manifest[item.itemId]?.url,
      };
      final itemVersions = {
        for (final item in items)
          item.itemId: state.manifest[item.itemId]?.version ?? 1,
      };
      final itemReciterIds = {
        for (final item in items)
          item.itemId:
              state.manifest[item.itemId]?.reciterId ?? state.activeReciterId,
      };

      _audioEngine.playLessonSequence(
        defaultReciterId: state.activeReciterId,
        trackId: lesson.trackId,
        lessonId: lesson.lessonId,
        itemIds: itemIds,
        itemAudioUrls: itemAudioUrls,
        itemVersions: itemVersions,
        itemReciterIds: itemReciterIds,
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

  void setScript(String script) {
    _repository.setPreferredScript(script);
    emit(state.copyWith(scriptType: script));
  }

  void toggleScript() {
    final next = state.scriptType == "indopak" ? "uthmani" : "indopak";
    setScript(next);
  }

  void toggleTransliteration() {
    final next = !state.showTransliteration;
    _hiveDs.setShowTransliteration(next);
    emit(state.copyWith(showTransliteration: next));
  }

  void toggleTajweedColors() {
    final next = !state.showTajweedColors;
    _hiveDs.setShowTajweedColors(next);
    emit(state.copyWith(showTajweedColors: next));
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

      final isFullyCached =
          await _checkDownloadStatus(state.lesson!, state.manifest);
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
