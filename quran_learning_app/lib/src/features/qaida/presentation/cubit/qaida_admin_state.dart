import "dart:io";
import "package:freezed_annotation/freezed_annotation.dart";

part 'qaida_admin_state.freezed.dart';

@freezed
abstract class QaidaAdminState with _$QaidaAdminState {
  const factory QaidaAdminState({
    @Default(false) bool isAdmin,
    @Default(false) bool isStudioMode,
    @Default(false) bool showMissingOnly,
    @Default(false) bool isUploading,
    @Default(0.0) double uploadProgress,
    String? uploadingItemId,
    File? selectedAudioFile,
    @Default(false) bool isPreviewPlaying,
    @Default(false) bool isRecording,
    @Default(0) int recordingDuration,
    @Default(0) int coverageTotal,
    @Default(0) int coverageUploaded,
    @Default({}) Map<String, int> lessonCoverageMap,
    @Default({}) Map<String, int> lessonCustomItemCounts,
    String? errorMessage,
    String? successMessage,
  }) = _QaidaAdminState;
}
