import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";

@LazySingleton(as: IQaidaRepository)
class QaidaRepositoryImpl implements IQaidaRepository {
  final QaidaCurriculumLocalDataSource _curriculumLocalDs;
  final QaidaProgressHiveDataSource _progressHiveDs;
  final QaidaManifestRemoteDataSource _manifestRemoteDs;
  final QaidaAudioCacheDataSource _audioCacheDs;
  final QaidaAudioEngine _audioEngine;

  QaidaRepositoryImpl(
    this._curriculumLocalDs,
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
  }) =>
      _curriculumLocalDs.getLessonDetail(
        trackId: trackId,
        lessonFileName: lessonFileName,
      );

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
  }) =>
      _progressHiveDs.recordQuizResult(
        lessonId: lessonId,
        score: score,
        stars: stars,
        weakItems: weakItems,
      );

  @override
  Future<Map<String, QaidaAudioEntry>> getLessonAudioManifest(String lessonId) =>
      _manifestRemoteDs.getLessonManifest(lessonId);

  @override
  Stream<Map<String, QaidaAudioEntry>> watchLessonAudioManifest(String lessonId) =>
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
    required String lessonId,
    required List<String> itemIds,
    Map<String, int>? versions,
  }) {
    return _audioCacheDs.isLessonFullyCached(
      lessonId: lessonId,
      itemIds: itemIds,
      versions: versions,
    );
  }

  @override
  Future<void> downloadLessonAudio({
    required String lessonId,
    required Map<String, QaidaAudioEntry> entries,
    void Function(double progress, int downloadedCount, int totalCount)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final total = entries.length;
    if (total == 0) return;

    int downloaded = 0;
    for (final entry in entries.entries) {
      if (cancelToken?.isCancelled == true) break;
      final itemId = entry.key;
      final audioEntry = entry.value;

      try {
        await _audioCacheDs.downloadAndCacheAudio(
          url: audioEntry.url,
          lessonId: lessonId,
          itemId: itemId,
          version: audioEntry.version,
          cancelToken: cancelToken,
        );
        downloaded++;
        onProgress?.call(downloaded / total, downloaded, total);
      } catch (e) {
        debugPrint("Error downloading $itemId: $e");
      }
    }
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
