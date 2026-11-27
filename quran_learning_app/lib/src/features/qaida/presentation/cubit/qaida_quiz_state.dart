import "package:freezed_annotation/freezed_annotation.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";

part 'qaida_quiz_state.freezed.dart';

enum QaidaQuizType { mixed, listening, visual, makhraj }

enum QaidaQuestionFormat {
  pickArabic,
  pickAudio,
  pickMeaningOrRule,
  trueFalse,
  assembleLetters,
  matchPairs,
}

class QaidaQuizQuestion {
  final QaidaItem targetItem;
  final QaidaQuestionFormat format;
  final String prompt;
  final String? audioUrl;
  final String? promptAudioItemId;
  final QaidaItem? promptAudioItem;
  final List<QaidaItem> options;
  final List<String> optionLabels;
  final String correctItemId;
  final bool optionsShowMakhraj;
  final bool isAudioPrompt;
  final String? trueFalseClaimText;
  final bool? trueFalseClaimIsTrue;
  final List<String> expectedSequence;
  final List<String> assemblyBank;
  final List<QaidaItem> matchRightItems;
  final List<QaidaItem> matchLeftItems;
  final bool matchUseAudio;
  final String? explanationBn;

  const QaidaQuizQuestion({
    required this.targetItem,
    this.format = QaidaQuestionFormat.pickArabic,
    required this.prompt,
    this.audioUrl,
    this.promptAudioItemId,
    this.promptAudioItem,
    required this.options,
    this.optionLabels = const [],
    required this.correctItemId,
    this.optionsShowMakhraj = false,
    this.isAudioPrompt = false,
    this.trueFalseClaimText,
    this.trueFalseClaimIsTrue,
    this.expectedSequence = const [],
    this.assemblyBank = const [],
    this.matchRightItems = const [],
    this.matchLeftItems = const [],
    this.matchUseAudio = false,
    this.explanationBn,
  });
}

@freezed
abstract class QaidaQuizState with _$QaidaQuizState {
  const factory QaidaQuizState({
    QaidaLesson? lesson,
    @Default(QaidaQuizType.mixed) QaidaQuizType quizType,
    @Default(0) int currentIndex,
    @Default([]) List<QaidaQuizQuestion> questions,
    @Default(0) int score,
    @Default([]) List<String> weakItemIds,
    @Default(false) bool isAnswered,
    String? selectedItemId,
    @Default(false) bool isCompleted,
    @Default(0) int stars,
    @Default(false) bool isPlayingAudio,
    @Default(false) bool lastAnswerCorrect,
    @Default(0) int currentStreak,
    @Default(0) int bestStreak,
    @Default([]) List<String> masteredThisSessionIds,
    @Default([]) List<int> assembledIndices,
    @Default([]) List<String> matchedPairIds,
    String? selectedMatchArabicId,
    String? selectedMatchLabelId,
    String? wrongMatchPairKey,
    @Default(0) int matchMistakeCount,
    @Default(false) bool isRetryRound,
    @Default(false) bool isSfxMuted,
    String? previewPlayingItemId,
  }) = _QaidaQuizState;
}
