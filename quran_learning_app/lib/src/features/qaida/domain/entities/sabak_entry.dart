/// 100% local daily lesson (Sabak / সবক) session log recorded by a teacher.
class SabakEntry {
  final String id;
  final String studentId;
  final String lessonId;
  final String lessonTitleBn;
  final String? lessonTitleEn;
  final int rating; // 1 to 5
  final String notes;
  final int masteredCount;
  final int revisionCount;
  final int createdAt;

  const SabakEntry({
    required this.id,
    required this.studentId,
    required this.lessonId,
    required this.lessonTitleBn,
    this.lessonTitleEn,
    this.rating = 4,
    this.notes = "",
    this.masteredCount = 0,
    this.revisionCount = 0,
    required this.createdAt,
  });

  SabakEntry copyWith({
    String? id,
    String? studentId,
    String? lessonId,
    String? lessonTitleBn,
    String? lessonTitleEn,
    int? rating,
    String? notes,
    int? masteredCount,
    int? revisionCount,
    int? createdAt,
  }) {
    return SabakEntry(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      lessonId: lessonId ?? this.lessonId,
      lessonTitleBn: lessonTitleBn ?? this.lessonTitleBn,
      lessonTitleEn: lessonTitleEn ?? this.lessonTitleEn,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      masteredCount: masteredCount ?? this.masteredCount,
      revisionCount: revisionCount ?? this.revisionCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "studentId": studentId,
        "lessonId": lessonId,
        "lessonTitleBn": lessonTitleBn,
        if (lessonTitleEn != null) "lessonTitleEn": lessonTitleEn,
        "rating": rating,
        "notes": notes,
        "masteredCount": masteredCount,
        "revisionCount": revisionCount,
        "createdAt": createdAt,
      };

  factory SabakEntry.fromJson(Map<String, dynamic> json) {
    return SabakEntry(
      id: (json["id"] ?? "").toString(),
      studentId: (json["studentId"] ?? "").toString(),
      lessonId: (json["lessonId"] ?? "").toString(),
      lessonTitleBn: (json["lessonTitleBn"] ?? "").toString(),
      lessonTitleEn: json["lessonTitleEn"] as String?,
      rating: (json["rating"] as num?)?.toInt() ?? 4,
      notes: (json["notes"] ?? "").toString(),
      masteredCount: (json["masteredCount"] as num?)?.toInt() ?? 0,
      revisionCount: (json["revisionCount"] as num?)?.toInt() ?? 0,
      createdAt: (json["createdAt"] as num?)?.toInt() ?? 0,
    );
  }
}
