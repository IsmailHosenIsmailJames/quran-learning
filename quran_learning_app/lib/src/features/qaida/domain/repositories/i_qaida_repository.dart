import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:dio/dio.dart";

abstract class IQaidaRepository {
  /// Fetches available curriculum tracks (Noorani, Nadiatul).
  Future<List<QaidaTrack>> getTracks();

  /// Fetches detailed lesson content and items from local assets.
  Future<QaidaLesson> getLessonDetail({
    required String trackId,
    required String lessonFileName,
  });

  /// Fetches custom vocabulary/items added for a specific lesson
  Future<List<QaidaItem>> getCustomLessonItems({
    required String trackId,
    required String lessonId,
  });

  /// Saves or updates a custom vocabulary/letter item with Makhraj
  Future<QaidaItem> saveCustomLessonItem({
    required String trackId,
    required String lessonId,
    required QaidaItem item,
  });

  /// Deletes a custom vocabulary/letter item
  Future<bool> deleteCustomLessonItem({
    required String trackId,
    required String lessonId,
    required String itemId,
  });

  /// Fetches the authentic 17 Makhraj presets
  Future<List<MakhrajPreset>> getMakhrajPresets();

  /// Fetches all custom items across all lessons for a track
  Future<Map<String, List<QaidaItem>>> getAllCustomLessonItems(String trackId);

  /// Retrieves progress for a specific lesson.
  Future<QaidaLessonProgress?> getLessonProgress(String lessonId);

  /// Retrieves all saved lesson progresses.
  Future<Map<String, QaidaLessonProgress>> getAllProgress();

  /// Saves or updates lesson progress.
  Future<void> saveLessonProgress(QaidaLessonProgress progress);

  /// Marks a specific item as completed inside a lesson.
  Future<void> markItemCompleted(String lessonId, String itemId);

  /// Records quiz performance.
  Future<void> recordQuizResult({
    required String lessonId,
    required int score,
    required int stars,
    List<String>? weakItems,
    List<String>? masteredItems,
  });

  /// Fetches the audio manifest for a lesson (cached + online).
  Future<Map<String, QaidaAudioEntry>> getLessonAudioManifest(String lessonId);

  /// Real-time stream of audio manifest updates for a lesson.
  Stream<Map<String, QaidaAudioEntry>> watchLessonAudioManifest(String lessonId);

  /// Plays audio for a single tile item.
  Future<bool> playItemAudio({
    required String lessonId,
    required String itemId,
    String? audioUrl,
    int version = 1,
  });

  /// Plays through a sequence of items sequentially.
  Future<void> playLessonSequence({
    required String lessonId,
    required List<String> itemIds,
    required Map<String, String?> itemAudioUrls,
    Map<String, int>? itemVersions,
    void Function(String currentItemId)? onItemStarted,
    void Function()? onSequenceCompleted,
  });

  Future<void> stopAudio();
  Future<void> pauseAudio();
  Future<void> resumeAudio();
  Future<void> setPlaybackSpeed(double speed);
  void setRepeatCount(int count);

  /// Checks if all audio for a lesson is downloaded locally.
  Future<bool> isLessonFullyDownloaded({
    String reciterId = "default",
    required String lessonId,
    required List<String> itemIds,
    Map<String, int>? versions,
    Map<String, String>? itemReciterIds,
  });

  /// Downloads all available audio files for a lesson into local storage.
  Future<void> downloadLessonAudio({
    required String lessonId,
    required Map<String, QaidaAudioEntry> entries,
    void Function(double progress, int downloadedCount, int totalCount)? onProgress,
    CancelToken? cancelToken,
  });

  // Settings
  Future<String> getSelectedTrackId();
  Future<void> setSelectedTrackId(String trackId);
  Future<String> getPreferredScript();
  Future<void> setPreferredScript(String script);
  Future<double> getSavedPlaybackSpeed();
}
