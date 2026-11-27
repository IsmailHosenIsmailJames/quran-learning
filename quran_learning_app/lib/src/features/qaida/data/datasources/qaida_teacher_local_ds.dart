import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/domain/entities/sabak_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/student_profile.dart";

/// 100% local persistence for Teacher / Ustad Mode: Student Roster & Sabak Logs.
@lazySingleton
class QaidaTeacherLocalDataSource {
  static const String studentsBoxName = "qaida_students_box";
  static const String sabakLogsBoxName = "qaida_sabak_logs_box";

  Box get _studentsBox => Hive.box(studentsBoxName);
  Box get _sabakLogsBox => Hive.box(sabakLogsBoxName);

  Future<void> ensureBoxesOpen() async {
    if (!Hive.isBoxOpen(studentsBoxName)) {
      await Hive.openBox(studentsBoxName);
    }
    if (!Hive.isBoxOpen(sabakLogsBoxName)) {
      await Hive.openBox(sabakLogsBoxName);
    }
  }

  Future<List<StudentProfile>> getStudents() async {
    await ensureBoxesOpen();
    final List<StudentProfile> list = [];
    for (final key in _studentsBox.keys) {
      final raw = _studentsBox.get(key);
      if (raw is Map) {
        try {
          list.add(StudentProfile.fromJson(Map<String, dynamic>.from(raw)));
        } catch (_) {}
      }
    }
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Future<StudentProfile?> getStudent(String id) async {
    await ensureBoxesOpen();
    final raw = _studentsBox.get(id);
    if (raw is Map) {
      try {
        return StudentProfile.fromJson(Map<String, dynamic>.from(raw));
      } catch (_) {}
    }
    return null;
  }

  Future<StudentProfile> saveStudent(StudentProfile profile) async {
    await ensureBoxesOpen();
    final updated = profile.copyWith(
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _studentsBox.put(updated.id, updated.toJson());
    return updated;
  }

  Future<void> deleteStudent(String id) async {
    await ensureBoxesOpen();
    await _studentsBox.delete(id);
    // Clean up associated Sabak logs
    final toDelete = <dynamic>[];
    for (final key in _sabakLogsBox.keys) {
      final raw = _sabakLogsBox.get(key);
      if (raw is Map && raw["studentId"] == id) {
        toDelete.add(key);
      }
    }
    for (final k in toDelete) {
      await _sabakLogsBox.delete(k);
    }
  }

  Future<StudentProfile?> markStudentItemStatus({
    required String studentId,
    required String itemKey,
    required bool mastered,
  }) async {
    final student = await getStudent(studentId);
    if (student == null) return null;

    final masteredSet = List<String>.from(student.masteredItemIds);
    final revisionSet = List<String>.from(student.revisionItemIds);

    if (mastered) {
      revisionSet.remove(itemKey);
      if (!masteredSet.contains(itemKey)) masteredSet.add(itemKey);
    } else {
      masteredSet.remove(itemKey);
      if (!revisionSet.contains(itemKey)) revisionSet.add(itemKey);
    }

    return saveStudent(
      student.copyWith(
        masteredItemIds: masteredSet,
        revisionItemIds: revisionSet,
      ),
    );
  }

  Future<List<SabakEntry>> getSabakLogs(String studentId) async {
    await ensureBoxesOpen();
    final List<SabakEntry> list = [];
    for (final key in _sabakLogsBox.keys) {
      final raw = _sabakLogsBox.get(key);
      if (raw is Map && raw["studentId"] == studentId) {
        try {
          list.add(SabakEntry.fromJson(Map<String, dynamic>.from(raw)));
        } catch (_) {}
      }
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<SabakEntry> addSabakLog(SabakEntry entry) async {
    await ensureBoxesOpen();
    await _sabakLogsBox.put(entry.id, entry.toJson());
    // Also update student's currentLessonId & timestamp
    final student = await getStudent(entry.studentId);
    if (student != null) {
      await saveStudent(student.copyWith(currentLessonId: entry.lessonId));
    }
    return entry;
  }

  Future<void> deleteSabakLog(String id) async {
    await ensureBoxesOpen();
    await _sabakLogsBox.delete(id);
  }
}
