import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part 'qaida_lesson_state.freezed.dart';

@freezed
abstract class QaidaLessonState with _$QaidaLessonState {
  const factory QaidaLessonState({
    QaidaLesson? lesson,
    @Default(true) bool isLoading,
    @Default("indopak") String scriptType,
    @Default(true) bool showTransliteration,
    @Default(true) bool showTajweedColors,
    String? activePlayingItemId,
    @Default(false) bool isPlaying,
    @Default(false) bool isSequencePlaying,
    @Default(1.0) double playbackSpeed,
    @Default(1) int repeatCount,
    @Default({}) Map<String, QaidaAudioEntry> manifest,
    QaidaLessonProgress? progress,
    @Default({}) Map<String, int> practiceCounts,
    @Default(false) bool isFullyDownloaded,
    @Default(false) bool isDownloading,
    @Default(0.0) double downloadProgress,
    @Default("default") String activeReciterId,
    @Default(false) bool isLessonReciterOverride,
    String? activeReciterName,
    String? errorMessage,
  }) = _QaidaLessonState;
}
