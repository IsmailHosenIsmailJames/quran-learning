import "dart:convert";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:flutter/services.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class QaidaCurriculumLocalDataSource {
  static const String _tracksIndexPath = "assets/qaida/tracks_index.json";

  List<QaidaTrack>? _cachedTracks;
  final Map<String, QaidaLesson> _cachedLessons = {};

  /// Loads available tracks (Noorani, Nadiatul) from assets.
  Future<List<QaidaTrack>> getTracks() async {
    if (_cachedTracks != null && _cachedTracks!.isNotEmpty) {
      return _cachedTracks!;
    }
    final rawJson = await rootBundle.loadString(_tracksIndexPath);
    final List<dynamic> jsonList = jsonDecode(rawJson) as List<dynamic>;
    _cachedTracks = jsonList
        .map((e) => QaidaTrack.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return _cachedTracks!;
  }

  /// Loads a specific lesson given its track and file name.
  Future<QaidaLesson> getLessonDetail({
    required String trackId,
    required String lessonFileName,
  }) async {
    final cacheKey = "$trackId/$lessonFileName";
    if (_cachedLessons.containsKey(cacheKey)) {
      return _cachedLessons[cacheKey]!;
    }

    final path = "assets/qaida/$trackId/$lessonFileName";
    final rawJson = await rootBundle.loadString(path);
    final Map<String, dynamic> jsonMap =
        jsonDecode(rawJson) as Map<String, dynamic>;
    final lesson = QaidaLesson.fromJson(jsonMap);
    _cachedLessons[cacheKey] = lesson;
    return lesson;
  }

  /// Clears in-memory caches.
  void clearCache() {
    _cachedTracks = null;
    _cachedLessons.clear();
  }
}
