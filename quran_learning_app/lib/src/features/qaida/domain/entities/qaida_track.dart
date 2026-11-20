import "package:freezed_annotation/freezed_annotation.dart";

part 'qaida_track.freezed.dart';
part 'qaida_track.g.dart';

@freezed
abstract class QaidaTrack with _$QaidaTrack {
  @JsonSerializable(explicitToJson: true)
  const factory QaidaTrack({
    required String trackId,
    required String titleBn,
    required String titleEn,
    String? descriptionBn,
    String? descriptionEn,
    @Default(0) int totalLessons,
    @Default([]) List<String> lessonFileNames,
  }) = _QaidaTrack;

  factory QaidaTrack.fromJson(Map<String, dynamic> json) =>
      _$QaidaTrackFromJson(json);
}
