/// 100% local student profile for Teacher / Ustad Mode.
class StudentProfile {
  final String id;
  final String name;
  final int avatarIndex;
  final String trackId;
  final String currentLessonId;
  final List<String> masteredItemIds;
  final List<String> revisionItemIds;
  final int createdAt;
  final int updatedAt;

  const StudentProfile({
    required this.id,
    required this.name,
    this.avatarIndex = 0,
    this.trackId = "noorani",
    this.currentLessonId = "noorani_l01",
    this.masteredItemIds = const [],
    this.revisionItemIds = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  StudentProfile copyWith({
    String? id,
    String? name,
    int? avatarIndex,
    String? trackId,
    String? currentLessonId,
    List<String>? masteredItemIds,
    List<String>? revisionItemIds,
    int? createdAt,
    int? updatedAt,
  }) {
    return StudentProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      trackId: trackId ?? this.trackId,
      currentLessonId: currentLessonId ?? this.currentLessonId,
      masteredItemIds: masteredItemIds ?? this.masteredItemIds,
      revisionItemIds: revisionItemIds ?? this.revisionItemIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "avatarIndex": avatarIndex,
        "trackId": trackId,
        "currentLessonId": currentLessonId,
        "masteredItemIds": masteredItemIds,
        "revisionItemIds": revisionItemIds,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      id: (json["id"] ?? "").toString(),
      name: (json["name"] ?? "").toString(),
      avatarIndex: (json["avatarIndex"] as num?)?.toInt() ?? 0,
      trackId: (json["trackId"] ?? "noorani").toString(),
      currentLessonId: (json["currentLessonId"] ?? "noorani_l01").toString(),
      masteredItemIds: (json["masteredItemIds"] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      revisionItemIds: (json["revisionItemIds"] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      createdAt: (json["createdAt"] as num?)?.toInt() ?? 0,
      updatedAt: (json["updatedAt"] as num?)?.toInt() ?? 0,
    );
  }
}
