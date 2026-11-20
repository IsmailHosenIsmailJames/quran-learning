// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qaida_track.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QaidaTrack _$QaidaTrackFromJson(Map<String, dynamic> json) => _QaidaTrack(
      trackId: json['trackId'] as String,
      titleBn: json['titleBn'] as String,
      titleEn: json['titleEn'] as String,
      descriptionBn: json['descriptionBn'] as String?,
      descriptionEn: json['descriptionEn'] as String?,
      totalLessons: (json['totalLessons'] as num?)?.toInt() ?? 0,
      lessonFileNames: (json['lessonFileNames'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$QaidaTrackToJson(_QaidaTrack instance) =>
    <String, dynamic>{
      'trackId': instance.trackId,
      'titleBn': instance.titleBn,
      'titleEn': instance.titleEn,
      'descriptionBn': instance.descriptionBn,
      'descriptionEn': instance.descriptionEn,
      'totalLessons': instance.totalLessons,
      'lessonFileNames': instance.lessonFileNames,
    };
