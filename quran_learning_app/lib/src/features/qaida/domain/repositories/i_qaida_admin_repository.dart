import "dart:io";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";

abstract class IQaidaAdminRepository {
  /// Checks whether the user has an optional cloud-publishing Qari email configured.
  Future<bool> checkIsAdmin();

  /// Real-time stream of admin/teacher status.
  Stream<bool> watchIsAdmin();

  /// Current configured Qari email address, if any.
  String? get currentAdminEmail;

  /// Saves a teacher recording 100% locally on disk (works completely offline).
  Future<QaidaAudioEntry> saveLocalItemAudio({
    required String trackId,
    required String lessonId,
    required String itemId,
    required File audioFile,
  });

  /// Uploads audio for a specific item to Cloudflare R2 and caches locally.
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
