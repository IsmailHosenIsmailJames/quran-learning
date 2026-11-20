// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qaida_lesson.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QaidaLesson _$QaidaLessonFromJson(Map<String, dynamic> json) => _QaidaLesson(
      lessonId: json['lessonId'] as String,
      trackId: json['trackId'] as String,
      order: (json['order'] as num).toInt(),
      titleEn: json['titleEn'] as String,
      titleBn: json['titleBn'] as String,
      subtitleBn: json['subtitleBn'] as String?,
      subtitleEn: json['subtitleEn'] as String?,
      ruleSummaryBn: json['ruleSummaryBn'] as String?,
      ruleSummaryEn: json['ruleSummaryEn'] as String?,
      lessonType: json['lessonType'] as String? ?? "alphabet_grid",
      gridColumns: (json['gridColumns'] as num?)?.toInt() ?? 4,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => QaidaItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$QaidaLessonToJson(_QaidaLesson instance) =>
    <String, dynamic>{
      'lessonId': instance.lessonId,
      'trackId': instance.trackId,
      'order': instance.order,
      'titleEn': instance.titleEn,
      'titleBn': instance.titleBn,
      'subtitleBn': instance.subtitleBn,
      'subtitleEn': instance.subtitleEn,
      'ruleSummaryBn': instance.ruleSummaryBn,
      'ruleSummaryEn': instance.ruleSummaryEn,
      'lessonType': instance.lessonType,
      'gridColumns': instance.gridColumns,
      'items': instance.items.map((e) => e.toJson()).toList(),
    };
