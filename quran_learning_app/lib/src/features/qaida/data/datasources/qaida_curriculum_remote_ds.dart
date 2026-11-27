import "dart:async";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";

/// 100% local curriculum extension datasource backed solely by Hive CE & bundled presets.
/// Zero network calls: custom vocabulary, Makhraj edits, and presets stay completely local.
@lazySingleton
class QaidaCurriculumRemoteDataSource {
  final QaidaProgressHiveDataSource _hiveDs;

  QaidaCurriculumRemoteDataSource(this._hiveDs);

  Future<List<MakhrajPreset>> getMakhrajPresets() async =>
      MakhrajPreset.authentic17Presets;

  Future<List<QaidaItem>> getCustomLessonItems({
    required String trackId,
    required String lessonId,
  }) =>
      _hiveDs.getCustomLessonItems(trackId: trackId, lessonId: lessonId);

  Future<Map<String, List<QaidaItem>>> getAllCustomLessonItems(
    String trackId,
  ) =>
      _hiveDs.getAllCustomLessonItems(trackId);

  Future<QaidaItem> saveCustomLessonItem({
    required String trackId,
    required String lessonId,
    required QaidaItem item,
    String? userEmail,
  }) =>
      _hiveDs.saveCustomLessonItem(
        trackId: trackId,
        lessonId: lessonId,
        item: item,
      );

  Future<bool> deleteCustomLessonItem({
    required String trackId,
    required String lessonId,
    required String itemId,
  }) =>
      _hiveDs.deleteCustomLessonItem(
        trackId: trackId,
        lessonId: lessonId,
        itemId: itemId,
      );
}
