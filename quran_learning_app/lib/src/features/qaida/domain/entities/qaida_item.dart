import "package:quran_learning/src/features/qaida/domain/entities/makhraj_info.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part 'qaida_item.freezed.dart';
part 'qaida_item.g.dart';

@freezed
abstract class QaidaItemForms with _$QaidaItemForms {
  @JsonSerializable(explicitToJson: true)
  const factory QaidaItemForms({
    String? isolated,
    String? initial,
    String? medial,
    @JsonKey(name: "final") String? finalForm,
  }) = _QaidaItemForms;

  factory QaidaItemForms.fromJson(Map<String, dynamic> json) =>
      _$QaidaItemFormsFromJson(json);
}

@freezed
abstract class QaidaItem with _$QaidaItem {
  @JsonSerializable(explicitToJson: true)
  const factory QaidaItem({
    required String itemId,
    required String arabicIndopak,
    required String arabicUthmani,
    required String transliterationEn,
    required String transliterationBn,
    @Default("none") String tajweedTag,
    MakhrajInfo? makhraj,
    QaidaItemForms? forms,
    List<String>? breakdownComponents,
    String? vowelCategory,
    String? hintBn,
    String? hintEn,
    required int displayOrder,
    @Default(false) bool isCustom,
  }) = _QaidaItem;

  factory QaidaItem.fromJson(Map<String, dynamic> json) =>
      _$QaidaItemFromJson(json);
}
