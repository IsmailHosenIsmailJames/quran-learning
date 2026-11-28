import "dart:async";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_reciter.dart";
import "package:quran_learning/src/features/qaida/domain/entities/teacher_workspace_status.dart";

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

  String _manifestKey(String reciterId, String trackId, String lessonId) =>
      reciterId == "default"
          ? "$trackId:$lessonId"
          : "$reciterId:$trackId:$lessonId";

  String _etagKey(String reciterId, String trackId, String lessonId) =>
      reciterId == "default"
          ? "etag:$trackId:$lessonId"
          : "etag:$reciterId:$trackId:$lessonId";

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

  /// Fetches track-aware & reciter-aware audio manifest from Cloudflare Edge
  /// with ETag caching, offline Hive fallback, and optional fallback to default Qari.
  Future<Map<String, QaidaAudioEntry>> getLessonManifest(
    String lessonId, {
    String? trackId,
    String reciterId = "default",
    String? joinCode,
    String? authToken,
    bool fallbackToDefault = false,
    bool forceRefresh = false,
  }) async {
    await _ensureBoxOpen();
    final resolvedTrack =
        trackId ?? QaidaAudioCacheDataSource.inferTrackId(lessonId);
    final effectiveReciterId =
        reciterId.trim().isEmpty ? "default" : reciterId.trim();

    final primary = await _fetchSingleReciterLessonManifest(
      trackId: resolvedTrack,
      lessonId: lessonId,
      reciterId: effectiveReciterId,
      joinCode: joinCode,
      authToken: authToken,
      forceRefresh: forceRefresh,
    );

    if (effectiveReciterId == "default" || !fallbackToDefault) {
      _notifyLessonControllers(
        "$effectiveReciterId:$lessonId",
        primary,
        legacyLessonId: effectiveReciterId == "default" ? lessonId : null,
      );
      return primary;
    }

    final defaultManifest = await _fetchSingleReciterLessonManifest(
      trackId: resolvedTrack,
      lessonId: lessonId,
      reciterId: "default",
      forceRefresh: forceRefresh,
    );

    final merged = <String, QaidaAudioEntry>{};
    for (final e in defaultManifest.entries) {
      merged[e.key] = e.value.copyWith(reciterId: "default", isFallback: true);
    }
    for (final e in primary.entries) {
      merged[e.key] =
          e.value.copyWith(reciterId: effectiveReciterId, isFallback: false);
    }

    _notifyLessonControllers("$effectiveReciterId:$lessonId", merged);
    return merged;
  }

  Future<Map<String, QaidaAudioEntry>> _fetchSingleReciterLessonManifest({
    required String trackId,
    required String lessonId,
    required String reciterId,
    String? joinCode,
    String? authToken,
    bool forceRefresh = false,
  }) async {
    final cacheKey = _manifestKey(reciterId, trackId, lessonId);
    final etagKey = _etagKey(reciterId, trackId, lessonId);
    final cachedEtag = forceRefresh ? null : _manifestBox.get(etagKey) as String?;

    try {
      final response = await _dio.get(
        "$defaultApiUrl/api/v1/manifest/$trackId/$lessonId",
        queryParameters: {
          if (reciterId != "default") "reciterId": reciterId,
          if (joinCode != null && joinCode.trim().isNotEmpty)
            "joinCode": joinCode.trim(),
          if (authToken != null && authToken.trim().isNotEmpty)
            "includePending": "true",
        },
        options: Options(
          headers: {
            if (cachedEtag != null && cachedEtag.isNotEmpty)
              "If-None-Match": cachedEtag,
            if (authToken != null && authToken.trim().isNotEmpty)
              "authorization": "Bearer ${authToken.trim()}",
          },
          validateStatus: (status) =>
              status != null && (status == 200 || status == 304),
        ),
      );

      if (response.statusCode == 304) {
        return _getCachedLessonManifest(reciterId, trackId, lessonId);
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
              ).copyWith(reciterId: reciterId, isFallback: false);
            } catch (_) {}
          }
        }

        await _manifestBox.put(cacheKey, {
          for (final e in entries.entries) e.key: e.value.toJson(),
        });
        final newEtag = response.headers.value("etag");
        if (newEtag != null && newEtag.isNotEmpty) {
          await _manifestBox.put(etagKey, newEtag);
        }
        return entries;
      }
    } catch (e) {
      debugPrint(
        "Audio manifest offline/fallback ($reciterId/$trackId/$lessonId): $e",
      );
    }

    return _getCachedLessonManifest(reciterId, trackId, lessonId);
  }

  /// Fetches item audio counts per lesson for a track (`noorani` or `nadiatul`).
  Future<Map<String, int>> getTrackManifestSummary(
    String trackId, {
    String reciterId = "default",
    String? joinCode,
    String? authToken,
  }) async {
    try {
      final response = await _dio.get(
        "$defaultApiUrl/api/v1/manifest/$trackId/summary",
        queryParameters: {
          if (reciterId != "default") "reciterId": reciterId,
          if (joinCode != null && joinCode.trim().isNotEmpty)
            "joinCode": joinCode.trim(),
        },
        options: Options(
          headers: {
            if (authToken != null && authToken.trim().isNotEmpty)
              "authorization": "Bearer ${authToken.trim()}",
          },
        ),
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
  Future<
      ({
        String token,
        String email,
        String? name,
        String role,
        String linkedReciterId,
        String? joinCode,
      })> signInQariWithPasscode({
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
        final reciter = data["reciter"] as Map?;
        return (
          token: data["token"] as String,
          email: (user["email"] as String?) ?? email.trim().toLowerCase(),
          name: user["name"] as String?,
          role: (user["role"] as String?) ?? "qari",
          linkedReciterId:
              (user["linkedReciterId"] as String?) ?? "default",
          joinCode: reciter?["joinCode"] as String?,
        );
      }
      final errMsg = data is Map ? data["error"]?.toString() : null;
      throw Exception(
        errMsg ??
            AppStrings.current.errCloudLoginFailed(
              "${response.statusCode ?? 'unknown'}",
            ),
      );
    } on DioException catch (e) {
      throw Exception(
        AppStrings.current.errCloudLoginNetwork("${e.message}"),
      );
    }
  }

  /// Exchanges a Google ID token for a global teacher session + private reciter profile.
  Future<
      ({
        String token,
        String email,
        String? name,
        String role,
        QaidaReciter reciter,
        bool isNewProfile,
      })> signInTeacherWithGoogleIdToken({
    required String idToken,
    String? displayName,
    String? avatarUrl,
  }) async {
    try {
      final response = await _dio.post(
        "$defaultApiUrl/api/v1/auth/teacher-google",
        data: {
          "idToken": idToken,
          if (displayName != null) "displayName": displayName,
          if (avatarUrl != null) "avatarUrl": avatarUrl,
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
        final reciterMap =
            Map<String, dynamic>.from((data["reciter"] as Map?) ?? const {});
        return (
          token: data["token"] as String,
          email: (user["email"] as String?) ?? "",
          name: user["name"] as String?,
          role: (user["role"] as String?) ?? "teacher",
          reciter: QaidaReciter.fromJson(reciterMap),
          isNewProfile: data["isNewProfile"] == true,
        );
      }
      final errMsg = data is Map ? data["error"]?.toString() : null;
      throw Exception(
        errMsg ??
            AppStrings.current.errCloudLoginFailed(
              "${response.statusCode ?? 'unknown'}",
            ),
      );
    } on DioException catch (e) {
      throw Exception(
        AppStrings.current.errCloudLoginNetwork("${e.message}"),
      );
    }
  }

  /// Fetches publicly verified teachers (and official default Qari).
  Future<List<QaidaReciter>> listPublicReciters({
    String? query,
    String? trackId,
    String? lessonId,
    String? language,
  }) async {
    final response = await _dio.get(
      "$defaultApiUrl/api/v1/reciters",
      queryParameters: {
        if (query != null && query.trim().isNotEmpty) "q": query.trim(),
        if (trackId != null && trackId.trim().isNotEmpty)
          "trackId": trackId.trim(),
        if (lessonId != null && lessonId.trim().isNotEmpty)
          "lessonId": lessonId.trim(),
        if (language != null && language.trim().isNotEmpty)
          "language": language.trim(),
      },
    );
    if (response.statusCode == 200 && response.data is Map) {
      final raw = response.data["reciters"] as List? ?? const [];
      return raw
          .whereType<Map>()
          .map((m) => QaidaReciter.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }
    return [];
  }

  /// Resolves a private or public teacher profile using their Teacher Join Code.
  Future<QaidaReciter> joinReciterByCode(String code) async {
    final clean = code.trim().toUpperCase();
    final response = await _dio.get(
      "$defaultApiUrl/api/v1/reciters/join/$clean",
      options: Options(
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    final data = response.data;
    if (response.statusCode == 200 &&
        data is Map &&
        data["success"] == true &&
        data["reciter"] is Map) {
      return QaidaReciter.fromJson(
        Map<String, dynamic>.from(data["reciter"] as Map),
      );
    }
    final errMsg = data is Map ? data["error"]?.toString() : null;
    throw Exception(errMsg ?? "Teacher code not found.");
  }

  Future<TeacherWorkspaceProfile> getMyTeacherWorkspace(String token) async {
    final response = await _dio.get(
      "$defaultApiUrl/api/v1/teacher/me",
      options: Options(
        headers: {"authorization": "Bearer $token"},
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    final data = response.data;
    if (response.statusCode == 200 && data is Map && data["success"] == true) {
      return TeacherWorkspaceProfile.fromJson(Map<String, dynamic>.from(data));
    }
    final errMsg = data is Map ? data["error"]?.toString() : null;
    throw Exception(errMsg ?? "Could not load teacher workspace.");
  }

  Future<QaidaReciter> updateTeacherProfile({
    required String token,
    String? name,
    String? nameEn,
    String? title,
    String? qualification,
    String? language,
    String? country,
    String? gender,
    String? bio,
  }) async {
    final response = await _dio.put(
      "$defaultApiUrl/api/v1/teacher/profile",
      data: {
        if (name != null) "name": name,
        if (nameEn != null) "nameEn": nameEn,
        if (title != null) "title": title,
        if (qualification != null) "qualification": qualification,
        if (language != null) "language": language,
        if (country != null) "country": country,
        if (gender != null) "gender": gender,
        if (bio != null) "bio": bio,
      },
      options: Options(
        headers: {"authorization": "Bearer $token"},
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    final data = response.data;
    if (response.statusCode == 200 &&
        data is Map &&
        data["success"] == true &&
        data["reciter"] is Map) {
      return QaidaReciter.fromJson(
        Map<String, dynamic>.from(data["reciter"] as Map),
      );
    }
    final errMsg = data is Map ? data["error"]?.toString() : null;
    throw Exception(errMsg ?? "Failed to update profile.");
  }

  Future<String> rotateTeacherJoinCode(String token) async {
    final response = await _dio.post(
      "$defaultApiUrl/api/v1/teacher/rotate-join-code",
      options: Options(
        headers: {"authorization": "Bearer $token"},
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    final data = response.data;
    if (response.statusCode == 200 &&
        data is Map &&
        data["success"] == true &&
        data["joinCode"] is String) {
      return data["joinCode"] as String;
    }
    final errMsg = data is Map ? data["error"]?.toString() : null;
    throw Exception(errMsg ?? "Failed to rotate join code.");
  }

  Future<void> submitLessonForPublicReview({
    required String token,
    required String trackId,
    required String lessonId,
  }) async {
    final response = await _dio.post(
      "$defaultApiUrl/api/v1/teacher/lessons/$trackId/$lessonId/submit-public",
      options: Options(
        headers: {"authorization": "Bearer $token"},
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    final data = response.data;
    if (response.statusCode == 200 && data is Map && data["success"] == true) {
      return;
    }
    final errMsg = data is Map ? data["error"]?.toString() : null;
    throw Exception(errMsg ?? "Could not submit lesson for public review.");
  }

  Future<void> reportAudioContent({
    required String reciterId,
    String? trackId,
    String? lessonId,
    String? itemId,
    required String reason,
    String? details,
  }) async {
    final response = await _dio.post(
      "$defaultApiUrl/api/v1/reciters/reports",
      data: {
        "reciterId": reciterId,
        if (trackId != null) "trackId": trackId,
        if (lessonId != null) "lessonId": lessonId,
        if (itemId != null) "itemId": itemId,
        "reason": reason,
        if (details != null && details.trim().isNotEmpty)
          "details": details.trim(),
      },
      options: Options(
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    final data = response.data;
    if (response.statusCode == 201 && data is Map && data["success"] == true) {
      return;
    }
    final errMsg = data is Map ? data["error"]?.toString() : null;
    throw Exception(errMsg ?? "Could not submit report.");
  }

  /// Broadcasts cached manifest immediately and emits updated manifest when refreshed.
  Stream<Map<String, QaidaAudioEntry>> watchLessonManifest(
    String lessonId, {
    String? trackId,
    String reciterId = "default",
    String? joinCode,
    String? authToken,
    bool fallbackToDefault = false,
  }) {
    final resolvedTrack =
        trackId ?? QaidaAudioCacheDataSource.inferTrackId(lessonId);
    final effectiveReciter =
        reciterId.trim().isEmpty ? "default" : reciterId.trim();
    final ctrlKey = "$effectiveReciter:$lessonId";
    final controller = _lessonControllers.putIfAbsent(
      ctrlKey,
      () => StreamController<Map<String, QaidaAudioEntry>>.broadcast(),
    );

    // Trigger immediate cache emit + background edge sync
    Future.microtask(() async {
      await _ensureBoxOpen();
      final cached = _getCachedLessonManifest(
        effectiveReciter,
        resolvedTrack,
        lessonId,
      );
      if (cached.isNotEmpty && !controller.isClosed) {
        controller.add(cached);
      }
      final fresh = await getLessonManifest(
        lessonId,
        trackId: resolvedTrack,
        reciterId: effectiveReciter,
        joinCode: joinCode,
        authToken: authToken,
        fallbackToDefault: fallbackToDefault,
      );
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
    String reciterId = "default",
    String? joinCode,
    String? authToken,
  }) async {
    final manifest = await getLessonManifest(
      lessonId,
      trackId: trackId,
      reciterId: reciterId,
      joinCode: joinCode,
      authToken: authToken,
    );
    return manifest[itemId];
  }

  /// Updates local Hive manifest mirror and notifies active watchers immediately.
  Future<void> updateItemAudioEntry({
    String? trackId,
    required String lessonId,
    required String itemId,
    String reciterId = "default",
    required QaidaAudioEntry entry,
  }) async {
    await _ensureBoxOpen();
    final resolvedTrack =
        trackId ?? QaidaAudioCacheDataSource.inferTrackId(lessonId);
    final effectiveReciter =
        reciterId.trim().isEmpty ? "default" : reciterId.trim();
    final cached =
        _getCachedLessonManifest(effectiveReciter, resolvedTrack, lessonId);
    cached[itemId] = entry.copyWith(reciterId: effectiveReciter);
    final rawMap = {
      for (final e in cached.entries) e.key: e.value.toJson(),
    };
    await _manifestBox.put(
      _manifestKey(effectiveReciter, resolvedTrack, lessonId),
      rawMap,
    );
    _notifyLessonControllers(
      "$effectiveReciter:$lessonId",
      cached,
      legacyLessonId: effectiveReciter == "default" ? lessonId : null,
    );
  }

  Map<String, QaidaAudioEntry> _getCachedLessonManifest(
    String reciterId,
    String trackId,
    String lessonId,
  ) {
    if (!Hive.isBoxOpen(QaidaProgressHiveDataSource.manifestBoxName)) {
      return {};
    }
    final raw = _manifestBox.get(_manifestKey(reciterId, trackId, lessonId)) ??
        (reciterId == "default" ? _manifestBox.get(lessonId) : null);
    if (raw is Map) {
      final Map<String, QaidaAudioEntry> entries = {};
      for (final e in raw.entries) {
        if (e.value is Map) {
          try {
            entries[e.key.toString()] = QaidaAudioEntry.fromJson(
              Map<String, dynamic>.from(e.value as Map),
            ).copyWith(reciterId: reciterId);
          } catch (_) {}
        }
      }
      return entries;
    }
    return {};
  }

  void _notifyLessonControllers(
    String ctrlKey,
    Map<String, QaidaAudioEntry> entries, {
    String? legacyLessonId,
  }) {
    final ctrl = _lessonControllers[ctrlKey];
    if (ctrl != null && !ctrl.isClosed) {
      ctrl.add(entries);
    }
    if (legacyLessonId != null) {
      final legacyCtrl = _lessonControllers[legacyLessonId];
      if (legacyCtrl != null && !legacyCtrl.isClosed) {
        legacyCtrl.add(entries);
      }
    }
  }
}
