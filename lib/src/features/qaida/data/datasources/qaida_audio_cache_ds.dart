import "dart:io";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";
import "package:path_provider/path_provider.dart";

@lazySingleton
class QaidaAudioCacheDataSource {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  String? _cachedBasePath;

  /// Returns the base directory where Qaida audio files are saved.
  Future<String> getAudioCacheDirPath() async {
    if (_cachedBasePath != null) return _cachedBasePath!;
    final appDocDir = await getApplicationDocumentsDirectory();
    final dir = Directory("${appDocDir.path}/qaida_audio");
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _cachedBasePath = dir.path;
    return _cachedBasePath!;
  }

  /// Constructs the local file path for an item's specific audio version.
  Future<String> getExpectedFilePath({
    required String lessonId,
    required String itemId,
    int version = 1,
    String ext = "m4a",
  }) async {
    final base = await getAudioCacheDirPath();
    return "$base/$lessonId/${itemId}_v$version.$ext";
  }

  /// Checks if a cached file exists on disk for this item and version.
  Future<File?> getCachedAudioFile({
    required String lessonId,
    required String itemId,
    int version = 1,
    String ext = "m4a",
  }) async {
    try {
      final path = await getExpectedFilePath(
        lessonId: lessonId,
        itemId: itemId,
        version: version,
        ext: ext,
      );
      final file = File(path);
      if (await file.exists() && (await file.length()) > 0) {
        return file;
      }
      return null;
    } catch (e) {
      debugPrint("Error checking cached audio file: $e");
      return null;
    }
  }

  /// Downloads and caches an audio file, cleaning up older versions.
  Future<File> downloadAndCacheAudio({
    required String url,
    required String lessonId,
    required String itemId,
    int version = 1,
    String ext = "m4a",
    CancelToken? cancelToken,
    void Function(double progress)? onProgress,
  }) async {
    final finalPath = await getExpectedFilePath(
      lessonId: lessonId,
      itemId: itemId,
      version: version,
      ext: ext,
    );
    final finalFile = File(finalPath);

    // If already downloaded and valid, return immediately
    if (await finalFile.exists() && (await finalFile.length()) > 0) {
      onProgress?.call(1.0);
      return finalFile;
    }

    final lessonDir = finalFile.parent;
    if (!await lessonDir.exists()) {
      await lessonDir.create(recursive: true);
    }

    // Clean up older versions of the same item
    await _cleanOlderVersions(lessonDir, itemId, version);

    // Download to a temporary file first to guarantee atomic write
    final tempPath = "$finalPath.tmp";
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
        await tempFile.rename(finalPath);
      }
      return File(finalPath);
    } catch (e) {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      rethrow;
    }
  }

  /// Removes any older version files of an item in the lesson folder.
  Future<void> _cleanOlderVersions(
    Directory lessonDir,
    String itemId,
    int currentVersion,
  ) async {
    try {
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

  /// Checks if all specified items in a lesson are cached.
  Future<bool> isLessonFullyCached({
    required String lessonId,
    required List<String> itemIds,
    Map<String, int>? versions,
  }) async {
    if (itemIds.isEmpty) return true;
    for (final id in itemIds) {
      final ver = versions?[id] ?? 1;
      final file = await getCachedAudioFile(
        lessonId: lessonId,
        itemId: id,
        version: ver,
      );
      if (file == null) return false;
    }
    return true;
  }

  /// Deletes all cached audio for an entire lesson.
  Future<void> deleteLessonCache(String lessonId) async {
    final base = await getAudioCacheDirPath();
    final dir = Directory("$base/$lessonId");
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  /// Calculates total size in bytes of all cached Qaida audio files.
  Future<int> getTotalCachedAudioBytes() async {
    try {
      final base = await getAudioCacheDirPath();
      final dir = Directory(base);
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
}
