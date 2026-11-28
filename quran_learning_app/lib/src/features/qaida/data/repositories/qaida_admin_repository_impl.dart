import "dart:io";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/storage/qaida_audio_uploader.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_admin_repository.dart";

@LazySingleton(as: IQaidaAdminRepository)
class QaidaAdminRepositoryImpl implements IQaidaAdminRepository {
  final QaidaHostBridge _hostBridge;
  final QaidaManifestRemoteDataSource _manifestRemoteDs;
  final IQaidaAudioUploader _audioUploader;
  final QaidaAudioCacheDataSource _audioCacheDs;
  final QaidaProgressHiveDataSource _hiveDs;

  QaidaAdminRepositoryImpl(
    this._hostBridge,
    this._manifestRemoteDs,
    this._audioUploader,
    this._audioCacheDs,
    this._hiveDs,
  );

  @override
  String? get currentAdminEmail => _hostBridge.currentUserEmail;

  /// Teacher tools & local voice recording are ALWAYS available locally.
  @override
  Future<bool> checkIsAdmin() async => true;

  @override
  Stream<bool> watchIsAdmin() =>
      _hostBridge.currentUserEmailStream.map((_) => true);

  @override
  Future<QaidaAudioEntry> saveLocalItemAudio({
    required String trackId,
    required String lessonId,
    required String itemId,
    required File audioFile,
  }) async {
    if (!await audioFile.exists()) {
      throw Exception(AppStrings.current.errRecordingFileMissing);
    }

    final savedFile = await _audioCacheDs.saveLocalRecording(
      trackId: trackId,
      lessonId: lessonId,
      itemId: itemId,
      sourceFile: audioFile,
    );

    await _hiveDs.setLocalRecordingMeta(
      trackId: trackId,
      lessonId: lessonId,
      itemId: itemId,
      path: savedFile.path,
    );

    final entry = QaidaAudioEntry(
      storageKey: "local/$trackId/$lessonId/$itemId",
      url: "file://${savedFile.path}",
      version: 1,
      uploadedBy: _hostBridge.currentUserEmail ?? "local_teacher",
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    await _manifestRemoteDs.updateItemAudioEntry(
      trackId: trackId,
      lessonId: lessonId,
      itemId: itemId,
      entry: entry,
    );

    return entry;
  }

  @override
  Future<QaidaAudioEntry> uploadItemAudio({
    required String trackId,
    required String lessonId,
    required String itemId,
    required File audioFile,
    void Function(double progress)? onProgress,
  }) async {
    if (!await audioFile.exists()) {
      throw Exception(AppStrings.current.errSelectedAudioMissing);
    }

    final fileBytes = await audioFile.length();
    if (fileBytes > 10 * 1024 * 1024) {
      throw Exception(AppStrings.current.errFileTooLarge10Mb);
    }

    final ext = audioFile.path.split(".").last.toLowerCase();
    const validExtensions = ["m4a", "mp3", "wav", "ogg", "aac"];
    if (!validExtensions.contains(ext)) {
      throw Exception(AppStrings.current.errUnsupportedFormat(ext));
    }

    String contentType = "audio/mp4";
    if (ext == "mp3") {
      contentType = "audio/mpeg";
    } else if (ext == "wav") {
      contentType = "audio/wav";
    } else if (ext == "ogg") {
      contentType = "audio/ogg";
    }

    final reciterId = _hiveDs.getLinkedReciterIdSync() ?? "default";
    final authToken = _hostBridge.cloudSessionToken;
    final existingEntry = await _manifestRemoteDs.getItemAudioEntry(
      lessonId,
      itemId,
      trackId: trackId,
      reciterId: reciterId,
      authToken: authToken,
    );
    final int nextVersion = (existingEntry?.version ?? 0) + 1;
    final String storageKey = "$trackId/$lessonId/${itemId}_v$nextVersion.$ext";

    final result = await _audioUploader.uploadAudio(
      localFile: audioFile,
      storageKey: storageKey,
      contentType: contentType,
      onProgress: onProgress,
    );

    // Seed local disk cache immediately so the uploaded audio plays offline at once
    await _audioCacheDs.seedCacheFromFile(
      reciterId: reciterId,
      trackId: trackId,
      lessonId: lessonId,
      itemId: itemId,
      version: nextVersion,
      sourceFile: audioFile,
      ext: ext,
    );

    final entry = QaidaAudioEntry(
      storageKey: result.storageKey,
      url: result.url,
      reciterId: reciterId,
      version: nextVersion,
      durationMs: result.durationMs,
      uploadedBy: _hostBridge.currentUserEmail,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    await _manifestRemoteDs.updateItemAudioEntry(
      trackId: trackId,
      lessonId: lessonId,
      itemId: itemId,
      reciterId: reciterId,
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
    final reciterId = _hiveDs.getLinkedReciterIdSync() ?? "default";
    final authToken = _hostBridge.cloudSessionToken;

    for (final lesson in lessons) {
      total += lesson.items.length;
      final manifest = await _manifestRemoteDs.getLessonManifest(
        lesson.lessonId,
        trackId: lesson.trackId,
        reciterId: reciterId,
        authToken: authToken,
      );
      final localRecs = await _hiveDs.getLocalRecordingsForLesson(
        trackId: lesson.trackId,
        lessonId: lesson.lessonId,
      );

      final count = lesson.items.where((i) {
        return manifest.containsKey(i.itemId) ||
            (reciterId == "default" && localRecs.containsKey(i.itemId));
      }).length;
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
