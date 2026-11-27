import "package:freezed_annotation/freezed_annotation.dart";
import "package:quran_learning/src/features/qaida/domain/entities/audio_cache_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/learning_stats.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";

part 'qaida_home_state.freezed.dart';

@freezed
abstract class QaidaHomeState with _$QaidaHomeState {
  const factory QaidaHomeState({
    @Default(true) bool isLoading,
    @Default([]) List<QaidaTrack> tracks,
    @Default("noorani") String selectedTrackId,
    @Default([]) List<QaidaLesson> lessons,
    @Default({}) Map<String, QaidaLessonProgress> progressMap,
    String? lastLessonId,
    @Default(0) int overallCompletedItems,
    @Default(0) int overallTotalItems,
    @Default(0.0) double overallMasteryPercent,
    @Default(LearningStats()) LearningStats stats,
    @Default({}) Map<String, LessonAudioCacheStatus> cacheStatusMap,
    @Default(0) int weakItemsTotal,
    @Default(0) int bookmarkCount,
    String? errorMessage,
  }) = _QaidaHomeState;
}
