import "dart:async";
import "dart:math";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";

@LazySingleton(as: IQaidaRepository)
class QaidaRepositoryImpl implements IQaidaRepository {
  final QaidaCurriculumLocalDataSource _curriculumLocalDs;
  final QaidaCurriculumRemoteDataSource _curriculumRemoteDs;
  final QaidaProgressHiveDataSource _progressHiveDs;
  final QaidaManifestRemoteDataSource _manifestRemoteDs;
  final QaidaAudioCacheDataSource _audioCacheDs;
  final QaidaAudioEngine _audioEngine;

  QaidaRepositoryImpl(
    this._curriculumLocalDs,
    this._curriculumRemoteDs,
    this._progressHiveDs,
    this._manifestRemoteDs,
    this._audioCacheDs,
    this._audioEngine,
  );

  @override
  Future<List<QaidaTrack>> getTracks() => _curriculumLocalDs.getTracks();

  @override
  Future<QaidaLesson> getLessonDetail({
    required String trackId,
    required String lessonFileName,
  }) async {
    final baseLesson = await _curriculumLocalDs.getLessonDetail(
      trackId: trackId,
      lessonFileName: lessonFileName,
    );

    try {
      final customItems = await _curriculumRemoteDs.getCustomLessonItems(
        trackId: trackId,
        lessonId: baseLesson.lessonId,
      );

      if (customItems.isNotEmpty) {
        final Map<String, QaidaItem> itemMap = {};
        for (final item in baseLesson.items) {
          itemMap[item.itemId] = item;
        }
        for (final item in customItems) {
          itemMap[item.itemId] = item;
        }
        final mergedItems = itemMap.values.toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        return baseLesson.copyWith(items: mergedItems);
      }
    } catch (e) {
      debugPrint(
        "Warning merging local custom items for lesson ${baseLesson.lessonId}: $e",
      );
    }

    return baseLesson;
  }

  @override
  Future<List<QaidaItem>> getCustomLessonItems({
    required String trackId,
    required String lessonId,
  }) =>
      _curriculumRemoteDs.getCustomLessonItems(
        trackId: trackId,
        lessonId: lessonId,
      );

  @override
  Future<QaidaItem> saveCustomLessonItem({
    required String trackId,
    required String lessonId,
    required QaidaItem item,
  }) =>
      _curriculumRemoteDs.saveCustomLessonItem(
        trackId: trackId,
        lessonId: lessonId,
        item: item,
      );

  @override
  Future<bool> deleteCustomLessonItem({
    required String trackId,
    required String lessonId,
    required String itemId,
  }) =>
      _curriculumRemoteDs.deleteCustomLessonItem(
        trackId: trackId,
        lessonId: lessonId,
        itemId: itemId,
      );

  @override
  Future<List<MakhrajPreset>> getMakhrajPresets() =>
      _curriculumRemoteDs.getMakhrajPresets();

  @override
  Future<Map<String, List<QaidaItem>>> getAllCustomLessonItems(
    String trackId,
  ) =>
      _curriculumRemoteDs.getAllCustomLessonItems(trackId);

  @override
  Future<QaidaLessonProgress?> getLessonProgress(String lessonId) =>
      _progressHiveDs.getLessonProgress(lessonId);

  @override
  Future<Map<String, QaidaLessonProgress>> getAllProgress() =>
      _progressHiveDs.getAllProgress();

  @override
  Future<void> saveLessonProgress(QaidaLessonProgress progress) =>
      _progressHiveDs.saveLessonProgress(progress);

  @override
  Future<void> markItemCompleted(String lessonId, String itemId) =>
      _progressHiveDs.markItemCompleted(lessonId, itemId);

  @override
  Future<void> recordQuizResult({
    required String lessonId,
    required int score,
    required int stars,
    List<String>? weakItems,
    List<String>? masteredItems,
  }) =>
      _progressHiveDs.recordQuizResult(
        lessonId: lessonId,
        score: score,
        stars: stars,
        weakItems: weakItems,
        masteredItems: masteredItems,
      );

  @override
  Future<Map<String, QaidaAudioEntry>> getLessonAudioManifest(
    String lessonId,
  ) =>
      _manifestRemoteDs.getLessonManifest(lessonId);

  @override
  Stream<Map<String, QaidaAudioEntry>> watchLessonAudioManifest(
    String lessonId,
  ) =>
      _manifestRemoteDs.watchLessonManifest(lessonId);

  @override
  Future<bool> playItemAudio({
    required String lessonId,
    required String itemId,
    String? audioUrl,
    int version = 1,
  }) {
    return _audioEngine.playItem(
      lessonId: lessonId,
      itemId: itemId,
      audioUrl: audioUrl,
      version: version,
    );
  }

  @override
  Future<void> playLessonSequence({
    required String lessonId,
    required List<String> itemIds,
    required Map<String, String?> itemAudioUrls,
    Map<String, int>? itemVersions,
    void Function(String currentItemId)? onItemStarted,
    void Function()? onSequenceCompleted,
  }) {
    return _audioEngine.playLessonSequence(
      lessonId: lessonId,
      itemIds: itemIds,
      itemAudioUrls: itemAudioUrls,
      itemVersions: itemVersions,
      onItemStarted: onItemStarted,
      onSequenceCompleted: onSequenceCompleted,
    );
  }

  @override
  Future<void> stopAudio() => _audioEngine.stop();

  @override
  Future<void> pauseAudio() => _audioEngine.pause();

  @override
  Future<void> resumeAudio() => _audioEngine.resume();

  @override
  Future<void> setPlaybackSpeed(double speed) async {
    await _audioEngine.setSpeed(speed);
    await _progressHiveDs.setPlaybackSpeed(speed);
  }

  @override
  void setRepeatCount(int count) => _audioEngine.setRepeatCount(count);

  @override
  Future<bool> isLessonFullyDownloaded({
    String reciterId = "default",
    required String lessonId,
    required List<String> itemIds,
    Map<String, int>? versions,
    Map<String, String>? itemReciterIds,
  }) {
    return _audioCacheDs.isLessonFullyCached(
      reciterId: reciterId,
      lessonId: lessonId,
      itemIds: itemIds,
      versions: versions,
      itemReciterIds: itemReciterIds,
    );
  }

  /// Downloads all remote audio entries in a lesson with a concurrency pool of 4.
  @override
  Future<void> downloadLessonAudio({
    required String lessonId,
    required Map<String, QaidaAudioEntry> entries,
    void Function(double progress, int downloadedCount, int totalCount)?
        onProgress,
    CancelToken? cancelToken,
  }) async {
    final list = entries.entries.toList();
    final total = list.length;
    if (total == 0) {
      onProgress?.call(1.0, 0, 0);
      return;
    }

    final trackId = QaidaAudioCacheDataSource.inferTrackId(lessonId);
    int completed = 0;
    int nextIndex = 0;
    final workerCount = min(4, total);

    Future<void> runWorker() async {
      while (true) {
        if (cancelToken?.isCancelled == true) break;
        final idx = nextIndex++;
        if (idx >= total) break;

        final entry = list[idx];
        final itemId = entry.key;
        final audioEntry = entry.value;

        try {
          await _audioCacheDs.downloadAndCacheAudio(
            url: audioEntry.url,
            reciterId: audioEntry.reciterId,
            trackId: trackId,
            lessonId: lessonId,
            itemId: itemId,
            version: audioEntry.version,
            cancelToken: cancelToken,
          );
        } catch (e) {
          if (e is! DioException || e.type != DioExceptionType.cancel) {
            debugPrint("Error downloading $itemId: $e");
          }
        } finally {
          completed++;
          onProgress?.call(completed / total, completed, total);
        }
      }
    }

    await Future.wait(List.generate(workerCount, (_) => runWorker()));
  }

  @override
  Future<String> getSelectedTrackId() => _progressHiveDs.getSelectedTrackId();

  @override
  Future<void> setSelectedTrackId(String trackId) =>
      _progressHiveDs.setSelectedTrackId(trackId);

  @override
  Future<String> getPreferredScript() => _progressHiveDs.getPreferredScript();

  @override
  Future<void> setPreferredScript(String script) =>
      _progressHiveDs.setPreferredScript(script);

  @override
  Future<double> getSavedPlaybackSpeed() =>
      _progressHiveDs.getPlaybackSpeed();
}
