// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qaida_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QaidaItemForms _$QaidaItemFormsFromJson(Map<String, dynamic> json) =>
    _QaidaItemForms(
      isolated: json['isolated'] as String?,
      initial: json['initial'] as String?,
      medial: json['medial'] as String?,
      finalForm: json['final'] as String?,
    );

Map<String, dynamic> _$QaidaItemFormsToJson(_QaidaItemForms instance) =>
    <String, dynamic>{
      'isolated': instance.isolated,
      'initial': instance.initial,
      'medial': instance.medial,
      'final': instance.finalForm,
    };

_QaidaItem _$QaidaItemFromJson(Map<String, dynamic> json) => _QaidaItem(
      itemId: json['itemId'] as String,
      arabicIndopak: json['arabicIndopak'] as String,
      arabicUthmani: json['arabicUthmani'] as String,
      transliterationEn: json['transliterationEn'] as String,
      transliterationBn: json['transliterationBn'] as String,
      tajweedTag: json['tajweedTag'] as String? ?? "none",
      makhraj: json['makhraj'] == null
          ? null
          : MakhrajInfo.fromJson(json['makhraj'] as Map<String, dynamic>),
      forms: json['forms'] == null
          ? null
          : QaidaItemForms.fromJson(json['forms'] as Map<String, dynamic>),
      breakdownComponents: (json['breakdownComponents'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      vowelCategory: json['vowelCategory'] as String?,
      hintBn: json['hintBn'] as String?,
      hintEn: json['hintEn'] as String?,
      displayOrder: (json['displayOrder'] as num).toInt(),
      isCustom: json['isCustom'] as bool? ?? false,
    );

Map<String, dynamic> _$QaidaItemToJson(_QaidaItem instance) =>
    <String, dynamic>{
      'itemId': instance.itemId,
      'arabicIndopak': instance.arabicIndopak,
      'arabicUthmani': instance.arabicUthmani,
      'transliterationEn': instance.transliterationEn,
      'transliterationBn': instance.transliterationBn,
      'tajweedTag': instance.tajweedTag,
      'makhraj': instance.makhraj?.toJson(),
      'forms': instance.forms?.toJson(),
      'breakdownComponents': instance.breakdownComponents,
      'vowelCategory': instance.vowelCategory,
      'hintBn': instance.hintBn,
      'hintEn': instance.hintEn,
      'displayOrder': instance.displayOrder,
      'isCustom': instance.isCustom,
    };
