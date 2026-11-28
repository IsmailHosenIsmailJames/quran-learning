import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/data/services/quiz_sound_effects_service.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/save_lesson_progress_usecase.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_state.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_quiz_generator.dart";

@injectable
class QaidaQuizCubit extends Cubit<QaidaQuizState> {
  final QaidaAudioEngine _audioEngine;
  final SaveLessonProgressUseCase _saveProgressUseCase;
  final QaidaProgressHiveDataSource _hiveDs;
  final QuizSoundEffectsService _sfxService;

  final Set<String> _correctItemIds = {};
  Map<String, QaidaAudioEntry> _manifest = const {};
  List<QaidaItem>? _focusItems;

  QaidaQuizCubit(
    this._audioEngine,
    this._saveProgressUseCase,
    this._hiveDs,
    this._sfxService,
  ) : super(const QaidaQuizState());

  Future<void> startQuiz({
    required QaidaLesson lesson,
    required Map<String, QaidaAudioEntry> manifest,
    QaidaQuizType? type,
    List<QaidaItem>? focusItems,
    bool isRetryRound = false,
  }) async {
    _correctItemIds.clear();
    _manifest = manifest;
    _focusItems = focusItems;

    final pool = (focusItems != null && focusItems.length >= 2)
        ? focusItems
        : (isRetryRound && focusItems != null && focusItems.isNotEmpty)
            ? focusItems
            : lesson.items;

    final hasAnyMakhraj =
        lesson.items.where((i) => i.makhraj != null).length >= 4;

    QaidaQuizType effectiveType = type ?? QaidaQuizType.mixed;
    if (effectiveType == QaidaQuizType.makhraj && !hasAnyMakhraj) {
      effectiveType = QaidaQuizType.mixed;
    }

    final savedProgress = await _hiveDs.getLessonProgress(lesson.lessonId);
    final isSfxMuted = await _sfxService.loadMuteState();
    if (isClosed) return;

    final questions = QaidaQuizGenerator.generateQuestions(
      lesson: lesson,
      targetPool: pool,
      manifest: manifest,
      type: effectiveType,
      priorWeakIds: savedProgress?.weakItemIds.toSet() ?? const {},
      priorMasteredIds: savedProgress?.completedItemIds.toSet() ?? const {},
      isRetryRound: isRetryRound,
      l10n: AppStrings.current,
    );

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
        lastAnswerCorrect: false,
        currentStreak: 0,
        bestStreak: 0,
        masteredThisSessionIds: [],
        assembledIndices: [],
        matchedPairIds: [],
        selectedMatchArabicId: null,
        selectedMatchLabelId: null,
        wrongMatchPairKey: null,
        matchMistakeCount: 0,
        isRetryRound: isRetryRound,
        isSfxMuted: isSfxMuted,
        previewPlayingItemId: null,
      ),
    );

    if (questions.isNotEmpty && questions.first.isAudioPrompt) {
      await replayQuestionAudio();
    }
  }

  Future<void> toggleSfxMute() async {
    final nextMuted = !state.isSfxMuted;
    await _sfxService.setMuted(nextMuted);
    if (!isClosed) {
      emit(state.copyWith(isSfxMuted: nextMuted));
      if (!nextMuted) {
        unawaited(_sfxService.playTap());
      }
    }
  }

  void selectOption(String optionItemId) {
    if (state.isAnswered || state.questions.isEmpty) return;

    final currentQuestion = state.questions[state.currentIndex];
    final isCorrect = optionItemId == currentQuestion.correctItemId;
    _applyOutcome(
      selectedKey: optionItemId,
      isCorrect: isCorrect,
      pointsAwarded: isCorrect ? 10 : 0,
      targetIds: [currentQuestion.targetItem.itemId],
    );
  }

  void selectTrueFalse(bool chosenValue) {
    if (state.isAnswered || state.questions.isEmpty) return;

    final currentQuestion = state.questions[state.currentIndex];
    final expected = currentQuestion.trueFalseClaimIsTrue ?? true;
    final isCorrect = chosenValue == expected;

    _applyOutcome(
      selectedKey: chosenValue ? "true" : "false",
      isCorrect: isCorrect,
      pointsAwarded: isCorrect ? 10 : 0,
      targetIds: [currentQuestion.targetItem.itemId],
    );
  }

  void toggleAssemblyTile(int bankIndex) {
    if (state.isAnswered || state.questions.isEmpty) return;
    final q = state.questions[state.currentIndex];
    final current = List<int>.from(state.assembledIndices);
    if (current.contains(bankIndex)) {
      current.remove(bankIndex);
      unawaited(_sfxService.playTap());
    } else if (current.length < q.expectedSequence.length) {
      current.add(bankIndex);
      unawaited(_sfxService.playTap());
    }
    emit(state.copyWith(assembledIndices: current));
  }

  void clearAssembly() {
    if (state.isAnswered) return;
    unawaited(_sfxService.playTap());
    emit(state.copyWith(assembledIndices: const []));
  }

  void submitAssembly() {
    if (state.isAnswered || state.questions.isEmpty) return;
    final q = state.questions[state.currentIndex];
    if (state.assembledIndices.length != q.expectedSequence.length) return;

    final built = [
      for (final idx in state.assembledIndices) q.assemblyBank[idx],
    ];
    bool isCorrect = built.length == q.expectedSequence.length;
    if (isCorrect) {
      for (int i = 0; i < built.length; i++) {
        if (built[i] != q.expectedSequence[i]) {
          isCorrect = false;
          break;
        }
      }
    }

    _applyOutcome(
      selectedKey: built.join(","),
      isCorrect: isCorrect,
      pointsAwarded: isCorrect ? 10 : 0,
      targetIds: [q.targetItem.itemId],
    );
  }

  void tapMatchArabic(String itemId) {
    if (state.isAnswered || state.matchedPairIds.contains(itemId)) return;
    final nextArabic =
        state.selectedMatchArabicId == itemId ? null : itemId;
    if (state.selectedMatchLabelId == null) {
      unawaited(_sfxService.playTap());
    }
    _resolveMatchSelection(
      arabicId: nextArabic,
      labelId: state.selectedMatchLabelId,
    );
  }

  void tapMatchLabel(String itemId) {
    if (state.isAnswered || state.matchedPairIds.contains(itemId)) return;
    final nextLabel =
        state.selectedMatchLabelId == itemId ? null : itemId;
    final q = state.questions[state.currentIndex];
    if (!q.matchUseAudio && state.selectedMatchArabicId == null) {
      unawaited(_sfxService.playTap());
    }
    _resolveMatchSelection(
      arabicId: state.selectedMatchArabicId,
      labelId: nextLabel,
    );
  }

  void _resolveMatchSelection({
    required String? arabicId,
    required String? labelId,
  }) {
    if (arabicId == null || labelId == null) {
      emit(
        state.copyWith(
          selectedMatchArabicId: arabicId,
          selectedMatchLabelId: labelId,
          wrongMatchPairKey: null,
        ),
      );
      return;
    }

    final q = state.questions[state.currentIndex];
    if (arabicId == labelId) {
      final updatedMatched = [...state.matchedPairIds, arabicId];
      if (updatedMatched.length >= q.matchRightItems.length) {
        final isPerfect = state.matchMistakeCount == 0;
        final isPass = state.matchMistakeCount <= 1;
        final points = isPerfect ? 10 : (isPass ? 5 : 0);

        final nextStreak = isPass ? state.currentStreak + 1 : 0;
        final bestStreak =
            nextStreak > state.bestStreak ? nextStreak : state.bestStreak;
        final mastered = List<String>.from(state.masteredThisSessionIds);
        final weak = List<String>.from(state.weakItemIds);

        if (isPerfect) {
          for (final item in q.matchRightItems) {
            _correctItemIds.add(item.itemId);
            if (!mastered.contains(item.itemId)) mastered.add(item.itemId);
          }
        } else if (!weak.contains(q.targetItem.itemId)) {
          weak.add(q.targetItem.itemId);
        }

        unawaited(isPass ? _sfxService.playCorrect() : _sfxService.playWrong());

        emit(
          state.copyWith(
            matchedPairIds: updatedMatched,
            selectedMatchArabicId: null,
            selectedMatchLabelId: null,
            wrongMatchPairKey: null,
            isAnswered: true,
            lastAnswerCorrect: isPass,
            score: state.score + points,
            currentStreak: nextStreak,
            bestStreak: bestStreak,
            masteredThisSessionIds: mastered,
            weakItemIds: weak,
          ),
        );
      } else {
        unawaited(_sfxService.playTap());
        emit(
          state.copyWith(
            matchedPairIds: updatedMatched,
            selectedMatchArabicId: null,
            selectedMatchLabelId: null,
            wrongMatchPairKey: null,
          ),
        );
      }
    } else {
      unawaited(_sfxService.playWrong());
      emit(
        state.copyWith(
          selectedMatchArabicId: null,
          selectedMatchLabelId: null,
          wrongMatchPairKey: "$arabicId::$labelId",
          matchMistakeCount: state.matchMistakeCount + 1,
        ),
      );
    }
  }

  void _applyOutcome({
    required String selectedKey,
    required bool isCorrect,
    required int pointsAwarded,
    required List<String> targetIds,
  }) {
    unawaited(isCorrect ? _sfxService.playCorrect() : _sfxService.playWrong());

    final newScore = state.score + pointsAwarded;
    final newStreak = isCorrect ? state.currentStreak + 1 : 0;
    final newBestStreak =
        newStreak > state.bestStreak ? newStreak : state.bestStreak;

    final updatedWeak = List<String>.from(state.weakItemIds);
    final updatedMastered = List<String>.from(state.masteredThisSessionIds);

    for (final id in targetIds) {
      if (isCorrect) {
        _correctItemIds.add(id);
        if (!updatedMastered.contains(id)) {
          updatedMastered.add(id);
        }
      } else if (!updatedWeak.contains(id)) {
        updatedWeak.add(id);
      }
    }

    final answeredIndex = state.currentIndex;
    final q = state.questions[answeredIndex];

    emit(
      state.copyWith(
        isAnswered: true,
        selectedItemId: selectedKey,
        score: newScore,
        weakItemIds: updatedWeak,
        masteredThisSessionIds: updatedMastered,
        lastAnswerCorrect: isCorrect,
        currentStreak: newStreak,
        bestStreak: newBestStreak,
      ),
    );

    if (!q.isAudioPrompt &&
        q.format != QaidaQuestionFormat.matchPairs &&
        _manifest.containsKey(q.targetItem.itemId)) {
      Future<void>.delayed(const Duration(milliseconds: 220), () {
        if (!isClosed &&
            state.currentIndex == answeredIndex &&
            state.isAnswered &&
            !state.isCompleted) {
          playItemAudio(q.targetItem);
        }
      });
    }
  }

  Future<void> startMistakeRetryRound() async {
    final lesson = state.lesson;
    if (lesson == null || state.weakItemIds.isEmpty) return;

    final weakSet = state.weakItemIds.toSet();
    final missedItems =
        lesson.items.where((i) => weakSet.contains(i.itemId)).toList();
    if (missedItems.isEmpty) return;

    await startQuiz(
      lesson: lesson,
      manifest: _manifest,
      type: QaidaQuizType.mixed,
      focusItems: missedItems,
      isRetryRound: true,
    );
  }

  Future<void> nextQuestion() async {
    final nextIdx = state.currentIndex + 1;

    if (nextIdx >= state.questions.length) {
      final int totalPossible = state.questions.length * 10;
      final double ratio =
          totalPossible > 0 ? state.score / totalPossible : 0.0;
      final int stars = ratio >= 0.9 ? 3 : (ratio >= 0.6 ? 2 : 1);

      unawaited(_sfxService.playComplete());

      emit(
        state.copyWith(
          isCompleted: true,
          stars: stars,
          isAnswered: false,
          selectedItemId: null,
          assembledIndices: const [],
          matchedPairIds: const [],
          selectedMatchArabicId: null,
          selectedMatchLabelId: null,
          wrongMatchPairKey: null,
          matchMistakeCount: 0,
          previewPlayingItemId: null,
        ),
      );

      if (state.lesson != null) {
        await _saveProgressUseCase.recordQuiz(
          lessonId: state.lesson!.lessonId,
          score: state.score,
          stars: stars,
          weakItems: state.isRetryRound ? null : state.weakItemIds,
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
          lastAnswerCorrect: false,
          assembledIndices: const [],
          matchedPairIds: const [],
          selectedMatchArabicId: null,
          selectedMatchLabelId: null,
          wrongMatchPairKey: null,
          matchMistakeCount: 0,
          previewPlayingItemId: null,
        ),
      );

      if (state.questions[nextIdx].isAudioPrompt) {
        await replayQuestionAudio();
      }
    }
  }

  Future<void> replayQuestionAudio({double? temporarySpeed}) async {
    if (state.questions.isEmpty || state.lesson == null) return;
    final q = state.questions[state.currentIndex];
    final targetToPlay = q.promptAudioItem ?? q.targetItem;
    await playItemAudio(
      targetToPlay,
      audioUrl: q.audioUrl ?? _manifest[targetToPlay.itemId]?.url,
      temporarySpeed: temporarySpeed,
    );
  }

  Future<void> previewOptionAudio(
    QaidaItem item, {
    double? temporarySpeed,
  }) async {
    if (state.lesson == null) return;
    emit(state.copyWith(previewPlayingItemId: item.itemId));
    await _audioEngine.playItem(
      trackId: state.lesson!.trackId,
      lessonId: state.lesson!.lessonId,
      itemId: item.itemId,
      audioUrl: _manifest[item.itemId]?.url,
      temporarySpeed: temporarySpeed,
    );
    if (!isClosed && state.previewPlayingItemId == item.itemId) {
      emit(state.copyWith(previewPlayingItemId: null));
    }
  }

  Future<void> playItemAudio(
    QaidaItem item, {
    String? audioUrl,
    double? temporarySpeed,
  }) async {
    if (state.lesson == null) return;
    emit(state.copyWith(isPlayingAudio: true));
    await _audioEngine.playItem(
      trackId: state.lesson!.trackId,
      lessonId: state.lesson!.lessonId,
      itemId: item.itemId,
      audioUrl: audioUrl ?? _manifest[item.itemId]?.url,
      temporarySpeed: temporarySpeed,
    );
    if (!isClosed) emit(state.copyWith(isPlayingAudio: false));
  }

  List<QaidaItem>? get activeFocusItems => _focusItems;
}
