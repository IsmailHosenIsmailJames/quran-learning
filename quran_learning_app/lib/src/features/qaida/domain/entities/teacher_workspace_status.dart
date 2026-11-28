import "package:quran_learning/src/features/qaida/domain/entities/qaida_reciter.dart";

class TeacherLessonStatus {
  final String trackId;
  final String lessonId;
  final int uploadedCount;
  final int requiredCount;
  final String publicationStatus;
  final String? reviewNotes;

  const TeacherLessonStatus({
    required this.trackId,
    required this.lessonId,
    required this.uploadedCount,
    required this.requiredCount,
    this.publicationStatus = "private",
    this.reviewNotes,
  });

  bool get isComplete => requiredCount > 0 && uploadedCount >= requiredCount;

  factory TeacherLessonStatus.fromJson(Map<String, dynamic> json) {
    return TeacherLessonStatus(
      trackId: (json["trackId"] ?? "noorani").toString(),
      lessonId: (json["lessonId"] ?? "").toString(),
      uploadedCount: (json["itemCount"] as num?)?.toInt() ?? 0,
      requiredCount: (json["requiredItemCount"] as num?)?.toInt() ?? 0,
      publicationStatus: (json["status"] ?? "private").toString(),
      reviewNotes: json["reviewNotes"] as String?,
    );
  }
}

class TeacherWorkspaceProfile {
  final QaidaReciter reciter;
  final int storageQuotaBytes;
  final Map<String, TeacherLessonStatus> lessons;

  const TeacherWorkspaceProfile({
    required this.reciter,
    required this.storageQuotaBytes,
    required this.lessons,
  });

  factory TeacherWorkspaceProfile.fromJson(Map<String, dynamic> json) {
    final reciterMap =
        Map<String, dynamic>.from((json["reciter"] as Map?) ?? const {});
    final rawLessons = json["lessons"] as List? ?? const [];
    final Map<String, TeacherLessonStatus> lessonMap = {};
    for (final item in rawLessons) {
      if (item is Map) {
        final status =
            TeacherLessonStatus.fromJson(Map<String, dynamic>.from(item));
        if (status.lessonId.isNotEmpty) {
          lessonMap[status.lessonId] = status;
        }
      }
    }
    return TeacherWorkspaceProfile(
      reciter: QaidaReciter.fromJson(reciterMap),
      storageQuotaBytes:
          (json["storageQuotaBytes"] as num?)?.toInt() ?? 75 * 1024 * 1024,
      lessons: lessonMap,
    );
  }
}
