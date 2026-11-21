import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_state.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";

class QaidaQuizScreen extends StatelessWidget {
  final QaidaLesson lesson;
  final Map<String, QaidaAudioEntry> manifest;

  const QaidaQuizScreen({
    super.key,
    required this.lesson,
    required this.manifest,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<QaidaQuizCubit>()
        ..startQuiz(lesson: lesson, manifest: manifest),
      child: _QaidaQuizView(lesson: lesson, manifest: manifest),
    );
  }
}

class _QaidaQuizView extends StatelessWidget {
  final QaidaLesson lesson;
  final Map<String, QaidaAudioEntry> manifest;

  const _QaidaQuizView({
    required this.lesson,
    required this.manifest,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return BlocBuilder<QaidaQuizCubit, QaidaQuizState>(
      builder: (context, state) {
        if (state.questions.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text("অনুশীলন কুইজ")),
            body: const Center(child: Text("কুইজের জন্য পর্যাপ্ত হরফ পাওয়া যায়নি")),
          );
        }

        if (state.isCompleted) {
          return _buildCompletionView(context, state, primaryColor);
        }

        final currentQ = state.questions[state.currentIndex];
        final progress = (state.currentIndex + 1) / state.questions.length;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              "প্রশ্ন ${state.currentIndex + 1} / ${state.questions.length}",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: primaryColor.withValues(alpha: 0.15),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: FilledButton(
                onPressed: state.isAnswered
                    ? () => context.read<QaidaQuizCubit>().nextQuestion()
                    : null,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  state.currentIndex + 1 == state.questions.length
                      ? "ফলাফল দেখুন"
                      : "পরবর্তী প্রশ্ন",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Quiz Type Toggle Segment
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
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
                              );
                        }
                      },
                    ),
                  ],
                ),

                const Gap(24),

                // Question Prompt Area
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        currentQ.prompt,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (state.quizType == QaidaQuizType.listening) ...[
                        const Gap(16),
                        IconButton.filled(
                          onPressed: () =>
                              context.read<QaidaQuizCubit>().replayQuestionAudio(),
                          iconSize: 32,
                          icon: Icon(
                            state.isPlayingAudio
                                ? FluentIcons.speaker_2_24_filled
                                : FluentIcons.speaker_2_24_regular,
                          ),
                          tooltip: "পুনরায় শুনুন",
                        ),
                      ],
                    ],
                  ),
                ),

                const Gap(24),

                // 4 Options Grid (2x2)
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.15,
                    children: currentQ.options.map((option) {
                      return _buildOptionCard(
                        context,
                        option,
                        currentQ.correctItemId,
                        state,
                        primaryColor,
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

  Widget _buildOptionCard(
    BuildContext context,
    QaidaItem option,
    String correctItemId,
    QaidaQuizState state,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final isSelected = state.selectedItemId == option.itemId;
    final isAnswered = state.isAnswered;
    final isCorrect = option.itemId == correctItemId;

    Color bgColor = theme.cardColor;
    Color borderColor = theme.dividerColor.withValues(alpha: 0.2);

    if (isAnswered) {
      if (isCorrect) {
        bgColor = Colors.green.withValues(alpha: 0.15);
        borderColor = Colors.green;
      } else if (isSelected) {
        bgColor = Colors.red.withValues(alpha: 0.15);
        borderColor = Colors.red;
      }
    }

    return InkWell(
      onTap: isAnswered
          ? null
          : () => context.read<QaidaQuizCubit>().selectOption(option.itemId),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: isAnswered && (isCorrect || isSelected) ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    option.arabicIndopak,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: "IndopakNastaleeq",
                      fontSize: 40,
                    ),
                  ),
                ),
              ),
            ),
            if (isAnswered && (isCorrect || isSelected))
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isCorrect ? Colors.green : Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isCorrect ? Icons.check : Icons.close,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionView(
    BuildContext context,
    QaidaQuizState state,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("কুইজ ফলাফল")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Stars Display
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (index) => Icon(
                    index < state.stars
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 48,
                    color: Colors.amber,
                  )
                      .animate()
                      .scale(delay: (index * 200).ms, duration: 400.ms),
                ),
              ),

              const Gap(20),

              Text(
                state.stars == 3
                    ? "মাশাআল্লাহ! অসাধারণ দক্ষতা!"
                    : (state.stars == 2
                        ? "আলহামদুলিল্লাহ! ভালো করেছেন!"
                        : "ইনশাআল্লাহ! আরেকটু অনুশীলন করুন!"),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Gap(10),

              Text(
                "আপনার স্কোর: ${state.score} / ${state.questions.length * 10}",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),

              if (state.weakItemIds.isNotEmpty) ...[
                const Gap(20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    "পুনরায় অনুশীলন প্রয়োজন: ${state.weakItemIds.length}টি হরফে ভুল হয়েছে",
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],

              const Gap(32),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.read<QaidaQuizCubit>().startQuiz(
                            lesson: lesson,
                            manifest: manifest,
                            type: state.quizType,
                          ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("আবার চেষ্টা করুন"),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("অধ্যায়ে ফিরে যান"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
