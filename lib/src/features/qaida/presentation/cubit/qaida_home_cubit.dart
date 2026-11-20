import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/get_lesson_detail_usecase.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/get_qaida_tracks_usecase.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_state.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";

@injectable
class QaidaHomeCubit extends Cubit<QaidaHomeState> {
  final GetQaidaTracksUseCase _getTracksUseCase;
  final GetLessonDetailUseCase _getLessonDetailUseCase;
  final IQaidaRepository _repository;

  QaidaHomeCubit(
    this._getTracksUseCase,
    this._getLessonDetailUseCase,
    this._repository,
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

      final metrics = _calculateMetrics(lessons, progressMap);

      emit(
        state.copyWith(
          isLoading: false,
          tracks: tracks,
          selectedTrackId: activeTrackId,
          lessons: lessons,
          progressMap: progressMap,
          overallCompletedItems: metrics.completed,
          overallTotalItems: metrics.total,
          overallMasteryPercent: metrics.percent,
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
      final metrics = _calculateMetrics(lessons, progressMap);

      emit(
        state.copyWith(
          isLoading: false,
          selectedTrackId: trackId,
          lessons: lessons,
          progressMap: progressMap,
          overallCompletedItems: metrics.completed,
          overallTotalItems: metrics.total,
          overallMasteryPercent: metrics.percent,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> refreshProgress() async {
    final progressMap = await _repository.getAllProgress();
    final metrics = _calculateMetrics(state.lessons, progressMap);
    emit(
      state.copyWith(
        progressMap: progressMap,
        overallCompletedItems: metrics.completed,
        overallTotalItems: metrics.total,
        overallMasteryPercent: metrics.percent,
      ),
    );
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

    final double percent = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;
    return (completed: completed, total: total, percent: percent);
  }
}
