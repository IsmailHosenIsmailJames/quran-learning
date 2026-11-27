import "dart:async";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";

/// Remote audio manifest fetcher & offline Hive mirror.
/// Audio is the ONLY remote resource; all curriculum, progress & teacher data are local.
@lazySingleton
class QaidaManifestRemoteDataSource {
  static const String defaultApiUrl =
      "https://quran-learning-backend.albayan-quran.workers.dev";
  static const String defaultCdnBaseUrl =
      "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev";

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
    ),
  );

  final Map<String, StreamController<Map<String, QaidaAudioEntry>>>
      _lessonControllers = {};

  Box get _manifestBox =>
      Hive.box(QaidaProgressHiveDataSource.manifestBoxName);

  Future<void> _ensureBoxOpen() async {
    if (!Hive.isBoxOpen(QaidaProgressHiveDataSource.manifestBoxName)) {
      await Hive.openBox(QaidaProgressHiveDataSource.manifestBoxName);
    }
  }

  String _manifestKey(String trackId, String lessonId) => "$trackId:$lessonId";
  String _etagKey(String trackId, String lessonId) =>
      "etag:$trackId:$lessonId";

  Future<String?> getStorageBaseUrl() async => defaultCdnBaseUrl;

  /// Checks whether an email address has Qari/Admin privileges on Cloudflare D1.
  Future<bool> isUserAdmin(String email) async {
    if (email.trim().isEmpty) return false;
    try {
      final response = await _dio.get(
        "$defaultApiUrl/api/v1/admin/verify",
        queryParameters: {"email": email.trim()},
      );
      if (response.statusCode == 200 && response.data != null) {
        return response.data["isAdmin"] == true;
      }
    } catch (e) {
      debugPrint("Cloudflare Qari verification failed ($email): $e");
    }
    return false;
  }

  /// Fetches track-aware audio manifest from Cloudflare Edge with ETag caching
  /// and seamless offline Hive fallback.
  Future<Map<String, QaidaAudioEntry>> getLessonManifest(
    String lessonId, {
    String? trackId,
    bool forceRefresh = false,
  }) async {
    await _ensureBoxOpen();
    final resolvedTrack =
        trackId ?? QaidaAudioCacheDataSource.inferTrackId(lessonId);
    final cacheKey = _manifestKey(resolvedTrack, lessonId);
    final etagKey = _etagKey(resolvedTrack, lessonId);
    final cachedEtag = forceRefresh ? null : _manifestBox.get(etagKey) as String?;

    try {
      final response = await _dio.get(
        "$defaultApiUrl/api/v1/manifest/$resolvedTrack/$lessonId",
        options: Options(
          headers: {
            if (cachedEtag != null && cachedEtag.isNotEmpty)
              "If-None-Match": cachedEtag,
          },
          validateStatus: (status) =>
              status != null && (status == 200 || status == 304),
        ),
      );

      if (response.statusCode == 304) {
        return _getCachedLessonManifest(resolvedTrack, lessonId);
      }

      if (response.statusCode == 200 && response.data != null) {
        final entriesRaw =
            response.data["entries"] as Map<String, dynamic>? ?? {};
        final Map<String, QaidaAudioEntry> entries = {};

        for (final entry in entriesRaw.entries) {
          if (entry.value is Map) {
            try {
              entries[entry.key] = QaidaAudioEntry.fromJson(
                Map<String, dynamic>.from(entry.value as Map),
              );
            } catch (_) {}
          }
        }

        await _manifestBox.put(cacheKey, entriesRaw);
        final newEtag = response.headers.value("etag");
        if (newEtag != null && newEtag.isNotEmpty) {
          await _manifestBox.put(etagKey, newEtag);
        }

        _notifyLessonControllers(lessonId, entries);
        return entries;
      }
    } catch (e) {
      debugPrint(
        "Audio manifest offline/fallback ($resolvedTrack/$lessonId): $e",
      );
    }

    return _getCachedLessonManifest(resolvedTrack, lessonId);
  }

  /// Fetches item audio counts per lesson for a track (`noorani` or `nadiatul`).
  Future<Map<String, int>> getTrackManifestSummary(String trackId) async {
    try {
      final response = await _dio.get(
        "$defaultApiUrl/api/v1/manifest/$trackId/summary",
      );
      if (response.statusCode == 200 && response.data != null) {
        final raw = response.data["lessons"] as Map<String, dynamic>? ?? {};
        return raw.map((k, v) {
          if (v is num) return MapEntry(k, v.toInt());
          if (v is Map) {
            return MapEntry(k, (v["publishedCount"] as num?)?.toInt() ?? 0);
          }
          return MapEntry(k, 0);
        });
      }
    } catch (e) {
      debugPrint("Track summary fetch warning ($trackId): $e");
    }
    return {};
  }

  /// Authenticates a Qari/Scholar against Cloudflare D1 & returns a session Bearer token.
  Future<({String token, String email, String? name, String role})>
      signInQariWithPasscode({
    required String email,
    required String passcode,
  }) async {
    try {
      final response = await _dio.post(
        "$defaultApiUrl/api/v1/auth/login",
        data: {
          "email": email.trim(),
          "passcode": passcode,
        },
        options: Options(
          contentType: Headers.jsonContentType,
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      final data = response.data;
      if (response.statusCode == 200 &&
          data is Map &&
          data["success"] == true &&
          data["token"] is String) {
        final user = data["user"] as Map? ?? {};
        return (
          token: data["token"] as String,
          email: (user["email"] as String?) ?? email.trim().toLowerCase(),
          name: user["name"] as String?,
          role: (user["role"] as String?) ?? "qari",
        );
      }
      final errMsg = data is Map ? data["error"]?.toString() : null;
      throw Exception(
        errMsg ?? "ক্লাউড লগইন ব্যর্থ হয়েছে (${response.statusCode ?? 'unknown'})",
      );
    } on DioException catch (e) {
      throw Exception(
        "নেটওয়ার্ক সমস্যার কারণে ক্লাউড লগইন সম্পন্ন হয়নি: ${e.message}",
      );
    }
  }

  /// Broadcasts cached manifest immediately and emits updated manifest when refreshed.
  Stream<Map<String, QaidaAudioEntry>> watchLessonManifest(
    String lessonId, {
    String? trackId,
  }) {
    final resolvedTrack =
        trackId ?? QaidaAudioCacheDataSource.inferTrackId(lessonId);
    final controller = _lessonControllers.putIfAbsent(
      lessonId,
      () => StreamController<Map<String, QaidaAudioEntry>>.broadcast(),
    );

    // Trigger immediate cache emit + background edge sync
    Future.microtask(() async {
      await _ensureBoxOpen();
      final cached = _getCachedLessonManifest(resolvedTrack, lessonId);
      if (cached.isNotEmpty && !controller.isClosed) {
        controller.add(cached);
      }
      final fresh = await getLessonManifest(lessonId, trackId: resolvedTrack);
      if (!controller.isClosed) {
        controller.add(fresh);
      }
    });

    return controller.stream;
  }

  Future<QaidaAudioEntry?> getItemAudioEntry(
    String lessonId,
    String itemId, {
    String? trackId,
  }) async {
    final manifest = await getLessonManifest(lessonId, trackId: trackId);
    return manifest[itemId];
  }

  /// Updates local Hive manifest mirror and notifies active watchers immediately.
  Future<void> updateItemAudioEntry({
    String? trackId,
    required String lessonId,
    required String itemId,
    required QaidaAudioEntry entry,
  }) async {
    await _ensureBoxOpen();
    final resolvedTrack =
        trackId ?? QaidaAudioCacheDataSource.inferTrackId(lessonId);
    final cached = _getCachedLessonManifest(resolvedTrack, lessonId);
    cached[itemId] = entry;
    final rawMap = {
      for (final e in cached.entries) e.key: e.value.toJson(),
    };
    await _manifestBox.put(_manifestKey(resolvedTrack, lessonId), rawMap);
    _notifyLessonControllers(lessonId, cached);
  }

  Map<String, QaidaAudioEntry> _getCachedLessonManifest(
    String trackId,
    String lessonId,
  ) {
    if (!Hive.isBoxOpen(QaidaProgressHiveDataSource.manifestBoxName)) {
      return {};
    }
    final raw =
        _manifestBox.get(_manifestKey(trackId, lessonId)) ?? _manifestBox.get(lessonId);
    if (raw is Map) {
      final Map<String, QaidaAudioEntry> entries = {};
      for (final e in raw.entries) {
        if (e.value is Map) {
          try {
            entries[e.key.toString()] = QaidaAudioEntry.fromJson(
              Map<String, dynamic>.from(e.value as Map),
            );
          } catch (_) {}
        }
      }
      return entries;
    }
    return {};
  }

  void _notifyLessonControllers(
    String lessonId,
    Map<String, QaidaAudioEntry> entries,
  ) {
    final ctrl = _lessonControllers[lessonId];
    if (ctrl != null && !ctrl.isClosed) {
      ctrl.add(entries);
    }
  }
}
