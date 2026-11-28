import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/entities/audio_cache_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/get_lesson_detail_usecase.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/get_qaida_tracks_usecase.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_state.dart";

@injectable
class QaidaHomeCubit extends Cubit<QaidaHomeState> {
  final GetQaidaTracksUseCase _getTracksUseCase;
  final GetLessonDetailUseCase _getLessonDetailUseCase;
  final IQaidaRepository _repository;
  final QaidaProgressHiveDataSource _hiveDs;
  final QaidaAudioCacheDataSource _cacheDs;
  final QaidaManifestRemoteDataSource _manifestDs;

  QaidaHomeCubit(
    this._getTracksUseCase,
    this._getLessonDetailUseCase,
    this._repository,
    this._hiveDs,
    this._cacheDs,
    this._manifestDs,
  ) : super(const QaidaHomeState());

  Future<void> loadHomeData() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final tracks = await _getTracksUseCase();
      final savedTrackId = await _repository.getSelectedTrackId();
      final activeTrackId = tracks.any((t) => t.trackId == savedTrackId)
          ? savedTrackId
          : (tracks.isNotEmpty ? tracks.first.trackId : "noorani");

      final lessons = await _loadLessonsForTrack(activeTrackId, tracks);
      final progressMap = await _repository.getAllProgress();
      final stats = await _hiveDs.getLearningStats();
      final bookmarks = await _hiveDs.getBookmarks();
      final lastLessonId = await _hiveDs.getLastLessonId(activeTrackId);

      final metrics = _calculateMetrics(lessons, progressMap);
      final cacheStatusMap = await _computeCacheStatuses(lessons);

      emit(
        state.copyWith(
          isLoading: false,
          tracks: tracks,
          selectedTrackId: activeTrackId,
          lessons: lessons,
          progressMap: progressMap,
          lastLessonId: _resolveContinueLessonId(
            lessons,
            progressMap,
            lastLessonId,
          ),
          overallCompletedItems: metrics.completed,
          overallTotalItems: metrics.total,
          overallMasteryPercent: metrics.percent,
          stats: stats,
          cacheStatusMap: cacheStatusMap,
          weakItemsTotal: _countWeakItems(progressMap),
          bookmarkCount: bookmarks.length,
        ),
      );
    } catch (e) {
      debugPrint("Error loading Qaida home data: $e");
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> selectTrack(String trackId) async {
    if (state.selectedTrackId == trackId && state.lessons.isNotEmpty) return;

    emit(state.copyWith(isLoading: true, selectedTrackId: trackId));
    await _repository.setSelectedTrackId(trackId);

    try {
      final lessons = await _loadLessonsForTrack(trackId, state.tracks);
      final progressMap = await _repository.getAllProgress();
      final stats = await _hiveDs.getLearningStats();
      final bookmarks = await _hiveDs.getBookmarks();
      final lastLessonId = await _hiveDs.getLastLessonId(trackId);
      final metrics = _calculateMetrics(lessons, progressMap);
      final cacheStatusMap = await _computeCacheStatuses(lessons);

      emit(
        state.copyWith(
          isLoading: false,
          selectedTrackId: trackId,
          lessons: lessons,
          progressMap: progressMap,
          lastLessonId: _resolveContinueLessonId(
            lessons,
            progressMap,
            lastLessonId,
          ),
          overallCompletedItems: metrics.completed,
          overallTotalItems: metrics.total,
          overallMasteryPercent: metrics.percent,
          stats: stats,
          cacheStatusMap: cacheStatusMap,
          weakItemsTotal: _countWeakItems(progressMap),
          bookmarkCount: bookmarks.length,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> refreshProgress() async {
    final progressMap = await _repository.getAllProgress();
    final stats = await _hiveDs.getLearningStats();
    final bookmarks = await _hiveDs.getBookmarks();
    final lastLessonId = await _hiveDs.getLastLessonId(state.selectedTrackId);
    final metrics = _calculateMetrics(state.lessons, progressMap);
    final cacheStatusMap = await _computeCacheStatuses(state.lessons);

    if (!isClosed) {
      emit(
        state.copyWith(
          progressMap: progressMap,
          lastLessonId: _resolveContinueLessonId(
            state.lessons,
            progressMap,
            lastLessonId,
          ),
          overallCompletedItems: metrics.completed,
          overallTotalItems: metrics.total,
          overallMasteryPercent: metrics.percent,
          stats: stats,
          cacheStatusMap: cacheStatusMap,
          weakItemsTotal: _countWeakItems(progressMap),
          bookmarkCount: bookmarks.length,
        ),
      );
    }
  }

  Future<List<QaidaLesson>> _loadLessonsForTrack(
    String trackId,
    List<QaidaTrack> tracks,
  ) async {
    final track = tracks.firstWhere(
      (t) => t.trackId == trackId,
      orElse: () => tracks.isNotEmpty
          ? tracks.first
          : const QaidaTrack(trackId: "noorani", titleBn: "", titleEn: ""),
    );

    final List<QaidaLesson> loaded = [];
    for (final fileName in track.lessonFileNames) {
      try {
        final lesson = await _getLessonDetailUseCase(
          trackId: trackId,
          lessonFileName: fileName,
        );
        loaded.add(lesson);
      } catch (e) {
        debugPrint("Error loading lesson $fileName in $trackId: $e");
      }
    }
    return loaded;
  }

  Future<Map<String, LessonAudioCacheStatus>> _computeCacheStatuses(
    List<QaidaLesson> lessons,
  ) async {
    if (kIsWeb) return const {};
    try {
      final fallback = await _hiveDs.getFallbackToDefaultAudio();
      final futures = lessons.map((lesson) async {
        final reciterId =
            _hiveDs.getEffectiveReciterIdForLessonSync(lesson.lessonId);
        final joined = _hiveDs.getJoinedReciterByIdSync(reciterId);
        final manifest = await _manifestDs.getLessonManifest(
          lesson.lessonId,
          trackId: lesson.trackId,
          reciterId: reciterId,
          joinCode: joined?.joinCode,
          fallbackToDefault: fallback,
        );
        final status = await _cacheDs.getLessonCacheStatus(
          reciterId: reciterId,
          trackId: lesson.trackId,
          lessonId: lesson.lessonId,
          itemIds: lesson.items.map((i) => i.itemId).toList(),
          manifest: manifest,
        );
        return MapEntry(lesson.lessonId, status);
      });
      final entries = await Future.wait(futures);
      return Map<String, LessonAudioCacheStatus>.fromEntries(entries);
    } catch (e) {
      debugPrint("Cache status check skipped: $e");
      return const {};
    }
  }

  String? _resolveContinueLessonId(
    List<QaidaLesson> lessons,
    Map<String, QaidaLessonProgress> progressMap,
    String? savedLastLessonId,
  ) {
    if (lessons.isEmpty) return null;
    if (savedLastLessonId != null &&
        lessons.any((l) => l.lessonId == savedLastLessonId)) {
      return savedLastLessonId;
    }
    for (final l in lessons) {
      final p = progressMap[l.lessonId];
      if (p == null || p.stars == 0) {
        return l.lessonId;
      }
    }
    return lessons.first.lessonId;
  }

  int _countWeakItems(Map<String, QaidaLessonProgress> progressMap) {
    final unique = <String>{};
    for (final entry in progressMap.entries) {
      for (final itemId in entry.value.weakItemIds) {
        unique.add("${entry.key}::$itemId");
      }
    }
    return unique.length;
  }

  ({int completed, int total, double percent}) _calculateMetrics(
    List<QaidaLesson> lessons,
    Map<String, QaidaLessonProgress> progressMap,
  ) {
    final int total = lessons.length;
    int completed = 0;

    for (final lesson in lessons) {
      final prog = progressMap[lesson.lessonId];
      if (prog != null && prog.stars > 0) {
        completed += 1;
      }
    }

    final double percent =
        total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;
    return (completed: completed, total: total, percent: percent);
  }
}
