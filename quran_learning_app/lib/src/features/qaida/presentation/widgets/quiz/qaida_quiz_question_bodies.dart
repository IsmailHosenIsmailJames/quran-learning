import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_state.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_adaptive_grid.dart";

/// Automatically switches between a 2x2 grid (when all 4 Arabic options fit
/// comfortably side by side) and 4 full-width answer strips when any option is wide.
class QuizAdaptiveArabicOptions extends StatelessWidget {
  final QaidaQuizQuestion question;
  final QaidaQuizState state;
  final String scriptType;

  const QuizAdaptiveArabicOptions({
    super.key,
    required this.question,
    required this.state,
    required this.scriptType,
  });

  @override
  Widget build(BuildContext context) {
    final arabicFont = qaidaArabicFontFamily(scriptType);
    final textScaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final arabicStyle = TextStyle(
          fontFamily: arabicFont,
          fontSize: 28,
          height: scriptType == "indopak" ? 1.45 : 1.25,
        );

        final needsFullWidth = question.options.any((opt) {
          final span = QaidaAdaptiveLayoutEngine.resolveRequiredSpan(
            availableWidth: constraints.maxWidth,
            maxCols: 2,
            crossAxisSpacing: 12,
            tileHorizontalPadding: 28,
            arabicText: qaidaArabicText(opt, scriptType),
            arabicStyle: arabicStyle,
            textScaler: textScaler,
          );
          return span >= 2;
        });

        if (needsFullWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < question.options.length; i++) ...[
                if (i > 0) const Gap(10),
                _ArabicOptionCard(
                  index: i,
                  option: question.options[i],
                  correctItemId: question.correctItemId,
                  state: state,
                  scriptType: scriptType,
                  isFullWidth: true,
                ),
              ],
            ],
          );
        }

        final rows = <List<({int index, QaidaItem item})>>[];
        for (int i = 0; i < question.options.length; i += 2) {
          rows.add([
            (index: i, item: question.options[i]),
            if (i + 1 < question.options.length)
              (index: i + 1, item: question.options[i + 1]),
          ]);
        }

        return Column(
          children: [
            for (int r = 0; r < rows.length; r++) ...[
              if (r > 0) const Gap(12),
              Directionality(
                textDirection: TextDirection.rtl,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _ArabicOptionCard(
                          index: rows[r][0].index,
                          option: rows[r][0].item,
                          correctItemId: question.correctItemId,
                          state: state,
                          scriptType: scriptType,
                          isFullWidth: false,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (rows[r].length > 1)
                        Expanded(
                          child: _ArabicOptionCard(
                            index: rows[r][1].index,
                            option: rows[r][1].item,
                            correctItemId: question.correctItemId,
                            state: state,
                            scriptType: scriptType,
                            isFullWidth: false,
                          ),
                        )
                      else
                        const Spacer(),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ArabicOptionCard extends StatelessWidget {
  final int index;
  final QaidaItem option;
  final String correctItemId;
  final QaidaQuizState state;
  final String scriptType;
  final bool isFullWidth;

  const _ArabicOptionCard({
    required this.index,
    required this.option,
    required this.correctItemId,
    required this.state,
    required this.scriptType,
    required this.isFullWidth,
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

    final arabicWidget = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        qaidaArabicText(option, scriptType),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: qaidaArabicFontFamily(scriptType),
          fontSize: isFullWidth ? 30 : 38,
          height: scriptType == "indopak" ? 1.45 : 1.25,
          color: p.ink,
        ),
      ),
    );

    return MushafCard(
      isActive: isAnswered && (isCorrect || isSelected),
      accentColor: accent,
      backgroundColor: bgColor,
      padding: isFullWidth
          ? const EdgeInsets.symmetric(horizontal: 14, vertical: 14)
          : const EdgeInsets.fromLTRB(12, 18, 12, 18),
      onTap: isAnswered
          ? null
          : () {
              HapticFeedback.selectionClick();
              context.read<QaidaQuizCubit>().selectOption(option.itemId);
            },
      child: isFullWidth
          ? Row(
              children: [
                _IndexBadge(
                  index: index,
                  isAnswered: isAnswered,
                  isCorrect: isCorrect,
                  isSelected: isSelected,
                ),
                const Gap(12),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: arabicWidget,
                  ),
                ),
              ],
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 84),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isAnswered && isCorrect
                            ? p.success
                            : (isAnswered && isSelected
                                ? p.danger
                                : p.recessed),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        context.l10n.digits(index + 1),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isAnswered && (isCorrect || isSelected)
                              ? p.paper
                              : p.mutedInk,
                        ),
                      ),
                    ),
                  ),
                  Center(child: arabicWidget),
                  if (isAnswered && (isCorrect || isSelected))
                    Positioned(
                      top: 0,
                      right: 0,
                      child: _AnswerStatusCircle(isCorrect: isCorrect),
                    ),
                ],
              ),
            ),
    );
  }
}

/// Full-width LTR Bangla card options for Makhraj, Tajweed rule, and reverse quizzes.
class QuizLabelOptionsList extends StatelessWidget {
  final QaidaQuizQuestion question;
  final QaidaQuizState state;

  const QuizLabelOptionsList({
    super.key,
    required this.question,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int idx = 0; idx < question.options.length; idx++) ...[
          if (idx > 0) const Gap(10),
          Builder(
            builder: (context) {
              final option = question.options[idx];
              final l10n = context.l10n;
              final label = idx < question.optionLabels.length
                  ? question.optionLabels[idx]
                  : (option.makhraj?.localizedTitle(l10n) ??
                      option.localizedTransliteration(l10n));
              final isSelected = state.selectedItemId == option.itemId;
              final isAnswered = state.isAnswered;
              final isCorrect = option.itemId == question.correctItemId;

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                onTap: isAnswered
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        context
                            .read<QaidaQuizCubit>()
                            .selectOption(option.itemId);
                      },
                child: Row(
                  children: [
                    _IndexBadge(
                      index: idx,
                      isAnswered: isAnswered,
                      isCorrect: isCorrect,
                      isSelected: isSelected,
                    ),
                    const Gap(12),
                    Expanded(
                      child: Text(
                        label,
                        textDirection: TextDirection.ltr,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: p.ink,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Interactive True/False claim verification card.
class QuizTrueFalseBody extends StatelessWidget {
  final QaidaQuizQuestion question;
  final QaidaQuizState state;

  const QuizTrueFalseBody({
    super.key,
    required this.question,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isAnswered = state.isAnswered;
    final expected = question.trueFalseClaimIsTrue ?? true;

    Widget buildChoiceButton({required bool value, required String label}) {
      final isSelected = state.selectedItemId == (value ? "true" : "false");
      final isCorrectChoice = expected == value;
      Color? bgColor;
      Color? accent;
      if (isAnswered) {
        if (isCorrectChoice) {
          bgColor = p.success.withValues(alpha: 0.14);
          accent = p.success;
        } else if (isSelected) {
          bgColor = p.danger.withValues(alpha: 0.14);
          accent = p.danger;
        }
      }

      return Expanded(
        child: MushafCard(
          isActive: isAnswered && (isCorrectChoice || isSelected),
          accentColor: accent,
          backgroundColor: bgColor,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          onTap: isAnswered
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  context.read<QaidaQuizCubit>().selectTrueFalse(value);
                },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                value
                    ? FluentIcons.checkmark_circle_24_filled
                    : FluentIcons.dismiss_circle_24_filled,
                size: 22,
                color: value ? p.emerald : p.danger,
              ),
              const Gap(8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: p.ink,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (question.trueFalseClaimText != null)
          MushafCard(
            backgroundColor: p.recessed.withValues(alpha: 0.6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Text(
              question.trueFalseClaimText!,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: p.ink,
                height: 1.4,
              ),
            ),
          ),
        const Gap(14),
        Row(
          children: [
            buildChoiceButton(value: true, label: context.l10n.trueLabel),
            const Gap(12),
            buildChoiceButton(value: false, label: context.l10n.falseLabel),
          ],
        ),
      ],
    );
  }
}

/// Interactive Tap-to-Build question for Murakkab letter decomposition.
class QuizAssembleLettersBody extends StatelessWidget {
  final QaidaQuizQuestion question;
  final QaidaQuizState state;
  final String scriptType;

  const QuizAssembleLettersBody({
    super.key,
    required this.question,
    required this.state,
    required this.scriptType,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final arabicFont = qaidaArabicFontFamily(scriptType);
    final cubit = context.read<QaidaQuizCubit>();
    final expectedLen = question.expectedSequence.length;
    final canSubmit =
        !state.isAnswered && state.assembledIndices.length == expectedLen;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MushafCard(
          backgroundColor: p.recessed.withValues(alpha: 0.5),
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Text(
                context.l10n.yourAssembledLetters,
                style: TextStyle(
                  fontSize: 12,
                  color: p.mutedInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(10),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: List.generate(expectedLen, (slotIndex) {
                    final hasTile = slotIndex < state.assembledIndices.length;
                    final bankIdx =
                        hasTile ? state.assembledIndices[slotIndex] : -1;
                    final letter =
                        hasTile ? question.assemblyBank[bankIdx] : "";

                    Color borderCol = p.border;
                    Color fillCol = p.paper;
                    if (state.isAnswered && hasTile) {
                      final isRightSlot =
                          letter == question.expectedSequence[slotIndex];
                      borderCol = isRightSlot ? p.success : p.danger;
                      fillCol = (isRightSlot ? p.success : p.danger)
                          .withValues(alpha: 0.12);
                    } else if (hasTile) {
                      borderCol = p.emerald;
                      fillCol = p.emeraldSoft;
                    }

                    return InkWell(
                      onTap: !state.isAnswered && hasTile
                          ? () => cubit.toggleAssemblyTile(bankIdx)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: fillCol,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: borderCol,
                            width: hasTile ? 1.5 : 1.0,
                          ),
                        ),
                        child: Text(
                          letter,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: arabicFont,
                            fontSize: 24,
                            color: p.ink,
                            height: 1.2,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (state.isAnswered && !state.lastAnswerCorrect) ...[
                const Gap(12),
                Text(
                  context.l10n.correctOrderRtl,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: p.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(6),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: question.expectedSequence.map((l) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: p.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.success),
                        ),
                        child: Text(
                          l,
                          style: TextStyle(
                            fontFamily: arabicFont,
                            fontSize: 20,
                            color: p.success,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
        const Gap(14),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: List.generate(question.assemblyBank.length, (bankIdx) {
              final used = state.assembledIndices.contains(bankIdx);
              return InkWell(
                onTap: state.isAnswered || used
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        cubit.toggleAssemblyTile(bankIdx);
                      },
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 54,
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: used
                        ? p.recessed.withValues(alpha: 0.45)
                        : p.paper,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: used
                          ? p.border.withValues(alpha: 0.5)
                          : p.emerald.withValues(alpha: 0.45),
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    question.assemblyBank[bankIdx],
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: arabicFont,
                      fontSize: 26,
                      color: used ? p.mutedInk.withValues(alpha: 0.35) : p.ink,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const Gap(14),
        if (!state.isAnswered)
          Row(
            children: [
              TextButton(
                onPressed: state.assembledIndices.isEmpty
                    ? null
                    : cubit.clearAssembly,
                child: Text(context.l10n.clearBtn),
              ),
              const Gap(10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: canSubmit ? cubit.submitAssembly : null,
                  icon: const Icon(FluentIcons.checkmark_20_filled),
                  label: Text(context.l10n.verifyBtn),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Interactive Match-Pairs board connecting Arabic items (right) to Bangla
/// labels OR Qari voice clips (left when [question.matchUseAudio] is true).
class QuizMatchPairsBody extends StatelessWidget {
  final QaidaQuizQuestion question;
  final QaidaQuizState state;
  final String scriptType;

  const QuizMatchPairsBody({
    super.key,
    required this.question,
    required this.state,
    required this.scriptType,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cubit = context.read<QaidaQuizCubit>();
    final arabicFont = qaidaArabicFontFamily(scriptType);
    final rowCount = question.matchRightItems.length;

    return Column(
      children: [
        for (int i = 0; i < rowCount; i++) ...[
          if (i > 0) const Gap(10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final leftItem = question.matchLeftItems[i];
                      final isMatched =
                          state.matchedPairIds.contains(leftItem.itemId);
                      final isSelected =
                          state.selectedMatchLabelId == leftItem.itemId;
                      final isPreviewing =
                          state.previewPlayingItemId == leftItem.itemId;
                      final isWrong = state.wrongMatchPairKey != null &&
                          state.wrongMatchPairKey!
                              .endsWith("::${leftItem.itemId}");

                      return MushafCard(
                        isActive: isSelected || isMatched || isPreviewing,
                        accentColor: isMatched
                            ? p.success
                            : (isWrong ? p.danger : p.emerald),
                        backgroundColor: isMatched
                            ? p.success.withValues(alpha: 0.12)
                            : (isWrong
                                ? p.danger.withValues(alpha: 0.1)
                                : null),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                        onTap: isMatched || state.isAnswered
                            ? null
                            : () {
                                if (question.matchUseAudio) {
                                  cubit.tapMatchLabel(leftItem.itemId);
                                  cubit.previewOptionAudio(leftItem);
                                } else {
                                  HapticFeedback.selectionClick();
                                  cubit.tapMatchLabel(leftItem.itemId);
                                }
                              },
                        child: Center(
                          child: question.matchUseAudio && !isMatched
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      isPreviewing
                                          ? FluentIcons.speaker_2_24_filled
                                          : FluentIcons.speaker_2_20_regular,
                                      size: 20,
                                      color: isSelected || isPreviewing
                                          ? p.emerald
                                          : p.ink,
                                    ),
                                    const Gap(6),
                                    Text(
                                      context.l10n.voiceNum(i + 1),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? p.emerald
                                            : p.ink,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  isMatched && question.matchUseAudio
                                      ? "✓ ${leftItem.localizedTransliteration(context.l10n)}"
                                      : leftItem.localizedTransliteration(context.l10n),
                                  textDirection: TextDirection.ltr,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: isMatched ? p.success : p.ink,
                                    height: 1.3,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ),
                const Gap(10),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final rightItem = question.matchRightItems[i];
                      final isMatched =
                          state.matchedPairIds.contains(rightItem.itemId);
                      final isSelected =
                          state.selectedMatchArabicId == rightItem.itemId;
                      final isWrong = state.wrongMatchPairKey != null &&
                          state.wrongMatchPairKey!
                              .startsWith("${rightItem.itemId}::");

                      return MushafCard(
                        isActive: isSelected || isMatched,
                        accentColor: isMatched
                            ? p.success
                            : (isWrong ? p.danger : p.emerald),
                        backgroundColor: isMatched
                            ? p.success.withValues(alpha: 0.12)
                            : (isWrong
                                ? p.danger.withValues(alpha: 0.1)
                                : null),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                        onTap: isMatched || state.isAnswered
                            ? null
                            : () {
                                HapticFeedback.selectionClick();
                                cubit.tapMatchArabic(rightItem.itemId);
                              },
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              qaidaArabicText(rightItem, scriptType),
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: arabicFont,
                                fontSize: 26,
                                height:
                                    scriptType == "indopak" ? 1.4 : 1.2,
                                color: isMatched ? p.success : p.ink,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class QuizAudioOptionsBody extends StatelessWidget {
  final QaidaQuizQuestion question;
  final QaidaQuizState state;
  final String scriptType;

  const QuizAudioOptionsBody({
    super.key,
    required this.question,
    required this.state,
    required this.scriptType,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cubit = context.read<QaidaQuizCubit>();
    final arabicFont = qaidaArabicFontFamily(scriptType);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int idx = 0; idx < question.options.length; idx++) ...[
          if (idx > 0) const Gap(10),
          Builder(
            builder: (context) {
              final option = question.options[idx];
              final isSelected = state.selectedItemId == option.itemId;
              final isAnswered = state.isAnswered;
              final isCorrect = option.itemId == question.correctItemId;
              final isPreviewing = state.previewPlayingItemId == option.itemId;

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
              } else if (isPreviewing) {
                accent = p.emerald;
              }

              return MushafCard(
                isActive:
                    (isAnswered && (isCorrect || isSelected)) || isPreviewing,
                accentColor: accent,
                backgroundColor: bgColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                onTap: () => cubit.previewOptionAudio(option),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isPreviewing ? p.emerald : p.emeraldSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isPreviewing
                            ? FluentIcons.speaker_2_24_filled
                            : FluentIcons.play_20_filled,
                        size: 20,
                        color: isPreviewing ? p.paper : p.emerald,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.voiceNum(idx + 1),
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: p.ink,
                            ),
                          ),
                          Text(
                            isAnswered
                                ? "${qaidaArabicText(option, scriptType)} · ${option.localizedTransliteration(context.l10n)}"
                                : context.l10n.tapToListen,
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: isAnswered ? arabicFont : null,
                              fontSize: 12,
                              color: isAnswered ? p.ink : p.mutedInk,
                              fontWeight: isAnswered
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Gap(8),
                    if (isAnswered)
                      (isCorrect || isSelected)
                          ? _AnswerStatusCircle(isCorrect: isCorrect)
                          : const SizedBox.shrink()
                    else
                      FilledButton.tonal(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          cubit.selectOption(option.itemId);
                        },
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(
                          context.l10n.selectBtn,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _IndexBadge extends StatelessWidget {
  final int index;
  final bool isAnswered;
  final bool isCorrect;
  final bool isSelected;

  const _IndexBadge({
    required this.index,
    required this.isAnswered,
    required this.isCorrect,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (isAnswered && (isCorrect || isSelected)) {
      return _AnswerStatusCircle(isCorrect: isCorrect);
    }
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.recessed,
        shape: BoxShape.circle,
        border: Border.all(color: p.border),
      ),
      child: Text(
        context.l10n.digits(index + 1),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: p.mutedInk,
        ),
      ),
    );
  }
}

class _AnswerStatusCircle extends StatelessWidget {
  final bool isCorrect;

  const _AnswerStatusCircle({required this.isCorrect});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isCorrect ? p.success : p.danger,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isCorrect ? Icons.check_rounded : Icons.close_rounded,
        size: 14,
        color: p.paper,
      ),
    );
  }
}
