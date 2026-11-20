import "dart:async";
import "package:dio/dio.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:firebase_database/firebase_database.dart";
import "package:flutter/foundation.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class QaidaManifestRemoteDataSource {
  static const String defaultApiUrl =
      "https://quran-learning-backend.albayan-quran.workers.dev";
  static const String defaultCdnBaseUrl =
      "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev";

  final Dio _dio = Dio();

  QaidaManifestRemoteDataSource();

  FirebaseDatabase? get _database {
    try {
      return FirebaseDatabase.instance;
    } catch (_) {
      return null;
    }
  }

  Box get _manifestBox =>
      Hive.box(QaidaProgressHiveDataSource.manifestBoxName);

  Future<void> _ensureBoxOpen() async {
    if (!Hive.isBoxOpen(QaidaProgressHiveDataSource.manifestBoxName)) {
      await Hive.openBox(QaidaProgressHiveDataSource.manifestBoxName);
    }
  }

  /// Base public storage URL configured in Cloudflare R2 / Backend.
  Future<String?> getStorageBaseUrl() async {
    return defaultCdnBaseUrl;
  }

  /// Checks whether an email address has admin privileges via Cloudflare API.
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
      debugPrint("Cloudflare admin check failed ($email): $e");
    }

    // Secondary fallback to Firebase RTDB if configured
    final db = _database;
    if (db != null) {
      try {
        final sanitized = email.trim().toLowerCase().replaceAll(".", "_");
        final snapshot =
            await db.ref("qaida_config/admins/$sanitized").get();
        if (snapshot.exists && snapshot.value == true) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }

  /// Retrieves the audio manifest for an entire lesson (online via Cloudflare edge with offline Hive fallback).
  Future<Map<String, QaidaAudioEntry>> getLessonManifest(String lessonId) async {
    await _ensureBoxOpen();

    // 1. Primary: Cloudflare Workers Edge API (Ultra fast & Edge cached)
    try {
      final response = await _dio.get(
        "$defaultApiUrl/api/v1/manifest/noorani/$lessonId",
      );
      if (response.statusCode == 200 && response.data != null) {
        final entriesRaw = response.data["entries"] as Map<String, dynamic>;
        final Map<String, QaidaAudioEntry> entries = {};

        for (final entry in entriesRaw.entries) {
          if (entry.value is Map) {
            final entryMap = Map<String, dynamic>.from(entry.value as Map);
            entries[entry.key] = QaidaAudioEntry.fromJson(entryMap);
          }
        }

        // Cache into local Hive box for offline use
        await _manifestBox.put(lessonId, entriesRaw);
        return entries;
      }
    } catch (e) {
      debugPrint("Cloudflare manifest fetch failed ($lessonId): $e, trying fallbacks.");
    }

    // 2. Secondary fallback: Firebase RTDB
    final db = _database;
    if (db != null) {
      try {
        final snapshot =
            await db.ref("qaida/audio_manifest/$lessonId").get();
        if (snapshot.exists && snapshot.value is Map) {
          final Map<String, dynamic> rawMap =
              Map<String, dynamic>.from(snapshot.value as Map);
          final Map<String, QaidaAudioEntry> entries = {};

          for (final entry in rawMap.entries) {
            if (entry.value is Map) {
              final entryMap = Map<String, dynamic>.from(entry.value as Map);
              entries[entry.key] = QaidaAudioEntry.fromJson(entryMap);
            }
          }

          // Cache into local Hive box for offline use
          await _manifestBox.put(lessonId, rawMap);
          return entries;
        }
      } catch (e) {
        debugPrint("Firebase manifest fetch failed ($lessonId): $e, falling back to Hive cache.");
      }
    }

    // 3. Tertiary fallback: Local Hive cache
    return _getCachedLessonManifest(lessonId);
  }

  /// Real-time stream of audio manifest updates for a specific lesson.
  Stream<Map<String, QaidaAudioEntry>> watchLessonManifest(String lessonId) {
    final db = _database;
    if (db == null) {
      return Stream.value(_getCachedLessonManifest(lessonId));
    }
    return db
        .ref("qaida/audio_manifest/$lessonId")
        .onValue
        .map((event) {
      final Map<String, QaidaAudioEntry> entries = {};
      final val = event.snapshot.value;
      if (val is Map) {
        final rawMap = Map<String, dynamic>.from(val);
        for (final entry in rawMap.entries) {
          if (entry.value is Map) {
            final entryMap = Map<String, dynamic>.from(entry.value as Map);
            entries[entry.key] = QaidaAudioEntry.fromJson(entryMap);
          }
        }
        // Asynchronously update local cache
        _manifestBox.put(lessonId, rawMap);
      }
      return entries;
    }).handleError((error) {
      debugPrint("Error in watchLessonManifest stream: $error");
      return _getCachedLessonManifest(lessonId);
    });
  }

  /// Retrieves an individual audio entry for an item.
  Future<QaidaAudioEntry?> getItemAudioEntry(
    String lessonId,
    String itemId,
  ) async {
    final manifest = await getLessonManifest(lessonId);
    return manifest[itemId];
  }

  /// Writes an audio entry to Firebase RTDB and updates local Hive mirror.
  Future<void> updateItemAudioEntry({
    required String lessonId,
    required String itemId,
    required QaidaAudioEntry entry,
  }) async {
    await _ensureBoxOpen();
    final db = _database;
    if (db != null) {
      try {
        final ref = db.ref("qaida/audio_manifest/$lessonId/$itemId");
        await ref.set(entry.toJson());
      } catch (e) {
        debugPrint("Error saving audio entry to Firebase RTDB: $e");
      }
    }

    // Update local Hive mirror
    final cached = _getCachedLessonManifest(lessonId);
    cached[itemId] = entry;
    final Map<String, dynamic> rawMap = {
      for (final e in cached.entries) e.key: e.value.toJson(),
    };
    await _manifestBox.put(lessonId, rawMap);
  }

  Map<String, QaidaAudioEntry> _getCachedLessonManifest(String lessonId) {
    final raw = _manifestBox.get(lessonId);
    if (raw is Map) {
      final Map<String, QaidaAudioEntry> entries = {};
      for (final e in raw.entries) {
        if (e.value is Map) {
          try {
            entries[e.key.toString()] =
                QaidaAudioEntry.fromJson(Map<String, dynamic>.from(e.value as Map));
          } catch (_) {}
        }
      }
      return entries;
    }
    return {};
  }
}
