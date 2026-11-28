import "dart:io";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/storage/qaida_audio_uploader.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";

@LazySingleton(as: IQaidaAudioUploader)
class CloudflareR2AudioUploader implements IQaidaAudioUploader {
  final Dio _dio = Dio();
  final QaidaHostBridge _hostBridge;
  final QaidaProgressHiveDataSource _hiveDs;

  CloudflareR2AudioUploader(this._hostBridge, this._hiveDs);

  static const String defaultApiUrl =
      "https://quran-learning-backend.albayan-quran.workers.dev";

  @override
  Future<QaidaUploadResult> uploadAudio({
    required File localFile,
    required String storageKey,
    required String contentType,
    void Function(double progress)? onProgress,
  }) async {
    final email = _hostBridge.currentUserEmail?.trim();
    if (email == null || email.isEmpty) {
      throw Exception(AppStrings.current.errUploadMissingEmail);
    }

    final studioToken = _hostBridge.cloudSessionToken?.trim();
    final firebaseToken =
        (studioToken == null || studioToken.isEmpty)
            ? (await _hostBridge.getFirebaseIdToken())?.trim()
            : null;
    final token =
        (studioToken != null && studioToken.isNotEmpty)
            ? studioToken
            : firebaseToken;
    if (token == null || token.isEmpty) {
      throw Exception(AppStrings.current.errUploadMissingSession);
    }

    final parts = storageKey.split("/");
    final trackId = parts.isNotEmpty ? parts[0] : "noorani";
    final lessonId = parts.length > 1 ? parts[1] : "noorani_l01";
    final filename = parts.length > 2 ? parts[2] : parts.last;
    final itemId = filename.split("_v").first;

    final reciterId = _hiveDs.getLinkedReciterIdSync() ?? "default";
    final fileBytes = await localFile.length();
    final fileStream = localFile.openRead();

    final response = await _dio.put(
      "$defaultApiUrl/api/v1/audio/upload",
      data: fileStream,
      options: Options(
        headers: {
          "authorization": "Bearer $token",
          "content-type": contentType,
          "content-length": fileBytes,
          "x-track-id": trackId,
          "x-lesson-id": lessonId,
          "x-item-id": itemId,
          "x-reciter-id": reciterId,
          "x-uploaded-by": email,
          "x-duration-ms": "1200",
        },
      ),
      onSendProgress: (sent, total) {
        if (total > 0 && onProgress != null) {
          onProgress(sent / total);
        }
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data as Map<String, dynamic>;
      final entry = data["entry"] as Map<String, dynamic>;
      final url = entry["url"] as String;
      final returnedKey = entry["storageKey"] as String;
      final bytes = entry["fileBytes"] as int? ?? fileBytes;
      final duration = entry["durationMs"] as int? ?? 1200;

      debugPrint(
        "CloudflareR2AudioUploader: Successfully uploaded $returnedKey -> $url",
      );

      return QaidaUploadResult(
        url: url,
        storageKey: returnedKey,
        bytes: bytes,
        durationMs: duration,
      );
    } else {
      throw Exception(
        "Failed to upload audio to Cloudflare R2: ${response.statusMessage}",
      );
    }
  }

  @override
  Future<void> deleteAudio({required String storageKey}) async {}
}
