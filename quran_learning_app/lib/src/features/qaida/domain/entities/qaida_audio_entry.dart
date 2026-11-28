import "package:freezed_annotation/freezed_annotation.dart";

part 'qaida_audio_entry.freezed.dart';
part 'qaida_audio_entry.g.dart';

@freezed
abstract class QaidaAudioEntry with _$QaidaAudioEntry {
  @JsonSerializable(explicitToJson: true)
  const factory QaidaAudioEntry({
    required String storageKey,
    required String url,
    @Default("default") String reciterId,
    @Default(false) bool isFallback,
    @Default(1) int version,
    int? durationMs,
    String? uploadedBy,
    int? updatedAt,
  }) = _QaidaAudioEntry;

  factory QaidaAudioEntry.fromJson(Map<String, dynamic> json) =>
      _$QaidaAudioEntryFromJson(json);
}
