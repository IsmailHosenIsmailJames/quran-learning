/// Local disk audio cache metrics for a single lesson.
class LessonAudioCacheStatus {
  final String lessonId;
  final String trackId;
  final int totalItems;
  final int manifestCount;
  final int cachedCount;
  final int localRecordingCount;
  final int cachedBytes;

  const LessonAudioCacheStatus({
    required this.lessonId,
    required this.trackId,
    required this.totalItems,
    this.manifestCount = 0,
    this.cachedCount = 0,
    this.localRecordingCount = 0,
    this.cachedBytes = 0,
  });

  int get availableOfflineCount => cachedCount;

  bool get isFullyCached {
    if (manifestCount > 0) return cachedCount >= manifestCount;
    return totalItems > 0 && cachedCount >= totalItems;
  }

  double get ratio {
    final target = manifestCount > 0 ? manifestCount : totalItems;
    if (target <= 0) return 0.0;
    return (cachedCount / target).clamp(0.0, 1.0);
  }
}

/// Summary of all cached remote audio and local teacher recordings on disk.
class AudioCacheOverview {
  final int totalRemoteBytes;
  final int totalLocalRecordingBytes;
  final int totalCachedFiles;
  final int localRecordingCount;
  final Map<String, LessonAudioCacheStatus> byLesson;

  const AudioCacheOverview({
    this.totalRemoteBytes = 0,
    this.totalLocalRecordingBytes = 0,
    this.totalCachedFiles = 0,
    this.localRecordingCount = 0,
    this.byLesson = const {},
  });

  int get totalBytes => totalRemoteBytes + totalLocalRecordingBytes;
}
