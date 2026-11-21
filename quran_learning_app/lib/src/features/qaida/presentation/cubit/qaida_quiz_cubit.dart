import "dart:math";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/save_lesson_progress_usecase.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_state.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";

@injectable
class QaidaQuizCubit extends Cubit<QaidaQuizState> {
  final QaidaAudioEngine _audioEngine;
  final SaveLessonProgressUseCase _saveProgressUseCase;

  QaidaQuizCubit(this._audioEngine, this._saveProgressUseCase)
      : super(const QaidaQuizState());

  void startQuiz({
    required QaidaLesson lesson,
    required Map<String, QaidaAudioEntry> manifest,
    QaidaQuizType? type,
  }) {
    final hasAnyAudio = lesson.items.any((i) => manifest.containsKey(i.itemId));
    final effectiveType =
        type ?? (hasAnyAudio ? QaidaQuizType.listening : QaidaQuizType.visual);
    final questions = _generateQuestions(lesson, manifest, effectiveType);

    emit(
      state.copyWith(
        lesson: lesson,
        quizType: effectiveType,
        currentIndex: 0,
        questions: questions,
        score: 0,
        weakItemIds: [],
        isAnswered: false,
        selectedItemId: null,
        isCompleted: false,
        stars: 0,
      ),
    );

    // Play first question audio if listening quiz
    if (effectiveType == QaidaQuizType.listening && questions.isNotEmpty) {
      replayQuestionAudio();
    }
  }

  List<QaidaQuizQuestion> _generateQuestions(
    QaidaLesson lesson,
    Map<String, QaidaAudioEntry> manifest,
    QaidaQuizType type,
  ) {
    List<QaidaItem> eligibleItems = lesson.items;

    // For listening quiz, prioritize items that have audio
    if (type == QaidaQuizType.listening) {
      final withAudio =
          lesson.items.where((i) => manifest.containsKey(i.itemId)).toList();
      if (withAudio.isNotEmpty) {
        eligibleItems = withAudio;
      }
    }

    final shuffledTargets = List<QaidaItem>.from(eligibleItems)..shuffle();
    final questionCount = min(10, shuffledTargets.length);
    final selectedTargets = shuffledTargets.take(questionCount).toList();

    final List<QaidaQuizQuestion> result = [];

    for (final target in selectedTargets) {
      // 3 distractors
      final otherItems = lesson.items.where((i) => i.itemId != target.itemId).toList()
        ..shuffle();
      final distractors = otherItems.take(3).toList();

      final options = [target, ...distractors]..shuffle();

      final prompt = type == QaidaQuizType.listening
          ? "উচ্চারণটি শুনে সঠিক হরফ নির্বাচন করুন"
          : "নিচের হরফটি সঠিকভাবে শনাক্ত করুন: ${target.transliterationBn}";

      result.add(
        QaidaQuizQuestion(
          targetItem: target,
          prompt: prompt,
          audioUrl: manifest[target.itemId]?.url,
          options: options,
          correctItemId: target.itemId,
        ),
      );
    }

    return result;
  }

  Future<void> selectOption(String optionItemId) async {
    if (state.isAnswered || state.questions.isEmpty) return;

    final currentQuestion = state.questions[state.currentIndex];
    final bool isCorrect = optionItemId == currentQuestion.correctItemId;

    final int newScore = isCorrect ? state.score + 10 : state.score;
    final List<String> updatedWeak = List.from(state.weakItemIds);

    if (!isCorrect) {
      if (!updatedWeak.contains(currentQuestion.targetItem.itemId)) {
        updatedWeak.add(currentQuestion.targetItem.itemId);
      }
    }

    emit(
      state.copyWith(
        isAnswered: true,
        selectedItemId: optionItemId,
        score: newScore,
        weakItemIds: updatedWeak,
      ),
    );
  }

  Future<void> nextQuestion() async {
    final nextIdx = state.currentIndex + 1;

    if (nextIdx >= state.questions.length) {
      // Quiz Completed!
      final int totalPossible = state.questions.length * 10;
      final double ratio = totalPossible > 0 ? state.score / totalPossible : 0.0;
      final int stars = ratio >= 0.9 ? 3 : (ratio >= 0.6 ? 2 : 1);

      emit(
        state.copyWith(
          isCompleted: true,
          stars: stars,
          isAnswered: false,
          selectedItemId: null,
        ),
      );

      // Persist quiz performance
      if (state.lesson != null) {
        await _saveProgressUseCase.recordQuiz(
          lessonId: state.lesson!.lessonId,
          score: state.score,
          stars: stars,
          weakItems: state.weakItemIds,
        );
      }
    } else {
      emit(
        state.copyWith(
          currentIndex: nextIdx,
          isAnswered: false,
          selectedItemId: null,
        ),
      );

      if (state.quizType == QaidaQuizType.listening) {
        await replayQuestionAudio();
      }
    }
  }

  Future<void> replayQuestionAudio() async {
    if (state.questions.isEmpty || state.lesson == null) return;
    final q = state.questions[state.currentIndex];

    emit(state.copyWith(isPlayingAudio: true));
    await _audioEngine.playItem(
      lessonId: state.lesson!.lessonId,
      itemId: q.targetItem.itemId,
      audioUrl: q.audioUrl,
    );
    emit(state.copyWith(isPlayingAudio: false));
  }
}
