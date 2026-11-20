import "package:freezed_annotation/freezed_annotation.dart";

part 'makhraj_info.freezed.dart';
part 'makhraj_info.g.dart';

@freezed
abstract class MakhrajInfo with _$MakhrajInfo {
  @JsonSerializable(explicitToJson: true)
  const factory MakhrajInfo({
    required String zoneKey,
    required String titleBn,
    String? titleEn,
    required String guideBn,
    String? guideEn,
  }) = _MakhrajInfo;

  factory MakhrajInfo.fromJson(Map<String, dynamic> json) =>
      _$MakhrajInfoFromJson(json);
}
