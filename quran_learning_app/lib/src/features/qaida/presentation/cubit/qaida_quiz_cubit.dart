import "dart:math";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/save_lesson_progress_usecase.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_state.dart";

@injectable
class QaidaQuizCubit extends Cubit<QaidaQuizState> {
  final QaidaAudioEngine _audioEngine;
  final SaveLessonProgressUseCase _saveProgressUseCase;
  final QaidaProgressHiveDataSource _hiveDs;

  final Set<String> _correctItemIds = {};

  QaidaQuizCubit(
    this._audioEngine,
    this._saveProgressUseCase,
    this._hiveDs,
  ) : super(const QaidaQuizState());

  void startQuiz({
    required QaidaLesson lesson,
    required Map<String, QaidaAudioEntry> manifest,
    QaidaQuizType? type,
    List<QaidaItem>? focusItems,
  }) {
    _correctItemIds.clear();
    final pool =
        (focusItems != null && focusItems.length >= 2) ? focusItems : lesson.items;

    final hasAnyAudio = pool.any((i) => manifest.containsKey(i.itemId));
    final hasAnyMakhraj = pool.where((i) => i.makhraj != null).length >= 4;

    QaidaQuizType effectiveType =
        type ?? (hasAnyAudio ? QaidaQuizType.listening : QaidaQuizType.visual);
    if (effectiveType == QaidaQuizType.makhraj && !hasAnyMakhraj) {
      effectiveType = QaidaQuizType.visual;
    }

    final questions = _generateQuestions(lesson, pool, manifest, effectiveType);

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

    if (effectiveType == QaidaQuizType.listening && questions.isNotEmpty) {
      replayQuestionAudio();
    }
  }

  List<QaidaQuizQuestion> _generateQuestions(
    QaidaLesson lesson,
    List<QaidaItem> targetPool,
    Map<String, QaidaAudioEntry> manifest,
    QaidaQuizType type,
  ) {
    List<QaidaItem> eligibleItems = List<QaidaItem>.from(targetPool);

    if (type == QaidaQuizType.listening) {
      final withAudio =
          targetPool.where((i) => manifest.containsKey(i.itemId)).toList();
      if (withAudio.isNotEmpty) {
        eligibleItems = withAudio;
      }
    } else if (type == QaidaQuizType.makhraj) {
      eligibleItems = targetPool.where((i) => i.makhraj != null).toList();
    }

    final shuffledTargets = List<QaidaItem>.from(eligibleItems)..shuffle();
    final questionCount = min(10, shuffledTargets.length);
    final selectedTargets = shuffledTargets.take(questionCount).toList();

    final List<QaidaQuizQuestion> result = [];

    for (final target in selectedTargets) {
      final candidatePool = type == QaidaQuizType.makhraj
          ? lesson.items
              .where(
                (i) =>
                    i.itemId != target.itemId &&
                    i.makhraj != null &&
                    i.makhraj!.titleBn != target.makhraj!.titleBn,
              )
              .toList()
          : lesson.items.where((i) => i.itemId != target.itemId).toList();

      candidatePool.shuffle();

      final List<QaidaItem> distractors = [];
      if (type == QaidaQuizType.makhraj) {
        final seenTitles = <String>{target.makhraj!.titleBn};
        for (final c in candidatePool) {
          if (seenTitles.add(c.makhraj!.titleBn)) {
            distractors.add(c);
            if (distractors.length == 3) break;
          }
        }
      } else {
        distractors.addAll(candidatePool.take(3));
      }

      final options = [target, ...distractors]..shuffle();

      final prompt = switch (type) {
        QaidaQuizType.listening => "উচ্চারণটি শুনে সঠিক হরফ বা শব্দ নির্বাচন করুন",
        QaidaQuizType.visual =>
          "নিচের কোনটি '${target.transliterationBn}' উচ্চারণের সঠিক রূপ?",
        QaidaQuizType.makhraj =>
          "এই হরফটির সঠিক মাখরাজ (উচ্চারণের স্থান) কোনটি?",
      };

      result.add(
        QaidaQuizQuestion(
          targetItem: target,
          prompt: prompt,
          audioUrl: manifest[target.itemId]?.url,
          options: options,
          correctItemId: target.itemId,
          optionsShowMakhraj: type == QaidaQuizType.makhraj,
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

    if (isCorrect) {
      _correctItemIds.add(currentQuestion.targetItem.itemId);
    } else if (!updatedWeak.contains(currentQuestion.targetItem.itemId)) {
      updatedWeak.add(currentQuestion.targetItem.itemId);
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
      final int totalPossible = state.questions.length * 10;
      final double ratio =
          totalPossible > 0 ? state.score / totalPossible : 0.0;
      final int stars = ratio >= 0.9 ? 3 : (ratio >= 0.6 ? 2 : 1);

      emit(
        state.copyWith(
          isCompleted: true,
          stars: stars,
          isAnswered: false,
          selectedItemId: null,
        ),
      );

      if (state.lesson != null) {
        await _saveProgressUseCase.recordQuiz(
          lessonId: state.lesson!.lessonId,
          score: state.score,
          stars: stars,
          weakItems: state.weakItemIds,
          masteredItems: _correctItemIds.toList(),
        );
      }
      await _hiveDs.recordPracticeActivity(
        itemsIncrement: state.questions.length,
        completedQuiz: true,
      );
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
      trackId: state.lesson!.trackId,
      lessonId: state.lesson!.lessonId,
      itemId: q.targetItem.itemId,
      audioUrl: q.audioUrl,
    );
    if (!isClosed) emit(state.copyWith(isPlayingAudio: false));
  }
}
