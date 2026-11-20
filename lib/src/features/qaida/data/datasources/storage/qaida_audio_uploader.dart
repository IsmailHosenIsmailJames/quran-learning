import "dart:io";

class QaidaUploadResult {
  final String url;
  final String storageKey;
  final int bytes;
  final int durationMs;

  const QaidaUploadResult({
    required this.url,
    required this.storageKey,
    required this.bytes,
    this.durationMs = 0,
  });
}

abstract class IQaidaAudioUploader {
  /// Uploads a local audio file and returns the permanent public URL & storageKey.
  Future<QaidaUploadResult> uploadAudio({
    required File localFile,
    required String storageKey, // e.g., "noorani/l01/noorani_l01_i01_v2.m4a"
    required String contentType, // e.g., "audio/mp4" or "audio/mpeg"
    void Function(double progress)? onProgress,
  });

  /// Deletes an obsolete version from cloud storage.
  Future<void> deleteAudio({required String storageKey});
}
