import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:dio/dio.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class DownloadQaidaLessonUseCase {
  final IQaidaRepository _repository;

  DownloadQaidaLessonUseCase(this._repository);

  Future<void> call({
    required String lessonId,
    required Map<String, QaidaAudioEntry> entries,
    void Function(double progress, int downloadedCount, int totalCount)? onProgress,
    CancelToken? cancelToken,
  }) {
    return _repository.downloadLessonAudio(
      lessonId: lessonId,
      entries: entries,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
  }

  Future<bool> isFullyDownloaded({
    String reciterId = "default",
    required String lessonId,
    required List<String> itemIds,
    Map<String, int>? versions,
    Map<String, String>? itemReciterIds,
  }) {
    return _repository.isLessonFullyDownloaded(
      reciterId: reciterId,
      lessonId: lessonId,
      itemIds: itemIds,
      versions: versions,
      itemReciterIds: itemReciterIds,
    );
  }
}
