// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qaida_audio_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QaidaAudioEntry _$QaidaAudioEntryFromJson(Map<String, dynamic> json) =>
    _QaidaAudioEntry(
      storageKey: json['storageKey'] as String,
      url: json['url'] as String,
      version: (json['version'] as num?)?.toInt() ?? 1,
      durationMs: (json['durationMs'] as num?)?.toInt(),
      uploadedBy: json['uploadedBy'] as String?,
      updatedAt: (json['updatedAt'] as num?)?.toInt(),
    );

Map<String, dynamic> _$QaidaAudioEntryToJson(_QaidaAudioEntry instance) =>
    <String, dynamic>{
      'storageKey': instance.storageKey,
      'url': instance.url,
      'version': instance.version,
      'durationMs': instance.durationMs,
      'uploadedBy': instance.uploadedBy,
      'updatedAt': instance.updatedAt,
    };
