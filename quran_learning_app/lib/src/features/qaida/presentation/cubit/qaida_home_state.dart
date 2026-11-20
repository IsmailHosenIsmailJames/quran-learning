import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:freezed_annotation/freezed_annotation.dart";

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
    String? errorMessage,
  }) = _QaidaHomeState;
}
