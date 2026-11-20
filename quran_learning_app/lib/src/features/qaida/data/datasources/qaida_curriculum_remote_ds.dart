import "dart:async";
import "package:dio/dio.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:flutter/foundation.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class QaidaCurriculumRemoteDataSource {
  static const String defaultApiUrl =
      "https://quran-learning-backend.albayan-quran.workers.dev";
  static const String customItemsBoxName = "qaida_custom_items_box";

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        "Content-Type": "application/json",
      },
    ),
  );

  Box get _customBox => Hive.box(customItemsBoxName);

  Future<void> _ensureBoxOpen() async {
    if (!Hive.isBoxOpen(customItemsBoxName)) {
      await Hive.openBox(customItemsBoxName);
    }
  }

  /// Fetches the authentic 17 Makhraj presets from Cloudflare or local fallback
  Future<List<MakhrajPreset>> getMakhrajPresets() async {
    try {
      final response = await _dio.get(
        "$defaultApiUrl/api/v1/curriculum/makhraj-presets",
      );
      if (response.statusCode == 200 && response.data != null) {
        final list = response.data["presets"] as List<dynamic>?;
        if (list != null && list.isNotEmpty) {
          return list
              .map((e) => MakhrajPreset.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        }
      }
    } catch (e) {
      debugPrint("Makhraj presets fetch warning: $e, using local authentic presets.");
    }
    return MakhrajPreset.authentic17Presets;
  }

  /// Retrieves custom vocabulary/items added for a specific lesson
  Future<List<QaidaItem>> getCustomLessonItems({
    required String trackId,
    required String lessonId,
  }) async {
    await _ensureBoxOpen();
    final cacheKey = "$trackId:$lessonId";

    // 1. Try remote fetch
    try {
      final response = await _dio.get(
        "$defaultApiUrl/api/v1/curriculum/$trackId/$lessonId/items",
      );
      if (response.statusCode == 200 && response.data != null) {
        final rawList = response.data["items"] as List<dynamic>? ?? [];
        final items = rawList
            .map((e) => _mapBackendItemToQaidaItem(Map<String, dynamic>.from(e as Map)))
            .toList();

        // Update local cache
        await _customBox.put(cacheKey, rawList);
        return items;
      }
    } catch (e) {
      debugPrint("Remote custom lesson items fetch error ($cacheKey): $e");
    }

    // 2. Fallback to Hive cache
    final cached = _customBox.get(cacheKey);
    if (cached is List) {
      return cached
          .map((e) => _mapBackendItemToQaidaItem(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    return [];
  }

  /// Retrieves all custom items grouped by lesson for the whole track
  Future<Map<String, List<QaidaItem>>> getAllCustomLessonItems(
    String trackId,
  ) async {
    try {
      final response = await _dio.get(
        "$defaultApiUrl/api/v1/curriculum/$trackId/all-items",
      );
      if (response.statusCode == 200 && response.data != null) {
        final mapRaw = response.data["itemsByLesson"] as Map<String, dynamic>? ?? {};
        final Map<String, List<QaidaItem>> result = {};
        for (final entry in mapRaw.entries) {
          if (entry.value is List) {
            result[entry.key] = (entry.value as List)
                .map((e) => _mapBackendItemToQaidaItem(Map<String, dynamic>.from(e as Map)))
                .toList();
          }
        }
        return result;
      }
    } catch (e) {
      debugPrint("Error fetching all custom items for track $trackId: $e");
    }
    return {};
  }

  /// Creates or updates a custom vocabulary/letter with Makhraj info
  Future<QaidaItem> saveCustomLessonItem({
    required String trackId,
    required String lessonId,
    required QaidaItem item,
    String? userEmail,
  }) async {
    await _ensureBoxOpen();

    final payload = {
      "itemId": item.itemId.isNotEmpty ? item.itemId : null,
      "arabicIndopak": item.arabicIndopak.trim(),
      "arabicUthmani": item.arabicUthmani.trim().isNotEmpty
          ? item.arabicUthmani.trim()
          : item.arabicIndopak.trim(),
      "transliterationBn": item.transliterationBn.trim(),
      "transliterationEn": item.transliterationEn.trim(),
      "tajweedTag": item.tajweedTag,
      "makhrajZoneKey": item.makhraj?.zoneKey,
      "makhrajTitleBn": item.makhraj?.titleBn,
      "makhrajTitleEn": item.makhraj?.titleEn,
      "makhrajGuideBn": item.makhraj?.guideBn,
      "makhrajGuideEn": item.makhraj?.guideEn,
      "hintBn": item.hintBn,
      "displayOrder": item.displayOrder,
      "createdBy": userEmail ?? "qari",
    };

    QaidaItem savedItem = item.copyWith(isCustom: true);

    try {
      final response = await _dio.post(
        "$defaultApiUrl/api/v1/curriculum/$trackId/$lessonId/items",
        data: payload,
        options: Options(
          headers: {
            if (userEmail != null) "x-user-email": userEmail,
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data != null && data["item"] != null) {
          savedItem = _mapBackendItemToQaidaItem(
            Map<String, dynamic>.from(data["item"] as Map),
          );
        }
      }
    } catch (e) {
      debugPrint("Warning saving custom item to backend: $e. Using local optimistic item.");
    }

    // Persist into local Hive box
    final cacheKey = "$trackId:$lessonId";
    final List<dynamic> currentList = List.from((_customBox.get(cacheKey) as List?) ?? []);
    final index = currentList.indexWhere(
      (e) => (e as Map)["itemId"] == savedItem.itemId,
    );
    final rawItemMap = {
      "itemId": savedItem.itemId,
      "arabicIndopak": savedItem.arabicIndopak,
      "arabicUthmani": savedItem.arabicUthmani,
      "transliterationBn": savedItem.transliterationBn,
      "transliterationEn": savedItem.transliterationEn,
      "tajweedTag": savedItem.tajweedTag,
      "makhrajZoneKey": savedItem.makhraj?.zoneKey,
      "makhrajTitleBn": savedItem.makhraj?.titleBn,
      "makhrajTitleEn": savedItem.makhraj?.titleEn,
      "makhrajGuideBn": savedItem.makhraj?.guideBn,
      "makhrajGuideEn": savedItem.makhraj?.guideEn,
      "hintBn": savedItem.hintBn,
      "displayOrder": savedItem.displayOrder,
    };

    if (index >= 0) {
      currentList[index] = rawItemMap;
    } else {
      currentList.add(rawItemMap);
    }
    await _customBox.put(cacheKey, currentList);

    return savedItem;
  }

  /// Deletes a custom vocabulary item
  Future<bool> deleteCustomLessonItem({
    required String trackId,
    required String lessonId,
    required String itemId,
  }) async {
    await _ensureBoxOpen();
    bool deletedOnBackend = false;

    try {
      final response = await _dio.delete(
        "$defaultApiUrl/api/v1/curriculum/$trackId/$lessonId/items/$itemId",
      );
      if (response.statusCode == 200) {
        deletedOnBackend = true;
      }
    } catch (e) {
      debugPrint("Delete item backend error: $e");
    }

    // Always delete from local Hive cache
    final cacheKey = "$trackId:$lessonId";
    final List<dynamic> currentList = List.from((_customBox.get(cacheKey) as List?) ?? []);
    currentList.removeWhere((e) => (e as Map)["itemId"] == itemId);
    await _customBox.put(cacheKey, currentList);

    return deletedOnBackend || true;
  }

  QaidaItem _mapBackendItemToQaidaItem(Map<String, dynamic> row) {
    MakhrajInfo? makhraj;
    final titleBn = row["makhrajTitleBn"] as String?;
    final guideBn = row["makhrajGuideBn"] as String?;
    final zoneKey = row["makhrajZoneKey"] as String? ?? "lisan";

    if (titleBn != null && titleBn.trim().isNotEmpty && guideBn != null && guideBn.trim().isNotEmpty) {
      makhraj = MakhrajInfo(
        zoneKey: zoneKey,
        titleBn: titleBn,
        titleEn: row["makhrajTitleEn"] as String?,
        guideBn: guideBn,
        guideEn: row["makhrajGuideEn"] as String?,
      );
    }

    return QaidaItem(
      itemId: (row["itemId"] ?? "").toString(),
      arabicIndopak: (row["arabicIndopak"] ?? "").toString(),
      arabicUthmani: (row["arabicUthmani"] ?? row["arabicIndopak"] ?? "").toString(),
      transliterationBn: (row["transliterationBn"] ?? "").toString(),
      transliterationEn: (row["transliterationEn"] ?? "").toString(),
      tajweedTag: (row["tajweedTag"] ?? "none").toString(),
      makhraj: makhraj,
      hintBn: row["hintBn"] as String?,
      displayOrder: (row["displayOrder"] as num?)?.toInt() ?? 999,
      isCustom: true,
    );
  }
}
