// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qaida_lesson_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QaidaLessonProgress _$QaidaLessonProgressFromJson(Map<String, dynamic> json) =>
    _QaidaLessonProgress(
      lessonId: json['lessonId'] as String,
      completedItemIds: (json['completedItemIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      quizBestScore: (json['quizBestScore'] as num?)?.toInt() ?? 0,
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      weakItemIds: (json['weakItemIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      updatedAt: (json['updatedAt'] as num).toInt(),
    );

Map<String, dynamic> _$QaidaLessonProgressToJson(
        _QaidaLessonProgress instance) =>
    <String, dynamic>{
      'lessonId': instance.lessonId,
      'completedItemIds': instance.completedItemIds,
      'quizBestScore': instance.quizBestScore,
      'stars': instance.stars,
      'weakItemIds': instance.weakItemIds,
      'updatedAt': instance.updatedAt,
    };
