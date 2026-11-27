import "package:freezed_annotation/freezed_annotation.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";

part 'qaida_quiz_state.freezed.dart';

enum QaidaQuizType { listening, visual, makhraj }

class QaidaQuizQuestion {
  final QaidaItem targetItem;
  final String prompt;
  final String? audioUrl;
  final List<QaidaItem> options;
  final String correctItemId;
  final bool optionsShowMakhraj;

  const QaidaQuizQuestion({
    required this.targetItem,
    required this.prompt,
    this.audioUrl,
    required this.options,
    required this.correctItemId,
    this.optionsShowMakhraj = false,
  });
}

@freezed
abstract class QaidaQuizState with _$QaidaQuizState {
  const factory QaidaQuizState({
    QaidaLesson? lesson,
    @Default(QaidaQuizType.listening) QaidaQuizType quizType,
    @Default(0) int currentIndex,
    @Default([]) List<QaidaQuizQuestion> questions,
    @Default(0) int score,
    @Default([]) List<String> weakItemIds,
    @Default(false) bool isAnswered,
    String? selectedItemId,
    @Default(false) bool isCompleted,
    @Default(0) int stars,
    @Default(false) bool isPlayingAudio,
  }) = _QaidaQuizState;
}
