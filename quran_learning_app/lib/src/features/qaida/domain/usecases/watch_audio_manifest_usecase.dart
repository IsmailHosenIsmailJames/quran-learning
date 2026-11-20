import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class WatchAudioManifestUseCase {
  final IQaidaRepository _repository;

  WatchAudioManifestUseCase(this._repository);

  Stream<Map<String, QaidaAudioEntry>> call(String lessonId) =>
      _repository.watchLessonAudioManifest(lessonId);

  Future<Map<String, QaidaAudioEntry>> getOnce(String lessonId) =>
      _repository.getLessonAudioManifest(lessonId);
}
