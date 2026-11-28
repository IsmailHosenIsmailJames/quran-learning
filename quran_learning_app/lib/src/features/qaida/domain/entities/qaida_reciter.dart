class QaidaReciter {
  final String id;
  final String name;
  final String? nameEn;
  final String? title;
  final String style;
  final String qiraat;
  final String? bio;
  final String? qualification;
  final String language;
  final String? country;
  final String? gender;
  final String? avatarUrl;
  final bool isDefault;
  final String visibility;
  final String? joinCode;
  final String? sampleAudioUrl;
  final int recordingCount;
  final int approvedLessonCount;
  final List<String> approvedLessonIds;
  final Map<String, int> recordedLessonCounts;
  final int storageBytesUsed;

  const QaidaReciter({
    required this.id,
    required this.name,
    this.nameEn,
    this.title,
    this.style = "teacher",
    this.qiraat = "Hafs an Asim",
    this.bio,
    this.qualification,
    this.language = "bn",
    this.country,
    this.gender,
    this.avatarUrl,
    this.isDefault = false,
    this.visibility = "private",
    this.joinCode,
    this.sampleAudioUrl,
    this.recordingCount = 0,
    this.approvedLessonCount = 0,
    this.approvedLessonIds = const [],
    this.recordedLessonCounts = const {},
    this.storageBytesUsed = 0,
  });

  bool get isVerifiedPublic =>
      isDefault || visibility == "public_verified";

  bool get isPrivate => !isDefault && visibility != "public_verified";

  bool hasLesson(String lessonId) {
    if (isDefault) return true;
    if (approvedLessonIds.contains(lessonId)) return true;
    return (recordedLessonCounts[lessonId] ?? 0) > 0;
  }

  String displayName({bool preferEnglish = false}) {
    if (preferEnglish && nameEn != null && nameEn!.trim().isNotEmpty) {
      return nameEn!.trim();
    }
    return name;
  }

  QaidaReciter copyWith({
    String? id,
    String? name,
    String? nameEn,
    String? title,
    String? style,
    String? qiraat,
    String? bio,
    String? qualification,
    String? language,
    String? country,
    String? gender,
    String? avatarUrl,
    bool? isDefault,
    String? visibility,
    String? joinCode,
    String? sampleAudioUrl,
    int? recordingCount,
    int? approvedLessonCount,
    List<String>? approvedLessonIds,
    Map<String, int>? recordedLessonCounts,
    int? storageBytesUsed,
  }) {
    return QaidaReciter(
      id: id ?? this.id,
      name: name ?? this.name,
      nameEn: nameEn ?? this.nameEn,
      title: title ?? this.title,
      style: style ?? this.style,
      qiraat: qiraat ?? this.qiraat,
      bio: bio ?? this.bio,
      qualification: qualification ?? this.qualification,
      language: language ?? this.language,
      country: country ?? this.country,
      gender: gender ?? this.gender,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isDefault: isDefault ?? this.isDefault,
      visibility: visibility ?? this.visibility,
      joinCode: joinCode ?? this.joinCode,
      sampleAudioUrl: sampleAudioUrl ?? this.sampleAudioUrl,
      recordingCount: recordingCount ?? this.recordingCount,
      approvedLessonCount: approvedLessonCount ?? this.approvedLessonCount,
      approvedLessonIds: approvedLessonIds ?? this.approvedLessonIds,
      recordedLessonCounts: recordedLessonCounts ?? this.recordedLessonCounts,
      storageBytesUsed: storageBytesUsed ?? this.storageBytesUsed,
    );
  }

  factory QaidaReciter.fromJson(Map<String, dynamic> json) {
    final approvedRaw = json["approvedLessons"];
    final List<String> approvedIds = [];
    if (approvedRaw is List) {
      for (final item in approvedRaw) {
        if (item is Map && item["lessonId"] != null) {
          approvedIds.add(item["lessonId"].toString());
        } else if (item is String) {
          approvedIds.add(item);
        }
      }
    } else if (json["approvedLessonIds"] is List) {
      for (final item in (json["approvedLessonIds"] as List)) {
        approvedIds.add(item.toString());
      }
    }

    final recordedRaw = json["recordedLessons"];
    final Map<String, int> recordedMap = {};
    if (recordedRaw is List) {
      for (final item in recordedRaw) {
        if (item is Map && item["lessonId"] != null) {
          recordedMap[item["lessonId"].toString()] =
              (item["itemCount"] as num?)?.toInt() ?? 0;
        }
      }
    } else if (json["recordedLessonCounts"] is Map) {
      (json["recordedLessonCounts"] as Map).forEach((k, v) {
        recordedMap[k.toString()] = (v as num?)?.toInt() ?? 0;
      });
    }

    return QaidaReciter(
      id: (json["id"] ?? "default").toString(),
      name: (json["name"] ?? "Official Qari").toString(),
      nameEn: json["nameEn"] as String?,
      title: json["title"] as String?,
      style: (json["style"] ?? "teacher").toString(),
      qiraat: (json["qiraat"] ?? "Hafs an Asim").toString(),
      bio: json["bio"] as String?,
      qualification: json["qualification"] as String?,
      language: (json["language"] ?? "bn").toString(),
      country: json["country"] as String?,
      gender: json["gender"] as String?,
      avatarUrl: json["avatarUrl"] as String?,
      isDefault: json["isDefault"] == true || json["id"] == "default",
      visibility: (json["visibility"] ??
              (json["id"] == "default" ? "public_verified" : "private"))
          .toString(),
      joinCode: json["joinCode"] as String?,
      sampleAudioUrl: json["sampleAudioUrl"] as String?,
      recordingCount: (json["recordingCount"] as num?)?.toInt() ?? 0,
      approvedLessonCount:
          (json["approvedLessonCount"] as num?)?.toInt() ?? approvedIds.length,
      approvedLessonIds: approvedIds,
      recordedLessonCounts: recordedMap,
      storageBytesUsed: (json["storageBytesUsed"] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        if (nameEn != null) "nameEn": nameEn,
        if (title != null) "title": title,
        "style": style,
        "qiraat": qiraat,
        if (bio != null) "bio": bio,
        if (qualification != null) "qualification": qualification,
        "language": language,
        if (country != null) "country": country,
        if (gender != null) "gender": gender,
        if (avatarUrl != null) "avatarUrl": avatarUrl,
        "isDefault": isDefault,
        "visibility": visibility,
        if (joinCode != null) "joinCode": joinCode,
        if (sampleAudioUrl != null) "sampleAudioUrl": sampleAudioUrl,
        "recordingCount": recordingCount,
        "approvedLessonCount": approvedLessonCount,
        "approvedLessonIds": approvedLessonIds,
        "recordedLessonCounts": recordedLessonCounts,
        "storageBytesUsed": storageBytesUsed,
      };
}
