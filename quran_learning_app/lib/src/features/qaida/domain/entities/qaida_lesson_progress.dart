import "package:freezed_annotation/freezed_annotation.dart";

part 'qaida_lesson_progress.freezed.dart';
part 'qaida_lesson_progress.g.dart';

@freezed
abstract class QaidaLessonProgress with _$QaidaLessonProgress {
  @JsonSerializable(explicitToJson: true)
  const factory QaidaLessonProgress({
    required String lessonId,
    @Default([]) List<String> completedItemIds,
    @Default(0) int quizBestScore,
    @Default(0) int stars,
    @Default([]) List<String> weakItemIds,
    required int updatedAt,
  }) = _QaidaLessonProgress;

  factory QaidaLessonProgress.fromJson(Map<String, dynamic> json) =>
      _$QaidaLessonProgressFromJson(json);
}
