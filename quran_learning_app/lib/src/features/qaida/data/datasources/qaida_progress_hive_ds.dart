import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class QaidaProgressHiveDataSource {
  static const String progressBoxName = "qaida_progress_box";
  static const String settingsBoxName = "qaida_settings_box";
  static const String manifestBoxName = "qaida_audio_manifest_box";

  Box get _progressBox => Hive.box(progressBoxName);
  Box get _settingsBox => Hive.box(settingsBoxName);

  Future<void> _ensureBoxesOpen() async {
    if (!Hive.isBoxOpen(progressBoxName)) {
      await Hive.openBox(progressBoxName);
    }
    if (!Hive.isBoxOpen(settingsBoxName)) {
      await Hive.openBox(settingsBoxName);
    }
    if (!Hive.isBoxOpen(manifestBoxName)) {
      await Hive.openBox(manifestBoxName);
    }
  }

  /// Retrieves progress for a specific lesson.
  Future<QaidaLessonProgress?> getLessonProgress(String lessonId) async {
    await _ensureBoxesOpen();
    final raw = _progressBox.get(lessonId);
    if (raw == null) return null;
    try {
      final map = Map<String, dynamic>.from(raw as Map);
      return QaidaLessonProgress.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  /// Retrieves all saved lesson progresses.
  Future<Map<String, QaidaLessonProgress>> getAllProgress() async {
    await _ensureBoxesOpen();
    final Map<String, QaidaLessonProgress> result = {};
    for (final key in _progressBox.keys) {
      final raw = _progressBox.get(key);
      if (raw != null) {
        try {
          final map = Map<String, dynamic>.from(raw as Map);
          result[key.toString()] = QaidaLessonProgress.fromJson(map);
        } catch (_) {}
      }
    }
    return result;
  }

  /// Saves or updates a lesson progress entity.
  Future<void> saveLessonProgress(QaidaLessonProgress progress) async {
    await _ensureBoxesOpen();
    await _progressBox.put(progress.lessonId, progress.toJson());
  }

  /// Marks a specific item as completed inside a lesson.
  Future<void> markItemCompleted(String lessonId, String itemId) async {
    await _ensureBoxesOpen();
    final current = await getLessonProgress(lessonId) ??
        QaidaLessonProgress(
          lessonId: lessonId,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );

    if (!current.completedItemIds.contains(itemId)) {
      final updated = current.copyWith(
        completedItemIds: [...current.completedItemIds, itemId],
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
      await saveLessonProgress(updated);
    }
  }

  /// Records quiz performance and updates weak item IDs.
  Future<void> recordQuizResult({
    required String lessonId,
    required int score,
    required int stars,
    List<String>? weakItems,
  }) async {
    await _ensureBoxesOpen();
    final current = await getLessonProgress(lessonId) ??
        QaidaLessonProgress(
          lessonId: lessonId,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );

    final updated = current.copyWith(
      quizBestScore: score > current.quizBestScore ? score : current.quizBestScore,
      stars: stars > current.stars ? stars : current.stars,
      weakItemIds: weakItems ?? current.weakItemIds,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await saveLessonProgress(updated);
  }

  // ─── Settings Persistence ──────────────────────────────────────────────

  Future<String> getSelectedTrackId({String defaultTrack = "noorani"}) async {
    await _ensureBoxesOpen();
    return _settingsBox.get("selected_track_id", defaultValue: defaultTrack)
        as String;
  }

  Future<void> setSelectedTrackId(String trackId) async {
    await _ensureBoxesOpen();
    await _settingsBox.put("selected_track_id", trackId);
  }

  Future<String> getPreferredScript({String defaultScript = "indopak"}) async {
    await _ensureBoxesOpen();
    return _settingsBox.get("script_type", defaultValue: defaultScript)
        as String;
  }

  Future<void> setPreferredScript(String script) async {
    await _ensureBoxesOpen();
    await _settingsBox.put("script_type", script);
  }

  Future<double> getPlaybackSpeed({double defaultSpeed = 1.0}) async {
    await _ensureBoxesOpen();
    return (_settingsBox.get("playback_speed", defaultValue: defaultSpeed)
            as num)
        .toDouble();
  }

  Future<void> setPlaybackSpeed(double speed) async {
    await _ensureBoxesOpen();
    await _settingsBox.put("playback_speed", speed);
  }

  // ─── Qari / Teacher Auth Persistence ──────────────────────────────────

  static const String activeQariEmailKey = "active_qari_email";
  static const String defaultQariEmail = "md.ismailhosenismailjames@gmail.com";

  String getActiveQariEmailSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return defaultQariEmail;
    return _settingsBox.get(activeQariEmailKey, defaultValue: defaultQariEmail)
            as String? ??
        defaultQariEmail;
  }

  Future<String> getActiveQariEmail() async {
    await _ensureBoxesOpen();
    return _settingsBox.get(activeQariEmailKey, defaultValue: defaultQariEmail)
            as String? ??
        defaultQariEmail;
  }

  Future<void> setActiveQariEmail(String? email) async {
    await _ensureBoxesOpen();
    if (email == null || email.trim().isEmpty) {
      await _settingsBox.delete(activeQariEmailKey);
    } else {
      await _settingsBox.put(activeQariEmailKey, email.trim());
    }
  }
}
