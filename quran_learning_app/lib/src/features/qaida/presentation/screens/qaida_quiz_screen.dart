import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter/services.dart";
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

class QaidaQuizScreen extends StatelessWidget {
  final QaidaLesson lesson;
  final Map<String, QaidaAudioEntry> manifest;
  final List<QaidaItem>? focusItems;

  const QaidaQuizScreen({
    super.key,
    required this.lesson,
    required this.manifest,
    this.focusItems,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<QaidaQuizCubit>()
        ..startQuiz(
          lesson: lesson,
          manifest: manifest,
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
    final hasMakhrajQuiz = lesson.items.where((i) => i.makhraj != null).length >= 4;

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

        return Scaffold(
          appBar: AppBar(
            title: Text(
              "প্রশ্ন ${BanglaNumeralHelper.toBanglaDigits(state.currentIndex + 1)} / ${BanglaNumeralHelper.toBanglaDigits(state.questions.length)}",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: p.ink,
              ),
            ),
            centerTitle: true,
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: state.isAnswered
                    ? () => context.read<QaidaQuizCubit>().nextQuestion()
                    : null,
                child: Text(
                  state.currentIndex + 1 == state.questions.length
                      ? "ফলাফল দেখুন"
                      : "পরবর্তী প্রশ্ন",
                ),
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text("শ্রবণ কুইজ"),
                        selected: state.quizType == QaidaQuizType.listening,
                        onSelected: (selected) {
                          if (selected) {
                            context.read<QaidaQuizCubit>().startQuiz(
                                  lesson: lesson,
                                  manifest: manifest,
                                  type: QaidaQuizType.listening,
                                  focusItems: focusItems,
                                );
                          }
                        },
                      ),
                      const Gap(8),
                      ChoiceChip(
                        label: const Text("চাক্ষুষ কুইজ"),
                        selected: state.quizType == QaidaQuizType.visual,
                        onSelected: (selected) {
                          if (selected) {
                            context.read<QaidaQuizCubit>().startQuiz(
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
                          label: const Text("মাখরাজ কুইজ"),
                          selected: state.quizType == QaidaQuizType.makhraj,
                          onSelected: (selected) {
                            if (selected) {
                              context.read<QaidaQuizCubit>().startQuiz(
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
                const Gap(18),

                // Question Prompt Card
                MushafCard(
                  backgroundColor: p.emeraldSoft.withValues(alpha: 0.55),
                  accentColor: p.emerald,
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  child: Column(
                    children: [
                      Text(
                        currentQ.prompt,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                      if (state.quizType == QaidaQuizType.listening) ...[
                        const Gap(14),
                        FilledButton.icon(
                          onPressed: () =>
                              context.read<QaidaQuizCubit>().replayQuestionAudio(),
                          icon: Icon(
                            state.isPlayingAudio
                                ? FluentIcons.speaker_2_24_filled
                                : FluentIcons.speaker_2_24_regular,
                          ),
                          label: const Text("উচ্চারণ শুনুন"),
                        ),
                      ] else if (state.quizType == QaidaQuizType.makhraj) ...[
                        const Gap(10),
                        Text(
                          qaidaArabicText(currentQ.targetItem, scriptType),
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: qaidaArabicFontFamily(scriptType),
                            fontSize: 48,
                            color: p.emerald,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Gap(20),

                // Options
                Expanded(
                  child: currentQ.optionsShowMakhraj
                      ? ListView.separated(
                          itemCount: currentQ.options.length,
                          separatorBuilder: (_, __) => const Gap(10),
                          itemBuilder: (context, idx) => _QuizOptionTile(
                            option: currentQ.options[idx],
                            correctItemId: currentQ.correctItemId,
                            state: state,
                            scriptType: scriptType,
                            showMakhrajTitle: true,
                          ),
                        )
                      : GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.12,
                          children: currentQ.options.map((option) {
                            return _QuizOptionTile(
                              option: option,
                              correctItemId: currentQ.correctItemId,
                              state: state,
                              scriptType: scriptType,
                              showMakhrajTitle: false,
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuizOptionTile extends StatelessWidget {
  final QaidaItem option;
  final String correctItemId;
  final QaidaQuizState state;
  final String scriptType;
  final bool showMakhrajTitle;

  const _QuizOptionTile({
    required this.option,
    required this.correctItemId,
    required this.state,
    required this.scriptType,
    required this.showMakhrajTitle,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isSelected = state.selectedItemId == option.itemId;
    final isAnswered = state.isAnswered;
    final isCorrect = option.itemId == correctItemId;

    Color? bgColor;
    Color? accent;
    if (isAnswered) {
      if (isCorrect) {
        bgColor = p.success.withValues(alpha: 0.14);
        accent = p.success;
      } else if (isSelected) {
        bgColor = p.danger.withValues(alpha: 0.14);
        accent = p.danger;
      }
    }

    return MushafCard(
      isActive: isAnswered && (isCorrect || isSelected),
      accentColor: accent,
      backgroundColor: bgColor,
      padding: const EdgeInsets.all(12),
      onTap: isAnswered
          ? null
          : () {
              HapticFeedback.selectionClick();
              context.read<QaidaQuizCubit>().selectOption(option.itemId);
            },
      child: Stack(
        children: [
          Center(
            child: showMakhrajTitle
                ? Text(
                    option.makhraj?.titleBn ?? option.transliterationBn,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: p.ink,
                    ),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      qaidaArabicText(option, scriptType),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: qaidaArabicFontFamily(scriptType),
                        fontSize: 40,
                        height: scriptType == "indopak" ? 1.4 : 1.2,
                        color: p.ink,
                      ),
                    ),
                  ),
          ),
          if (isAnswered && (isCorrect || isSelected))
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: isCorrect ? p.success : p.danger,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCorrect ? Icons.check_rounded : Icons.close_rounded,
                  size: 14,
                  color: p.paper,
                ),
              ),
            ),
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
    final totalScore = state.questions.length * 10;

    return Scaffold(
      appBar: AppBar(title: const Text("কুইজ ফলাফল")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: MushafCard(
            padding: const EdgeInsets.all(24),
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
                const Gap(18),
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
                if (state.weakItemIds.isNotEmpty) ...[
                  const Gap(16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.goldSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "পুনরাবৃত্তি প্রয়োজন: ${BanglaNumeralHelper.toBanglaDigits(state.weakItemIds.length)}টি হরফ অনুশীলন ট্যাবে সংরক্ষিত হয়েছে।",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.gold,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
                const Gap(24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.read<QaidaQuizCubit>().startQuiz(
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
