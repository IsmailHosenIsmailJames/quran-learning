import "dart:io";
import "package:quran_learning/src/features/qaida/data/datasources/storage/qaida_audio_uploader.dart";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";
import "package:path_provider/path_provider.dart";

@LazySingleton(as: IQaidaAudioUploader)
class StubAudioUploader implements IQaidaAudioUploader {
  @override
  Future<QaidaUploadResult> uploadAudio({
    required File localFile,
    required String storageKey,
    required String contentType,
    void Function(double progress)? onProgress,
  }) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final destDir = Directory("${appDocDir.path}/qaida_simulated_r2");
    if (!await destDir.exists()) {
      await destDir.create(recursive: true);
    }

    final destFile = File("${destDir.path}/$storageKey");
    if (!await destFile.parent.exists()) {
      await destFile.parent.create(recursive: true);
    }

    // Simulate upload progress
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 40));
      onProgress?.call(i / 10.0);
    }

    // Copy to simulated local R2 destination
    await localFile.copy(destFile.path);
    final bytes = await destFile.length();

    // Simulated CDN URL (or file URL for local playback in dev mode)
    final String cdnUrl = "https://cdn.alquran.app/qaida-audio/$storageKey";

    debugPrint("StubAudioUploader: Uploaded $storageKey ($bytes bytes) -> $cdnUrl");

    return QaidaUploadResult(
      url: cdnUrl,
      storageKey: storageKey,
      bytes: bytes,
      durationMs: 1200,
    );
  }

  @override
  Future<void> deleteAudio({required String storageKey}) async {
    try {
      final appDocDir = await getApplicationDocumentsDirectory();
      final file = File("${appDocDir.path}/qaida_simulated_r2/$storageKey");
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
