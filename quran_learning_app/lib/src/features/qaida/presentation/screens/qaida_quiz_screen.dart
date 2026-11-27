import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_state.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/quiz/qaida_quiz_question_bodies.dart";

class QaidaQuizScreen extends StatelessWidget {
  final QaidaLesson lesson;
  final Map<String, QaidaAudioEntry> manifest;
  final List<QaidaItem>? focusItems;
  final QaidaQuizType? initialType;

  const QaidaQuizScreen({
    super.key,
    required this.lesson,
    required this.manifest,
    this.focusItems,
    this.initialType,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<QaidaQuizCubit>()
        ..startQuiz(
          lesson: lesson,
          manifest: manifest,
          type: initialType,
          focusItems: focusItems,
        ),
      child: _QaidaQuizView(
        lesson: lesson,
        manifest: manifest,
        focusItems: focusItems,
      ),
    );
  }
}

class _QaidaQuizView extends StatelessWidget {
  final QaidaLesson lesson;
  final Map<String, QaidaAudioEntry> manifest;
  final List<QaidaItem>? focusItems;

  const _QaidaQuizView({
    required this.lesson,
    required this.manifest,
    this.focusItems,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scriptType = context.watch<AppPreferencesCubit>().state.scriptType;
    final hasMakhrajQuiz =
        lesson.items.where((i) => i.makhraj != null).length >= 4;
    final hasAudio = lesson.items.any((i) => manifest.containsKey(i.itemId));

    return BlocBuilder<QaidaQuizCubit, QaidaQuizState>(
      builder: (context, state) {
        if (state.questions.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text("অনুশীলন কুইজ")),
            body: Center(
              child: Text(
                "কুইজের জন্য পর্যাপ্ত হরফ পাওয়া যায়নি",
                style: TextStyle(color: p.mutedInk),
              ),
            ),
          );
        }

        if (state.isCompleted) {
          return _CompletionView(
            lesson: lesson,
            manifest: manifest,
            focusItems: focusItems,
            state: state,
          );
        }

        final currentQ = state.questions[state.currentIndex];
        final progress = (state.currentIndex + 1) / state.questions.length;
        final cubit = context.read<QaidaQuizCubit>();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              "${state.isRetryRound ? 'ভুল সংশোধন' : 'প্রশ্ন'} ${BanglaNumeralHelper.toBanglaDigits(state.currentIndex + 1)} / ${BanglaNumeralHelper.toBanglaDigits(state.questions.length)}",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: p.ink,
              ),
            ),
            centerTitle: true,
            actions: [
              if (state.currentStreak >= 2)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: p.goldSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.gold.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          FluentIcons.fire_16_filled,
                          size: 14,
                          color: p.gold,
                        ),
                        const Gap(4),
                        Text(
                          "${BanglaNumeralHelper.toBanglaDigits(state.currentStreak)}x",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: p.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              IconButton(
                onPressed: cubit.toggleSfxMute,
                icon: Icon(
                  state.isSfxMuted
                      ? FluentIcons.speaker_mute_24_regular
                      : FluentIcons.speaker_2_24_regular,
                  color: state.isSfxMuted ? p.mutedInk : p.emerald,
                ),
                tooltip: state.isSfxMuted
                    ? "কুইজ সাউন্ড চালু করুন"
                    : "কুইজ সাউন্ড বন্ধ করুন",
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: p.recessed,
                valueColor: AlwaysStoppedAnimation<Color>(p.emerald),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: ResponsiveCenter(
              maxWidth: 680,
              heightFactor: 1.0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: state.isAnswered ? cubit.nextQuestion : null,
                    child: Text(
                      state.currentIndex + 1 == state.questions.length
                          ? "ফলাফল দেখুন"
                          : "পরবর্তী প্রশ্ন",
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: ResponsiveCenter(
            maxWidth: 680,
            child: Column(
              children: [
              if (!state.isRetryRound)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text("মিশ্র কুইজ"),
                        selected: state.quizType == QaidaQuizType.mixed,
                        visualDensity: VisualDensity.compact,
                        onSelected: (selected) {
                          if (selected) {
                            cubit.startQuiz(
                              lesson: lesson,
                              manifest: manifest,
                              type: QaidaQuizType.mixed,
                              focusItems: focusItems,
                            );
                          }
                        },
                      ),
                      if (hasAudio) ...[
                        const Gap(8),
                        ChoiceChip(
                          label: const Text("শ্রবণ"),
                          selected: state.quizType == QaidaQuizType.listening,
                          visualDensity: VisualDensity.compact,
                          onSelected: (selected) {
                            if (selected) {
                              cubit.startQuiz(
                                lesson: lesson,
                                manifest: manifest,
                                type: QaidaQuizType.listening,
                                focusItems: focusItems,
                              );
                            }
                          },
                        ),
                      ],
                      const Gap(8),
                      ChoiceChip(
                        label: const Text("চাক্ষুষ"),
                        selected: state.quizType == QaidaQuizType.visual,
                        visualDensity: VisualDensity.compact,
                        onSelected: (selected) {
                          if (selected) {
                            cubit.startQuiz(
                              lesson: lesson,
                              manifest: manifest,
                              type: QaidaQuizType.visual,
                              focusItems: focusItems,
                            );
                          }
                        },
                      ),
                      if (hasMakhrajQuiz) ...[
                        const Gap(8),
                        ChoiceChip(
                          label: const Text("মাখরাজ"),
                          selected: state.quizType == QaidaQuizType.makhraj,
                          visualDensity: VisualDensity.compact,
                          onSelected: (selected) {
                            if (selected) {
                              cubit.startQuiz(
                                lesson: lesson,
                                manifest: manifest,
                                type: QaidaQuizType.makhraj,
                                focusItems: focusItems,
                              );
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _QuestionPromptCard(
                        question: currentQ,
                        state: state,
                        manifest: manifest,
                        scriptType: scriptType,
                      ),
                      const Gap(16),
                      _buildQuestionBody(currentQ, state, scriptType),
                      if (state.isAnswered) ...[
                        const Gap(16),
                        _MicroUstadFeedbackCard(
                          question: currentQ,
                          state: state,
                          manifest: manifest,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuestionBody(
    QaidaQuizQuestion currentQ,
    QaidaQuizState state,
    String scriptType,
  ) {
    switch (currentQ.format) {
      case QaidaQuestionFormat.pickArabic:
        return QuizAdaptiveArabicOptions(
          question: currentQ,
          state: state,
          scriptType: scriptType,
        );
      case QaidaQuestionFormat.pickAudio:
        return QuizAudioOptionsBody(
          question: currentQ,
          state: state,
          scriptType: scriptType,
        );
      case QaidaQuestionFormat.pickMeaningOrRule:
        return QuizLabelOptionsList(
          question: currentQ,
          state: state,
        );
      case QaidaQuestionFormat.trueFalse:
        return QuizTrueFalseBody(
          question: currentQ,
          state: state,
        );
      case QaidaQuestionFormat.assembleLetters:
        return QuizAssembleLettersBody(
          question: currentQ,
          state: state,
          scriptType: scriptType,
        );
      case QaidaQuestionFormat.matchPairs:
        return QuizMatchPairsBody(
          question: currentQ,
          state: state,
          scriptType: scriptType,
        );
    }
  }
}

class _QuestionPromptCard extends StatelessWidget {
  final QaidaQuizQuestion question;
  final QaidaQuizState state;
  final Map<String, QaidaAudioEntry> manifest;
  final String scriptType;

  const _QuestionPromptCard({
    required this.question,
    required this.state,
    required this.manifest,
    required this.scriptType,
  });

  String _formatBadgeLabel() {
    switch (question.format) {
      case QaidaQuestionFormat.pickArabic:
        return question.isAudioPrompt ? "শ্রবণ যাচাই" : "চাক্ষুষ যাচাই";
      case QaidaQuestionFormat.pickAudio:
        return "কণ্ঠ বাছাই";
      case QaidaQuestionFormat.pickMeaningOrRule:
        return question.optionsShowMakhraj ? "মাখরাজ যাচাই" : "তাজবীদ ও উচ্চারণ";
      case QaidaQuestionFormat.trueFalse:
        return question.isAudioPrompt ? "কণ্ঠ বনাম হরফ" : "সঠিক না ভুল";
      case QaidaQuestionFormat.assembleLetters:
        return "মুরাক্কাব গঠন";
      case QaidaQuestionFormat.matchPairs:
        return question.matchUseAudio ? "অডিও জোড়া মেলানো" : "জোড়া মেলানো";
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cubit = context.read<QaidaQuizCubit>();
    final showArabicInPrompt =
        question.format == QaidaQuestionFormat.pickAudio ||
            question.format == QaidaQuestionFormat.pickMeaningOrRule ||
            question.format == QaidaQuestionFormat.trueFalse ||
            question.format == QaidaQuestionFormat.assembleLetters;
    final targetHasAudio = manifest.containsKey(question.targetItem.itemId);

    return MushafCard(
      backgroundColor: p.emeraldSoft.withValues(alpha: 0.55),
      accentColor: p.emerald,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: p.paper.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.emerald.withValues(alpha: 0.2)),
            ),
            child: Text(
              _formatBadgeLabel(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: p.emerald,
              ),
            ),
          ),
          const Gap(10),
          Text(
            question.prompt,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: p.ink,
              height: 1.4,
            ),
          ),
          if (showArabicInPrompt) ...[
            const Gap(10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      qaidaArabicText(question.targetItem, scriptType),
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: qaidaArabicFontFamily(scriptType),
                        fontSize: 42,
                        color: p.emerald,
                        height: scriptType == "indopak" ? 1.45 : 1.25,
                      ),
                    ),
                  ),
                ),
                if (targetHasAudio &&
                    !question.isAudioPrompt &&
                    question.format != QaidaQuestionFormat.pickAudio) ...[
                  const Gap(8),
                  IconButton(
                    onPressed: () => cubit.replayQuestionAudio(),
                    icon: Icon(
                      FluentIcons.speaker_2_24_regular,
                      color: p.emerald,
                    ),
                    tooltip: "উচ্চারণ শুনুন",
                  ),
                ],
              ],
            ),
          ],
          if (question.isAudioPrompt) ...[
            const Gap(14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: () => cubit.replayQuestionAudio(),
                  icon: Icon(
                    state.isPlayingAudio
                        ? FluentIcons.speaker_2_24_filled
                        : FluentIcons.speaker_2_24_regular,
                  ),
                  label: const Text("উচ্চারণ শুনুন"),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      cubit.replayQuestionAudio(temporarySpeed: 0.7),
                  icon: const Icon(FluentIcons.gauge_20_regular, size: 18),
                  label: const Text("০.৭x ধীরে"),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MicroUstadFeedbackCard extends StatelessWidget {
  final QaidaQuizQuestion question;
  final QaidaQuizState state;
  final Map<String, QaidaAudioEntry> manifest;

  const _MicroUstadFeedbackCard({
    required this.question,
    required this.state,
    required this.manifest,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cubit = context.read<QaidaQuizCubit>();
    final isCorrect = state.lastAnswerCorrect;
    final cardColor = isCorrect
        ? p.success.withValues(alpha: 0.1)
        : p.danger.withValues(alpha: 0.08);
    final accent = isCorrect ? p.success : p.danger;

    QaidaItem? wrongOption;
    if (!isCorrect &&
        question.format == QaidaQuestionFormat.trueFalse &&
        question.promptAudioItem != null &&
        question.promptAudioItem!.itemId != question.targetItem.itemId) {
      wrongOption = question.promptAudioItem;
    } else if (!isCorrect &&
        (question.format == QaidaQuestionFormat.pickArabic ||
            question.format == QaidaQuestionFormat.pickAudio ||
            question.format == QaidaQuestionFormat.pickMeaningOrRule) &&
        state.selectedItemId != null) {
      for (final opt in question.options) {
        if (opt.itemId == state.selectedItemId &&
            opt.itemId != question.targetItem.itemId) {
          wrongOption = opt;
          break;
        }
      }
    }

    final targetHasAudio = manifest.containsKey(question.targetItem.itemId);
    final wrongHasAudio =
        wrongOption != null && manifest.containsKey(wrongOption.itemId);
    final isTrueFalseAudioMismatch =
        question.format == QaidaQuestionFormat.trueFalse &&
            question.isAudioPrompt;

    return MushafCard(
      backgroundColor: cardColor,
      accentColor: accent,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect
                    ? FluentIcons.checkmark_circle_24_filled
                    : FluentIcons.lightbulb_20_filled,
                size: 20,
                color: accent,
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  isCorrect ? "মাশাআল্লাহ! সঠিক উত্তর" : "আরেকটু খেয়াল করুন",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          if (question.explanationBn != null &&
              question.explanationBn!.isNotEmpty) ...[
            const Gap(8),
            Text(
              question.explanationBn!,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 12.5,
                color: p.ink,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if ((wrongHasAudio || (!isCorrect && targetHasAudio)) &&
              question.format != QaidaQuestionFormat.matchPairs) ...[
            const Gap(10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (wrongHasAudio)
                  OutlinedButton.icon(
                    onPressed: () => cubit.playItemAudio(wrongOption!),
                    icon: const Icon(FluentIcons.speaker_2_16_regular, size: 16),
                    label: Text(
                      isTrueFalseAudioMismatch
                          ? "শোনা কণ্ঠ শুনুন"
                          : "আপনার উত্তর শুনুন",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                if (targetHasAudio)
                  FilledButton.tonalIcon(
                    onPressed: () => cubit.playItemAudio(question.targetItem),
                    icon: const Icon(FluentIcons.speaker_2_16_filled, size: 16),
                    label: Text(
                      isTrueFalseAudioMismatch
                          ? "সঠিক কণ্ঠ শুনুন"
                          : "সঠিক উত্তর শুনুন",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CompletionView extends StatelessWidget {
  final QaidaLesson lesson;
  final Map<String, QaidaAudioEntry> manifest;
  final List<QaidaItem>? focusItems;
  final QaidaQuizState state;

  const _CompletionView({
    required this.lesson,
    required this.manifest,
    this.focusItems,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cubit = context.read<QaidaQuizCubit>();
    final scriptType = context.watch<AppPreferencesCubit>().state.scriptType;
    final totalScore = state.questions.length * 10;
    final weakSet = state.weakItemIds.toSet();
    final missedItems =
        lesson.items.where((i) => weakSet.contains(i.itemId)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("কুইজ ফলাফল")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: MushafCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (index) => Icon(
                      index < state.stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 46,
                      color: index < state.stars ? p.gold : p.border,
                    ).animate().scale(delay: (index * 160).ms, duration: 350.ms),
                  ),
                ),
                const Gap(16),
                Text(
                  state.stars == 3
                      ? "মাশাআল্লাহ! অসাধারণ দক্ষতা!"
                      : (state.stars == 2
                          ? "আলহামদুলিল্লাহ! খুব ভালো হয়েছে!"
                          : "ইনশাআল্লাহ! আরেকটু অনুশীলন করুন!"),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: p.ink,
                  ),
                ),
                const Gap(8),
                Text(
                  "স্কোর: ${BanglaNumeralHelper.toBanglaDigits(state.score)} / ${BanglaNumeralHelper.toBanglaDigits(totalScore)}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.emerald,
                  ),
                ),
                if (state.bestStreak >= 2 ||
                    state.masteredThisSessionIds.isNotEmpty) ...[
                  const Gap(12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      if (state.masteredThisSessionIds.isNotEmpty)
                        TajweedRulePill(
                          label:
                              "নতুন আয়ত্ত: ${BanglaNumeralHelper.toBanglaDigits(state.masteredThisSessionIds.length)}টি",
                          color: p.emerald,
                        ),
                      if (state.bestStreak >= 2)
                        TajweedRulePill(
                          label:
                              "সেরা ধারা: ${BanglaNumeralHelper.toBanglaDigits(state.bestStreak)}x",
                          color: p.gold,
                        ),
                    ],
                  ),
                ],
                if (missedItems.isNotEmpty) ...[
                  const Gap(16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.goldSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "আরও চর্চা প্রয়োজন (${BanglaNumeralHelper.toBanglaDigits(missedItems.length)}টি):",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: p.gold,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                        const Gap(8),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            alignment: WrapAlignment.center,
                            children: missedItems.map((m) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: p.paper,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: p.gold.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Text(
                                  qaidaArabicText(m, scriptType),
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily:
                                        qaidaArabicFontFamily(scriptType),
                                    fontSize: 18,
                                    color: p.ink,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: cubit.startMistakeRetryRound,
                      icon: const Icon(FluentIcons.arrow_repeat_all_24_filled),
                      label: Text(
                        "শুধু ভুলগুলো আবার দিন (${BanglaNumeralHelper.toBanglaDigits(missedItems.length)}টি)",
                      ),
                    ),
                  ),
                ],
                const Gap(16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => cubit.startQuiz(
                          lesson: lesson,
                          manifest: manifest,
                          type: state.quizType,
                          focusItems: focusItems,
                        ),
                        child: const Text("আবার দিন"),
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text("অধ্যায়ে ফিরুন"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
