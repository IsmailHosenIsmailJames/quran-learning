import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/core/l10n/region_language_detector.dart";
import "package:quran_learning/src/features/qaida/domain/entities/learning_stats.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_reciter.dart";

@lazySingleton
class QaidaProgressHiveDataSource {
  static const String progressBoxName = "qaida_progress_box";
  static const String settingsBoxName = "qaida_settings_box";
  static const String manifestBoxName = "qaida_audio_manifest_box";
  static const String statsBoxName = "qaida_stats_box";
  static const String bookmarksBoxName = "qaida_bookmarks_box";
  static const String customItemsBoxName = "qaida_custom_items_box";
  static const String localRecordingsBoxName = "qaida_local_recordings_box";

  static const String activeQariEmailKey = "active_qari_email";
  static const String cloudSessionTokenKey = "cloud_session_token";
  static const String linkedReciterIdKey = "linked_reciter_id";
  static const String activeUserRoleKey = "active_user_role";
  static const String activeTeacherJoinCodeKey = "active_teacher_join_code";
  static const String activeTeacherNameKey = "active_teacher_name";
  static const String confirmedTeacherEmailsKey = "confirmed_teacher_emails";
  static const String selectedReciterIdKey = "selected_reciter_id";
  static const String lessonReciterOverridesKey = "lesson_reciter_overrides";
  static const String joinedRecitersKey = "joined_reciters";
  static const String fallbackToDefaultAudioKey = "fallback_to_default_audio";
  static const String appLanguageKey = "app_language";
  static const String hasSelectedLanguageKey = "has_selected_language";

  Box get _progressBox => Hive.box(progressBoxName);
  Box get _settingsBox => Hive.box(settingsBoxName);
  Box get _statsBox => Hive.box(statsBoxName);
  Box get _bookmarksBox => Hive.box(bookmarksBoxName);
  Box get _customItemsBox => Hive.box(customItemsBoxName);
  Box get _localRecordingsBox => Hive.box(localRecordingsBoxName);

  Future<void> ensureBoxesOpen() async {
    for (final name in const [
      progressBoxName,
      settingsBoxName,
      manifestBoxName,
      statsBoxName,
      bookmarksBoxName,
      customItemsBoxName,
      localRecordingsBoxName,
    ]) {
      if (!Hive.isBoxOpen(name)) {
        await Hive.openBox(name);
      }
    }
  }

  // ─── Lesson Progress ────────────────────────────────────────────────────

  Future<QaidaLessonProgress?> getLessonProgress(String lessonId) async {
    await ensureBoxesOpen();
    final raw = _progressBox.get(lessonId);
    if (raw == null) return null;
    try {
      final map = Map<String, dynamic>.from(raw as Map);
      return QaidaLessonProgress.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, QaidaLessonProgress>> getAllProgress() async {
    await ensureBoxesOpen();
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

  Future<void> saveLessonProgress(QaidaLessonProgress progress) async {
    await ensureBoxesOpen();
    await _progressBox.put(progress.lessonId, progress.toJson());
  }

  Future<void> markItemCompleted(String lessonId, String itemId) async {
    await ensureBoxesOpen();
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

  Future<Map<String, int>> getLessonPracticeCounts(String lessonId) async {
    await ensureBoxesOpen();
    final raw = _statsBox.get("practice_counts:$lessonId");
    if (raw is Map) {
      return raw.map(
        (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
      );
    }
    return {};
  }

  Future<Map<String, int>> incrementItemPracticeCount(
    String lessonId,
    String itemId,
  ) async {
    await ensureBoxesOpen();
    final counts = await getLessonPracticeCounts(lessonId);
    counts[itemId] = (counts[itemId] ?? 0) + 1;
    await _statsBox.put("practice_counts:$lessonId", counts);
    return counts;
  }

  Future<void> recordQuizResult({
    required String lessonId,
    required int score,
    required int stars,
    List<String>? weakItems,
    List<String>? masteredItems,
  }) async {
    await ensureBoxesOpen();
    final current = await getLessonProgress(lessonId) ??
        QaidaLessonProgress(
          lessonId: lessonId,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );

    final completedSet = current.completedItemIds.toSet();
    if (masteredItems != null) {
      completedSet.addAll(masteredItems);
    }

    final weakSet = current.weakItemIds.toSet();
    if (masteredItems != null) {
      weakSet.removeAll(masteredItems);
    }
    if (weakItems != null) {
      weakSet.addAll(weakItems);
      completedSet.removeAll(weakItems);
    }

    final updated = current.copyWith(
      completedItemIds: completedSet.toList(),
      quizBestScore:
          score > current.quizBestScore ? score : current.quizBestScore,
      stars: stars > current.stars ? stars : current.stars,
      weakItemIds: weakSet.toList(),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await saveLessonProgress(updated);
  }

  // ─── Learning Stats & Streaks ───────────────────────────────────────────

  Future<LearningStats> getLearningStats() async {
    await ensureBoxesOpen();
    final raw = _statsBox.get("learning_stats");
    if (raw is Map) {
      try {
        return LearningStats.fromJson(Map<String, dynamic>.from(raw))
            .normalizedForDate(DateTime.now());
      } catch (_) {}
    }
    return const LearningStats();
  }

  Future<LearningStats> recordPracticeActivity({
    int itemsIncrement = 1,
    bool completedQuiz = false,
  }) async {
    await ensureBoxesOpen();
    final current = await getLearningStats();
    final updated = current.recordPractice(
      now: DateTime.now(),
      itemsIncrement: itemsIncrement,
      completedQuiz: completedQuiz,
    );
    await _statsBox.put("learning_stats", updated.toJson());
    return updated;
  }

  Future<void> setDailyGoal(int goal) async {
    await ensureBoxesOpen();
    final current = await getLearningStats();
    final updated = current.copyWith(dailyGoal: goal.clamp(5, 50));
    await _statsBox.put("learning_stats", updated.toJson());
  }

  // ─── Bookmarks ──────────────────────────────────────────────────────────

  static String bookmarkKey(String lessonId, String itemId) =>
      "$lessonId::$itemId";

  Future<Set<String>> getBookmarks() async {
    await ensureBoxesOpen();
    final raw = _bookmarksBox.get("bookmarked_keys");
    if (raw is List) {
      return raw.map((e) => e.toString()).toSet();
    }
    return {};
  }

  Future<bool> isBookmarked(String lessonId, String itemId) async {
    final all = await getBookmarks();
    return all.contains(bookmarkKey(lessonId, itemId));
  }

  Future<bool> toggleBookmark(String lessonId, String itemId) async {
    await ensureBoxesOpen();
    final all = await getBookmarks();
    final key = bookmarkKey(lessonId, itemId);
    final bool added;
    if (all.contains(key)) {
      all.remove(key);
      added = false;
    } else {
      all.add(key);
      added = true;
    }
    await _bookmarksBox.put("bookmarked_keys", all.toList());
    return added;
  }

  // ─── 100% Local Custom Vocabulary & Makhraj Items ─────────────────────────

  Future<List<QaidaItem>> getCustomLessonItems({
    required String trackId,
    required String lessonId,
  }) async {
    await ensureBoxesOpen();
    final rawList = _customItemsBox.get("$trackId:$lessonId");
    if (rawList is List) {
      return rawList
          .whereType<Map>()
          .map((e) => _mapToQaidaItem(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  Future<Map<String, List<QaidaItem>>> getAllCustomLessonItems(
    String trackId,
  ) async {
    await ensureBoxesOpen();
    final Map<String, List<QaidaItem>> result = {};
    final prefix = "$trackId:";
    for (final key in _customItemsBox.keys) {
      final keyStr = key.toString();
      if (keyStr.startsWith(prefix)) {
        final lessonId = keyStr.substring(prefix.length);
        final rawList = _customItemsBox.get(key);
        if (rawList is List) {
          final items = rawList
              .whereType<Map>()
              .map((e) => _mapToQaidaItem(Map<String, dynamic>.from(e)))
              .toList();
          if (items.isNotEmpty) {
            result[lessonId] = items;
          }
        }
      }
    }
    return result;
  }

  Future<QaidaItem> saveCustomLessonItem({
    required String trackId,
    required String lessonId,
    required QaidaItem item,
  }) async {
    await ensureBoxesOpen();
    final itemId = item.itemId.trim().isNotEmpty
        ? item.itemId.trim()
        : "custom_${DateTime.now().millisecondsSinceEpoch}";

    final saved = item.copyWith(
      itemId: itemId,
      arabicIndopak: item.arabicIndopak.trim(),
      arabicUthmani: item.arabicUthmani.trim().isNotEmpty
          ? item.arabicUthmani.trim()
          : item.arabicIndopak.trim(),
      transliterationBn: item.transliterationBn.trim(),
      transliterationEn: item.transliterationEn.trim(),
      isCustom: true,
    );

    final cacheKey = "$trackId:$lessonId";
    final currentList = List<dynamic>.from(
      (_customItemsBox.get(cacheKey) as List?) ?? const [],
    );

    final rawMap = _qaidaItemToMap(saved);
    final idx = currentList.indexWhere(
      (e) => e is Map && e["itemId"] == saved.itemId,
    );
    if (idx >= 0) {
      currentList[idx] = rawMap;
    } else {
      currentList.add(rawMap);
    }
    await _customItemsBox.put(cacheKey, currentList);
    return saved;
  }

  Future<bool> deleteCustomLessonItem({
    required String trackId,
    required String lessonId,
    required String itemId,
  }) async {
    await ensureBoxesOpen();
    final cacheKey = "$trackId:$lessonId";
    final currentList = List<dynamic>.from(
      (_customItemsBox.get(cacheKey) as List?) ?? const [],
    );
    currentList.removeWhere((e) => e is Map && e["itemId"] == itemId);
    await _customItemsBox.put(cacheKey, currentList);
    return true;
  }

  QaidaItem _mapToQaidaItem(Map<String, dynamic> row) {
    MakhrajInfo? makhraj;
    final titleBn = row["makhrajTitleBn"] as String?;
    final guideBn = row["makhrajGuideBn"] as String?;
    final titleEn = row["makhrajTitleEn"] as String?;
    final guideEn = row["makhrajGuideEn"] as String?;
    final zoneKey = row["makhrajZoneKey"] as String? ?? "lisan";

    final hasBnMakhraj = titleBn != null &&
        titleBn.trim().isNotEmpty &&
        guideBn != null &&
        guideBn.trim().isNotEmpty;
    final hasEnMakhraj = titleEn != null &&
        titleEn.trim().isNotEmpty &&
        guideEn != null &&
        guideEn.trim().isNotEmpty;

    if (hasBnMakhraj || hasEnMakhraj) {
      makhraj = MakhrajInfo(
        zoneKey: zoneKey,
        titleBn: titleBn ?? "",
        titleEn: titleEn,
        guideBn: guideBn ?? "",
        guideEn: guideEn,
      );
    }

    return QaidaItem(
      itemId: (row["itemId"] ?? "").toString(),
      arabicIndopak: (row["arabicIndopak"] ?? "").toString(),
      arabicUthmani:
          (row["arabicUthmani"] ?? row["arabicIndopak"] ?? "").toString(),
      transliterationBn: (row["transliterationBn"] ?? "").toString(),
      transliterationEn: (row["transliterationEn"] ?? "").toString(),
      tajweedTag: (row["tajweedTag"] ?? "none").toString(),
      makhraj: makhraj,
      hintBn: row["hintBn"] as String?,
      hintEn: row["hintEn"] as String?,
      displayOrder: (row["displayOrder"] as num?)?.toInt() ?? 999,
      isCustom: true,
    );
  }

  Map<String, dynamic> _qaidaItemToMap(QaidaItem item) => {
        "itemId": item.itemId,
        "arabicIndopak": item.arabicIndopak,
        "arabicUthmani": item.arabicUthmani,
        "transliterationBn": item.transliterationBn,
        "transliterationEn": item.transliterationEn,
        "tajweedTag": item.tajweedTag,
        "makhrajZoneKey": item.makhraj?.zoneKey,
        "makhrajTitleBn": item.makhraj?.titleBn,
        "makhrajTitleEn": item.makhraj?.titleEn,
        "makhrajGuideBn": item.makhraj?.guideBn,
        "makhrajGuideEn": item.makhraj?.guideEn,
        "hintBn": item.hintBn,
        "hintEn": item.hintEn,
        "displayOrder": item.displayOrder,
      };

  // ─── Local Teacher Audio Recordings Index ───────────────────────────────

  Future<void> setLocalRecordingMeta({
    required String trackId,
    required String lessonId,
    required String itemId,
    required String path,
  }) async {
    await ensureBoxesOpen();
    await _localRecordingsBox.put(
      "$trackId:$lessonId:$itemId",
      {
        "path": path,
        "updatedAt": DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  Future<void> removeLocalRecordingMeta({
    required String trackId,
    required String lessonId,
    required String itemId,
  }) async {
    await ensureBoxesOpen();
    await _localRecordingsBox.delete("$trackId:$lessonId:$itemId");
  }

  Future<Map<String, String>> getLocalRecordingsForLesson({
    required String trackId,
    required String lessonId,
  }) async {
    await ensureBoxesOpen();
    final prefix = "$trackId:$lessonId:";
    final Map<String, String> result = {};
    for (final key in _localRecordingsBox.keys) {
      final k = key.toString();
      if (k.startsWith(prefix)) {
        final val = _localRecordingsBox.get(key);
        if (val is Map && val["path"] != null) {
          result[k.substring(prefix.length)] = val["path"].toString();
        }
      }
    }
    return result;
  }

  // ─── Settings Persistence ──────────────────────────────────────────────

  Future<String> getSelectedTrackId({String defaultTrack = "noorani"}) async {
    await ensureBoxesOpen();
    return _settingsBox.get("selected_track_id", defaultValue: defaultTrack)
        as String;
  }

  Future<void> setSelectedTrackId(String trackId) async {
    await ensureBoxesOpen();
    await _settingsBox.put("selected_track_id", trackId);
  }

  Future<String> getPreferredScript({String defaultScript = "indopak"}) async {
    await ensureBoxesOpen();
    return _settingsBox.get("script_type", defaultValue: defaultScript)
        as String;
  }

  Future<void> setPreferredScript(String script) async {
    await ensureBoxesOpen();
    await _settingsBox.put("script_type", script);
  }

  Future<double> getPlaybackSpeed({double defaultSpeed = 1.0}) async {
    await ensureBoxesOpen();
    return (_settingsBox.get("playback_speed", defaultValue: defaultSpeed)
            as num)
        .toDouble();
  }

  Future<void> setPlaybackSpeed(double speed) async {
    await ensureBoxesOpen();
    await _settingsBox.put("playback_speed", speed);
  }

  Future<String> getAppMode() async {
    await ensureBoxesOpen();
    return _settingsBox.get("app_mode", defaultValue: "learner") as String;
  }

  Future<void> setAppMode(String mode) async {
    await ensureBoxesOpen();
    await _settingsBox.put("app_mode", mode);
  }

  Future<String> getThemeModeString() async {
    await ensureBoxesOpen();
    return _settingsBox.get("theme_mode", defaultValue: "system") as String;
  }

  Future<void> setThemeModeString(String mode) async {
    await ensureBoxesOpen();
    await _settingsBox.put("theme_mode", mode);
  }

  Future<bool> getShowTransliteration() async {
    await ensureBoxesOpen();
    return _settingsBox.get("show_transliteration", defaultValue: true) as bool;
  }

  Future<void> setShowTransliteration(bool show) async {
    await ensureBoxesOpen();
    await _settingsBox.put("show_transliteration", show);
  }

  Future<bool> getShowTajweedColors() async {
    await ensureBoxesOpen();
    return _settingsBox.get("show_tajweed_colors", defaultValue: true) as bool;
  }

  Future<void> setShowTajweedColors(bool show) async {
    await ensureBoxesOpen();
    await _settingsBox.put("show_tajweed_colors", show);
  }

  Future<bool> getQuizSfxMuted() async {
    await ensureBoxesOpen();
    return _settingsBox.get("quiz_sfx_muted", defaultValue: false) as bool;
  }

  Future<void> setQuizSfxMuted(bool muted) async {
    await ensureBoxesOpen();
    await _settingsBox.put("quiz_sfx_muted", muted);
  }

  Future<String> getAppLanguage({String? defaultLanguage}) async {
    await ensureBoxesOpen();
    final val = _settingsBox.get(appLanguageKey) as String?;
    if (val == "bn" || val == "en") return val!;
    return defaultLanguage ?? RegionLanguageDetector.detectDefaultLanguageCode();
  }

  Future<void> setAppLanguage(String languageCode) async {
    await ensureBoxesOpen();
    final normalized = languageCode == "bn" ? "bn" : "en";
    await _settingsBox.put(appLanguageKey, normalized);
  }

  Future<bool> getHasSelectedLanguage() async {
    await ensureBoxesOpen();
    return _settingsBox.get(hasSelectedLanguageKey, defaultValue: false)
        as bool;
  }

  Future<void> setHasSelectedLanguage(bool selected) async {
    await ensureBoxesOpen();
    await _settingsBox.put(hasSelectedLanguageKey, selected);
  }

  Future<String?> getLastLessonId(String trackId) async {
    await ensureBoxesOpen();
    final raw = _settingsBox.get("last_lesson_id_by_track");
    if (raw is Map) {
      return raw[trackId]?.toString();
    }
    return null;
  }

  Future<void> setLastLessonId(String trackId, String lessonId) async {
    await ensureBoxesOpen();
    final raw = _settingsBox.get("last_lesson_id_by_track");
    final Map<String, dynamic> map =
        raw is Map ? Map<String, dynamic>.from(raw) : {};
    map[trackId] = lessonId;
    await _settingsBox.put("last_lesson_id_by_track", map);
  }

  // ─── Optional Qari Email (only for cloud audio publishing) ──────────────

  String? getActiveQariEmailSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return null;
    final val = _settingsBox.get(activeQariEmailKey) as String?;
    if (val == null || val.trim().isEmpty) return null;
    return val.trim();
  }

  Future<String?> getActiveQariEmail() async {
    await ensureBoxesOpen();
    final val = _settingsBox.get(activeQariEmailKey) as String?;
    if (val == null || val.trim().isEmpty) return null;
    return val.trim();
  }

  Future<void> setActiveQariEmail(String? email) async {
    await ensureBoxesOpen();
    if (email == null || email.trim().isEmpty) {
      await _settingsBox.delete(activeQariEmailKey);
    } else {
      await _settingsBox.put(activeQariEmailKey, email.trim());
    }
  }

  String? getCloudSessionTokenSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return null;
    final val = _settingsBox.get(cloudSessionTokenKey) as String?;
    if (val == null || val.trim().isEmpty) return null;
    return val.trim();
  }

  Future<void> setCloudSessionToken(String? token) async {
    await ensureBoxesOpen();
    if (token == null || token.trim().isEmpty) {
      await _settingsBox.delete(cloudSessionTokenKey);
    } else {
      await _settingsBox.put(cloudSessionTokenKey, token.trim());
    }
  }

  // ─── Multi-Teacher Audio Preferences & Teacher Workspace Session ────────

  String? getLinkedReciterIdSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return null;
    final val = _settingsBox.get(linkedReciterIdKey) as String?;
    if (val == null || val.trim().isEmpty) return null;
    return val.trim();
  }

  Future<void> setLinkedReciterId(String? reciterId) async {
    await ensureBoxesOpen();
    if (reciterId == null || reciterId.trim().isEmpty) {
      await _settingsBox.delete(linkedReciterIdKey);
    } else {
      await _settingsBox.put(linkedReciterIdKey, reciterId.trim());
    }
  }

  String? getActiveUserRoleSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return null;
    final val = _settingsBox.get(activeUserRoleKey) as String?;
    if (val == null || val.trim().isEmpty) return null;
    return val.trim();
  }

  Future<void> setActiveUserRole(String? role) async {
    await ensureBoxesOpen();
    if (role == null || role.trim().isEmpty) {
      await _settingsBox.delete(activeUserRoleKey);
    } else {
      await _settingsBox.put(activeUserRoleKey, role.trim());
    }
  }

  String? getActiveTeacherJoinCodeSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return null;
    final val = _settingsBox.get(activeTeacherJoinCodeKey) as String?;
    if (val == null || val.trim().isEmpty) return null;
    return val.trim();
  }

  Future<void> setActiveTeacherJoinCode(String? code) async {
    await ensureBoxesOpen();
    if (code == null || code.trim().isEmpty) {
      await _settingsBox.delete(activeTeacherJoinCodeKey);
    } else {
      await _settingsBox.put(activeTeacherJoinCodeKey, code.trim());
    }
  }

  String? getActiveTeacherNameSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return null;
    final val = _settingsBox.get(activeTeacherNameKey) as String?;
    if (val == null || val.trim().isEmpty) return null;
    return val.trim();
  }

  Future<void> setActiveTeacherName(String? name) async {
    await ensureBoxesOpen();
    if (name == null || name.trim().isEmpty) {
      await _settingsBox.delete(activeTeacherNameKey);
    } else {
      await _settingsBox.put(activeTeacherNameKey, name.trim());
    }
  }

  bool hasConfirmedTeacherNameSync(String email) {
    if (!Hive.isBoxOpen(settingsBoxName)) return false;
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return false;
    final raw = _settingsBox.get(confirmedTeacherEmailsKey);
    if (raw is List) {
      return raw.map((e) => e.toString().trim().toLowerCase()).contains(clean);
    }
    return false;
  }

  Future<void> markTeacherNameConfirmed(String email) async {
    await ensureBoxesOpen();
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return;
    final raw = _settingsBox.get(confirmedTeacherEmailsKey);
    final list = raw is List
        ? raw.map((e) => e.toString().trim().toLowerCase()).toSet()
        : <String>{};
    list.add(clean);
    await _settingsBox.put(confirmedTeacherEmailsKey, list.toList());
  }

  String getSelectedReciterIdSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return "default";
    final val = _settingsBox.get(selectedReciterIdKey) as String?;
    if (val == null || val.trim().isEmpty) return "default";
    return val.trim();
  }

  Future<String> getSelectedReciterId() async {
    await ensureBoxesOpen();
    return getSelectedReciterIdSync();
  }

  Future<void> setSelectedReciterId(String reciterId) async {
    await ensureBoxesOpen();
    final clean = reciterId.trim().isEmpty ? "default" : reciterId.trim();
    await _settingsBox.put(selectedReciterIdKey, clean);
  }

  Map<String, String> getLessonReciterOverridesSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return {};
    final raw = _settingsBox.get(lessonReciterOverridesKey);
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
    }
    return {};
  }

  Future<Map<String, String>> getLessonReciterOverrides() async {
    await ensureBoxesOpen();
    return getLessonReciterOverridesSync();
  }

  Future<void> setLessonReciterOverride(
    String lessonId,
    String? reciterId,
  ) async {
    await ensureBoxesOpen();
    final map = Map<String, String>.from(getLessonReciterOverridesSync());
    if (reciterId == null || reciterId.trim().isEmpty) {
      map.remove(lessonId);
    } else {
      map[lessonId] = reciterId.trim();
    }
    await _settingsBox.put(lessonReciterOverridesKey, map);
  }

  String getEffectiveReciterIdForLessonSync(String lessonId) {
    final overrides = getLessonReciterOverridesSync();
    return overrides[lessonId] ?? getSelectedReciterIdSync();
  }

  List<QaidaReciter> getJoinedRecitersSync() {
    if (!Hive.isBoxOpen(settingsBoxName)) return [];
    final raw = _settingsBox.get(joinedRecitersKey);
    if (raw is List) {
      final list = <QaidaReciter>[];
      for (final item in raw) {
        if (item is Map) {
          try {
            list.add(QaidaReciter.fromJson(Map<String, dynamic>.from(item)));
          } catch (_) {}
        }
      }
      return list;
    }
    return [];
  }

  Future<List<QaidaReciter>> getJoinedReciters() async {
    await ensureBoxesOpen();
    return getJoinedRecitersSync();
  }

  QaidaReciter? getJoinedReciterByIdSync(String reciterId) {
    for (final r in getJoinedRecitersSync()) {
      if (r.id == reciterId) return r;
    }
    return null;
  }

  Future<List<QaidaReciter>> saveJoinedReciter(QaidaReciter reciter) async {
    await ensureBoxesOpen();
    final list = List<QaidaReciter>.from(getJoinedRecitersSync());
    final idx = list.indexWhere((r) => r.id == reciter.id);
    if (idx >= 0) {
      list[idx] = reciter;
    } else {
      list.insert(0, reciter);
    }
    await _settingsBox.put(
      joinedRecitersKey,
      list.map((r) => r.toJson()).toList(),
    );
    return list;
  }

  Future<List<QaidaReciter>> removeJoinedReciter(String reciterId) async {
    await ensureBoxesOpen();
    final list = getJoinedRecitersSync()
        .where((r) => r.id != reciterId)
        .toList();
    await _settingsBox.put(
      joinedRecitersKey,
      list.map((r) => r.toJson()).toList(),
    );
    return list;
  }

  Future<bool> getFallbackToDefaultAudio() async {
    await ensureBoxesOpen();
    return _settingsBox.get(fallbackToDefaultAudioKey, defaultValue: true)
        as bool;
  }

  Future<void> setFallbackToDefaultAudio(bool enabled) async {
    await ensureBoxesOpen();
    await _settingsBox.put(fallbackToDefaultAudioKey, enabled);
  }
}
