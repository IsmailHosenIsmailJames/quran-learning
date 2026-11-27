import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class SaveLessonProgressUseCase {
  final IQaidaRepository _repository;

  SaveLessonProgressUseCase(this._repository);

  Future<void> markCompleted({
    required String lessonId,
    required String itemId,
  }) {
    return _repository.markItemCompleted(lessonId, itemId);
  }

  Future<void> recordQuiz({
    required String lessonId,
    required int score,
    required int stars,
    List<String>? weakItems,
    List<String>? masteredItems,
  }) {
    return _repository.recordQuizResult(
      lessonId: lessonId,
      score: score,
      stars: stars,
      weakItems: weakItems,
      masteredItems: masteredItems,
    );
  }

  Future<QaidaLessonProgress?> getProgress(String lessonId) =>
      _repository.getLessonProgress(lessonId);

  Future<Map<String, QaidaLessonProgress>> getAll() =>
      _repository.getAllProgress();
}
