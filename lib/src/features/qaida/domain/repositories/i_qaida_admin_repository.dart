import "dart:io";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";

abstract class IQaidaAdminRepository {
  /// Checks whether the currently logged-in user is an authorized Qaida admin.
  Future<bool> checkIsAdmin();

  /// Real-time stream of admin authorization status based on auth state changes.
  Stream<bool> watchIsAdmin();

  /// Current signed-in admin email address, if any.
  String? get currentAdminEmail;

  /// Uploads audio for a specific item and updates the Firebase Realtime DB manifest.
  Future<QaidaAudioEntry> uploadItemAudio({
    required String trackId,
    required String lessonId,
    required String itemId,
    required File audioFile,
    void Function(double progress)? onProgress,
  });

  /// Calculates audio coverage statistics across a list of lessons.
  Future<({int total, int uploaded, Map<String, int> lessonUploadedCounts})>
      getAudioCoverageStats(List<QaidaLesson> lessons);
}
