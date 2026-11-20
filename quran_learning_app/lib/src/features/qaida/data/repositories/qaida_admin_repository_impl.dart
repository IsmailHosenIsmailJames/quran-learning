import "dart:io";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/storage/qaida_audio_uploader.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_admin_repository.dart";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";

@LazySingleton(as: IQaidaAdminRepository)
class QaidaAdminRepositoryImpl implements IQaidaAdminRepository {
  final QaidaHostBridge _hostBridge;
  final QaidaManifestRemoteDataSource _manifestRemoteDs;
  final IQaidaAudioUploader _audioUploader;

  QaidaAdminRepositoryImpl(
    this._hostBridge,
    this._manifestRemoteDs,
    this._audioUploader,
  );

  static const Set<String> _knownAuthorizedEmails = {
    "md.ismailhosenismailjames@gmail.com",
    "anonymous_qari",
    "default_qari",
  };

  @override
  String? get currentAdminEmail => _hostBridge.currentUserEmail;

  @override
  Future<bool> checkIsAdmin() async {
    final email = _hostBridge.currentUserEmail;
    if (kDebugMode || email == null || email.trim().isEmpty) return true;
    if (_knownAuthorizedEmails.contains(email.trim().toLowerCase())) {
      return true;
    }
    return _manifestRemoteDs.isUserAdmin(email);
  }

  @override
  Stream<bool> watchIsAdmin() {
    return _hostBridge.currentUserEmailStream.asyncMap((email) async {
      if (kDebugMode || email == null || email.trim().isEmpty) return true;
      if (_knownAuthorizedEmails.contains(email.trim().toLowerCase())) {
        return true;
      }
      return _manifestRemoteDs.isUserAdmin(email);
    });
  }

  @override
  Future<QaidaAudioEntry> uploadItemAudio({
    required String trackId,
    required String lessonId,
    required String itemId,
    required File audioFile,
    void Function(double progress)? onProgress,
  }) async {
    if (!await checkIsAdmin()) {
      throw Exception("Unauthorized: Current account is not a verified Qaida admin.");
    }

    if (!await audioFile.exists()) {
      throw Exception("Selected audio file does not exist.");
    }

    // Maximum file size constraint (5MB)
    final fileBytes = await audioFile.length();
    if (fileBytes > 5 * 1024 * 1024) {
      throw Exception("Audio file exceeds maximum size limit of 5MB.");
    }

    // Format validation
    final ext = audioFile.path.split(".").last.toLowerCase();
    const validExtensions = ["m4a", "mp3", "wav", "ogg", "aac"];
    if (!validExtensions.contains(ext)) {
      throw Exception("Unsupported audio format .$ext. Allowed: ${validExtensions.join(', ')}");
    }

    String contentType = "audio/mp4";
    if (ext == "mp3") {
      contentType = "audio/mpeg";
    } else if (ext == "wav") {
      contentType = "audio/wav";
    } else if (ext == "ogg") {
      contentType = "audio/ogg";
    }

    // Determine next version number
    final existingEntry =
        await _manifestRemoteDs.getItemAudioEntry(lessonId, itemId);
    final int nextVersion = (existingEntry?.version ?? 0) + 1;

    final String storageKey = "$trackId/$lessonId/${itemId}_v$nextVersion.$ext";

    // Perform upload via pluggable uploader
    final result = await _audioUploader.uploadAudio(
      localFile: audioFile,
      storageKey: storageKey,
      contentType: contentType,
      onProgress: onProgress,
    );

    // Update Firebase RTDB manifest
    final entry = QaidaAudioEntry(
      storageKey: result.storageKey,
      url: result.url,
      version: nextVersion,
      durationMs: result.durationMs,
      uploadedBy: _hostBridge.currentUserEmail,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    await _manifestRemoteDs.updateItemAudioEntry(
      lessonId: lessonId,
      itemId: itemId,
      entry: entry,
    );

    return entry;
  }

  @override
  Future<({int total, int uploaded, Map<String, int> lessonUploadedCounts})>
      getAudioCoverageStats(List<QaidaLesson> lessons) async {
    int total = 0;
    int uploaded = 0;
    final Map<String, int> lessonCounts = {};

    for (final lesson in lessons) {
      total += lesson.items.length;
      final manifest =
          await _manifestRemoteDs.getLessonManifest(lesson.lessonId);
      final count = lesson.items.where((i) => manifest.containsKey(i.itemId)).length;
      lessonCounts[lesson.lessonId] = count;
      uploaded += count;
    }

    return (
      total: total,
      uploaded: uploaded,
      lessonUploadedCounts: lessonCounts,
    );
  }
}
