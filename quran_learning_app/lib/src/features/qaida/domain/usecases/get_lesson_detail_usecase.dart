import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class GetLessonDetailUseCase {
  final IQaidaRepository _repository;

  GetLessonDetailUseCase(this._repository);

  Future<QaidaLesson> call({
    required String trackId,
    required String lessonFileName,
  }) {
    return _repository.getLessonDetail(
      trackId: trackId,
      lessonFileName: lessonFileName,
    );
  }
}
