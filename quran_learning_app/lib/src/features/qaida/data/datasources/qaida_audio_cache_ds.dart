import "dart:io";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";
import "package:path_provider/path_provider.dart";
import "package:quran_learning/src/features/qaida/domain/entities/audio_cache_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";

/// Manages offline disk caching for remote Qari audio AND persistent storage
/// for teacher's local offline recordings.
@lazySingleton
class QaidaAudioCacheDataSource {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  String? _cachedBasePath;
  final Map<String, Future<File>> _inFlightDownloads = {};

  /// Infers trackId from a lessonId (e.g. `nadiatul_l01` -> `nadiatul`).
  static String inferTrackId(String lessonId) {
    if (lessonId.startsWith("nadiatul")) return "nadiatul";
    return "noorani";
  }

  /// Optional test override to inject a custom root directory without path_provider.
  @visibleForTesting
  void setBasePathForTest(String path) {
    _cachedBasePath = path;
  }

  Future<String> getAudioCacheDirPath() async {
    if (_cachedBasePath != null) return _cachedBasePath!;
    if (kIsWeb) return "web_virtual_audio_cache";
    final appDocDir = await getApplicationDocumentsDirectory();
    final dir = Directory("${appDocDir.path}/qaida_audio");
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _cachedBasePath = dir.path;
    return _cachedBasePath!;
  }

  Future<String> getRemoteCacheFilePath({
    String reciterId = "default",
    String? trackId,
    required String lessonId,
    required String itemId,
    int version = 1,
    String ext = "m4a",
  }) async {
    final base = await getAudioCacheDirPath();
    final resolvedTrack = trackId ?? inferTrackId(lessonId);
    if (reciterId == "default" || reciterId.trim().isEmpty) {
      return "$base/cache/$resolvedTrack/$lessonId/${itemId}_v$version.$ext";
    }
    return "$base/cache/reciters/$reciterId/$resolvedTrack/$lessonId/${itemId}_v$version.$ext";
  }

  Future<String> getExpectedFilePath({
    String reciterId = "default",
    String? trackId,
    required String lessonId,
    required String itemId,
    int version = 1,
    String ext = "m4a",
  }) {
    return getRemoteCacheFilePath(
      reciterId: reciterId,
      trackId: trackId,
      lessonId: lessonId,
      itemId: itemId,
      version: version,
      ext: ext,
    );
  }

  Future<String> getLocalRecordingFilePath({
    String? trackId,
    required String lessonId,
    required String itemId,
    String ext = "m4a",
  }) async {
    final base = await getAudioCacheDirPath();
    final resolvedTrack = trackId ?? inferTrackId(lessonId);
    return "$base/local_recordings/$resolvedTrack/$lessonId/$itemId.$ext";
  }

  /// Checks teacher local recordings first (when [preferLocalRecording] is true),
  /// then reciter-scoped versioned remote cache, then legacy flat path for default.
  Future<File?> resolvePlayableFile({
    String reciterId = "default",
    bool preferLocalRecording = true,
    String? trackId,
    required String lessonId,
    required String itemId,
    int version = 1,
    String ext = "m4a",
  }) async {
    if (kIsWeb) return null;
    final resolvedTrack = trackId ?? inferTrackId(lessonId);

    // 1. Local teacher recording takes highest priority when enabled
    if (preferLocalRecording) {
      for (final candidateExt in [ext, "m4a", "mp3", "wav", "aac", "ogg"]) {
        final recPath = await getLocalRecordingFilePath(
          trackId: resolvedTrack,
          lessonId: lessonId,
          itemId: itemId,
          ext: candidateExt,
        );
        final recFile = File(recPath);
        if (await recFile.exists() && (await recFile.length()) > 0) {
          return recFile;
        }
      }
    }

    // 2. Versioned remote cache
    return getCachedAudioFile(
      reciterId: reciterId,
      trackId: resolvedTrack,
      lessonId: lessonId,
      itemId: itemId,
      version: version,
      ext: ext,
    );
  }

  Future<bool> hasLocalRecording({
    String? trackId,
    required String lessonId,
    required String itemId,
  }) async {
    if (kIsWeb) return false;
    final resolvedTrack = trackId ?? inferTrackId(lessonId);
    for (final ext in const ["m4a", "mp3", "wav", "aac", "ogg"]) {
      final path = await getLocalRecordingFilePath(
        trackId: resolvedTrack,
        lessonId: lessonId,
        itemId: itemId,
        ext: ext,
      );
      final file = File(path);
      if (await file.exists() && (await file.length()) > 0) {
        return true;
      }
    }
    return false;
  }

  /// Saves a teacher's local recording permanently into `local_recordings/`.
  Future<File> saveLocalRecording({
    String? trackId,
    required String lessonId,
    required String itemId,
    required File sourceFile,
  }) async {
    final resolvedTrack = trackId ?? inferTrackId(lessonId);
    final ext = sourceFile.path.contains(".")
        ? sourceFile.path.split(".").last.toLowerCase()
        : "m4a";
    final destPath = await getLocalRecordingFilePath(
      trackId: resolvedTrack,
      lessonId: lessonId,
      itemId: itemId,
      ext: ext,
    );
    final destFile = File(destPath);
    if (!await destFile.parent.exists()) {
      await destFile.parent.create(recursive: true);
    }
    await sourceFile.copy(destPath);
    return destFile;
  }

  Future<void> deleteLocalRecording({
    String? trackId,
    required String lessonId,
    required String itemId,
  }) async {
    final resolvedTrack = trackId ?? inferTrackId(lessonId);
    for (final ext in const ["m4a", "mp3", "wav", "aac", "ogg"]) {
      final path = await getLocalRecordingFilePath(
        trackId: resolvedTrack,
        lessonId: lessonId,
        itemId: itemId,
        ext: ext,
      );
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<File?> getCachedAudioFile({
    String reciterId = "default",
    String? trackId,
    required String lessonId,
    required String itemId,
    int version = 1,
    String ext = "m4a",
  }) async {
    if (kIsWeb) return null;
    try {
      final resolvedTrack = trackId ?? inferTrackId(lessonId);
      final path = await getRemoteCacheFilePath(
        reciterId: reciterId,
        trackId: resolvedTrack,
        lessonId: lessonId,
        itemId: itemId,
        version: version,
        ext: ext,
      );
      final file = File(path);
      if (await file.exists() && (await file.length()) > 0) {
        return file;
      }

      if (reciterId == "default") {
        // Check legacy path from v1.x installs
        final base = await getAudioCacheDirPath();
        final legacyFile = File("$base/$lessonId/${itemId}_v$version.$ext");
        if (await legacyFile.exists() && (await legacyFile.length()) > 0) {
          return legacyFile;
        }
      }
      return null;
    } catch (e) {
      debugPrint("Error checking cached audio file: $e");
      return null;
    }
  }

  /// Single-flight deduplicated download and atomic disk caching.
  Future<File> downloadAndCacheAudio({
    required String url,
    String reciterId = "default",
    String? trackId,
    required String lessonId,
    required String itemId,
    int version = 1,
    String ext = "m4a",
    CancelToken? cancelToken,
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) {
      throw UnsupportedError("Disk audio caching is unavailable on Web");
    }
    final resolvedTrack = trackId ?? inferTrackId(lessonId);
    final resolvedExt = _extractExtFromUrl(url, fallback: ext);
    final finalPath = await getRemoteCacheFilePath(
      reciterId: reciterId,
      trackId: resolvedTrack,
      lessonId: lessonId,
      itemId: itemId,
      version: version,
      ext: resolvedExt,
    );
    final finalFile = File(finalPath);

    if (await finalFile.exists() && (await finalFile.length()) > 0) {
      onProgress?.call(1.0);
      return finalFile;
    }

    final inFlightKey = "$reciterId:$resolvedTrack:$lessonId:$itemId:$version";
    final existingFuture = _inFlightDownloads[inFlightKey];
    if (existingFuture != null) {
      return existingFuture;
    }

    final future = _performDownload(
      url: url,
      finalFile: finalFile,
      itemId: itemId,
      version: version,
      cancelToken: cancelToken,
      onProgress: onProgress,
    );

    _inFlightDownloads[inFlightKey] = future;
    try {
      return await future;
    } finally {
      _inFlightDownloads.remove(inFlightKey);
    }
  }

  Future<File> _performDownload({
    required String url,
    required File finalFile,
    required String itemId,
    required int version,
    CancelToken? cancelToken,
    void Function(double progress)? onProgress,
  }) async {
    final lessonDir = finalFile.parent;
    if (!await lessonDir.exists()) {
      await lessonDir.create(recursive: true);
    }

    await _cleanOlderVersions(lessonDir, itemId, version);

    final tempPath = "${finalFile.path}.tmp";
    final tempFile = File(tempPath);

    try {
      await _dio.download(
        url,
        tempPath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total > 0 && onProgress != null) {
            onProgress(received / total);
          }
        },
      );

      if (await tempFile.exists()) {
        await tempFile.rename(finalFile.path);
      }
      onProgress?.call(1.0);
      return File(finalFile.path);
    } catch (e) {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      rethrow;
    }
  }

  /// Copies an already recorded local file directly into the remote cache
  /// after a successful upload so zero re-download is needed.
  Future<void> seedCacheFromFile({
    String reciterId = "default",
    required String trackId,
    required String lessonId,
    required String itemId,
    required int version,
    required File sourceFile,
    String ext = "m4a",
  }) async {
    final destPath = await getRemoteCacheFilePath(
      reciterId: reciterId,
      trackId: trackId,
      lessonId: lessonId,
      itemId: itemId,
      version: version,
      ext: ext,
    );
    final destFile = File(destPath);
    if (!await destFile.parent.exists()) {
      await destFile.parent.create(recursive: true);
    }
    await _cleanOlderVersions(destFile.parent, itemId, version);
    await sourceFile.copy(destPath);
  }

  Future<void> _cleanOlderVersions(
    Directory lessonDir,
    String itemId,
    int currentVersion,
  ) async {
    try {
      if (!await lessonDir.exists()) return;
      final entities = await lessonDir.list().toList();
      for (final entity in entities) {
        if (entity is File) {
          final fileName = entity.uri.pathSegments.last;
          if (fileName.startsWith("${itemId}_v") &&
              !fileName.startsWith("${itemId}_v$currentVersion.")) {
            await entity.delete();
          }
        }
      }
    } catch (_) {}
  }

  Future<bool> isLessonFullyCached({
    String reciterId = "default",
    String? trackId,
    required String lessonId,
    required List<String> itemIds,
    Map<String, int>? versions,
    Map<String, String>? itemReciterIds,
  }) async {
    if (kIsWeb) return false;
    if (itemIds.isEmpty) return true;
    final resolvedTrack = trackId ?? inferTrackId(lessonId);
    for (final id in itemIds) {
      final ver = versions?[id] ?? 1;
      final itemReciter = itemReciterIds?[id] ?? reciterId;
      final file = await resolvePlayableFile(
        reciterId: itemReciter,
        preferLocalRecording: itemReciter == "default",
        trackId: resolvedTrack,
        lessonId: lessonId,
        itemId: id,
        version: ver,
      );
      if (file == null) return false;
    }
    return true;
  }

  /// Computes detailed cache and local-recording status for a lesson.
  Future<LessonAudioCacheStatus> getLessonCacheStatus({
    String reciterId = "default",
    required String trackId,
    required String lessonId,
    required List<String> itemIds,
    required Map<String, QaidaAudioEntry> manifest,
  }) async {
    if (kIsWeb) {
      return LessonAudioCacheStatus(
        lessonId: lessonId,
        trackId: trackId,
        totalItems: itemIds.length,
        manifestCount: manifest.length,
        cachedCount: 0,
        localRecordingCount: 0,
        cachedBytes: 0,
      );
    }
    int cachedCount = 0;
    int localRecordingCount = 0;
    int bytes = 0;

    for (final itemId in itemIds) {
      final hasLocal = await hasLocalRecording(
        trackId: trackId,
        lessonId: lessonId,
        itemId: itemId,
      );
      if (hasLocal) {
        localRecordingCount++;
      }

      final entry = manifest[itemId];
      final ver = entry?.version ?? 1;
      final ext = entry != null ? _extractExtFromUrl(entry.url) : "m4a";
      final itemReciter = entry?.reciterId ?? reciterId;
      final file = await resolvePlayableFile(
        reciterId: itemReciter,
        preferLocalRecording: itemReciter == "default",
        trackId: trackId,
        lessonId: lessonId,
        itemId: itemId,
        version: ver,
        ext: ext,
      );
      if (file != null) {
        cachedCount++;
        try {
          bytes += await file.length();
        } catch (_) {}
      }
    }

    return LessonAudioCacheStatus(
      lessonId: lessonId,
      trackId: trackId,
      totalItems: itemIds.length,
      manifestCount: manifest.length,
      cachedCount: cachedCount,
      localRecordingCount: localRecordingCount,
      cachedBytes: bytes,
    );
  }

  Future<void> deleteLessonCache(String lessonId, {String? trackId}) async {
    if (kIsWeb) return;
    final base = await getAudioCacheDirPath();
    final resolvedTrack = trackId ?? inferTrackId(lessonId);
    for (final dir in [
      Directory("$base/cache/$resolvedTrack/$lessonId"),
      Directory("$base/$lessonId"),
    ]) {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
  }

  /// Clears ONLY downloaded remote cache, leaving teacher's `local_recordings` untouched.
  Future<void> clearAllRemoteCache() async {
    if (kIsWeb) return;
    final base = await getAudioCacheDirPath();
    final cacheDir = Directory("$base/cache");
    if (await cacheDir.exists()) {
      await cacheDir.delete(recursive: true);
    }
  }

  Future<int> getTotalCachedAudioBytes() => getTotalRemoteCacheBytes();

  Future<int> getTotalRemoteCacheBytes() async {
    if (kIsWeb) return 0;
    final base = await getAudioCacheDirPath();
    return _calculateDirBytes(Directory("$base/cache"));
  }

  Future<int> getTotalLocalRecordingBytes() async {
    if (kIsWeb) return 0;
    final base = await getAudioCacheDirPath();
    return _calculateDirBytes(Directory("$base/local_recordings"));
  }

  Future<int> countCachedFiles() async {
    if (kIsWeb) return 0;
    final base = await getAudioCacheDirPath();
    final dir = Directory("$base/cache");
    if (!await dir.exists()) return 0;
    int count = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File && !entity.path.endsWith(".tmp")) {
        count++;
      }
    }
    return count;
  }

  Future<int> countLocalRecordings() async {
    if (kIsWeb) return 0;
    final base = await getAudioCacheDirPath();
    final dir = Directory("$base/local_recordings");
    if (!await dir.exists()) return 0;
    int count = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) count++;
    }
    return count;
  }

  Future<int> _calculateDirBytes(Directory dir) async {
    try {
      if (!await dir.exists()) return 0;
      int total = 0;
      await for (final file in dir.list(recursive: true, followLinks: false)) {
        if (file is File) {
          total += await file.length();
        }
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  String _extractExtFromUrl(String url, {String fallback = "m4a"}) {
    final clean = url.split("?").first;
    final lastSegment = clean.split("/").last;
    if (lastSegment.contains(".")) {
      final ext = lastSegment.split(".").last.toLowerCase();
      if (const {"m4a", "mp3", "wav", "ogg", "aac", "webm"}.contains(ext)) {
        return ext;
      }
    }
    return fallback;
  }
}
