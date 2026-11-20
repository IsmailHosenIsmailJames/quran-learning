import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part 'qaida_lesson.freezed.dart';
part 'qaida_lesson.g.dart';

@freezed
abstract class QaidaLesson with _$QaidaLesson {
  @JsonSerializable(explicitToJson: true)
  const factory QaidaLesson({
    required String lessonId,
    required String trackId,
    required int order,
    required String titleEn,
    required String titleBn,
    String? subtitleBn,
    String? subtitleEn,
    String? ruleSummaryBn,
    String? ruleSummaryEn,
    @Default("alphabet_grid") String lessonType,
    @Default(4) int gridColumns,
    @Default([]) List<QaidaItem> items,
  }) = _QaidaLesson;

  factory QaidaLesson.fromJson(Map<String, dynamic> json) =>
      _$QaidaLessonFromJson(json);
}
