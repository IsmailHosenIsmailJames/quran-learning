import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_quiz_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/add_lesson_item_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/qari_auth_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/advanced_madd_lesson_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/alphabet_grid_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/compound_deconstruction_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/madd_leen_meter_lesson_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/meem_sakin_lesson_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/nun_sakin_lesson_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/qalqalah_bounce_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/qaida_playback_bar.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/raa_rules_lesson_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/similar_sounds_lesson_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/surah_recitation_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/tashdid_lesson_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/vowel_drill_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/waqf_simulator_view.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";

class QaidaLessonScreen extends StatelessWidget {
  final QaidaLesson lesson;

  const QaidaLessonScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<QaidaLessonCubit>()..initLesson(lesson),
        ),
        BlocProvider(
          create: (context) => getIt<QaidaAdminCubit>(),
        ),
      ],
      child: const _QaidaLessonScreenView(),
    );
  }
}

class _QaidaLessonScreenView extends StatelessWidget {
  const _QaidaLessonScreenView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    final adminState = context.watch<QaidaAdminCubit>().state;

    return BlocBuilder<QaidaLessonCubit, QaidaLessonState>(
      builder: (context, state) {
        final lesson = state.lesson;
        if (lesson == null || state.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final cubit = context.read<QaidaLessonCubit>();
        final adminCubit = context.read<QaidaAdminCubit>();

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  lesson.titleBn,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "পাঠ ${lesson.order.toString().padLeft(2, '0')}",
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              // Admin Studio Mode & Add Vocabulary Toggles
              if (adminState.isAdmin) ...[
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    AddLessonItemSheet.show(
                      context: context,
                      trackId: lesson.trackId,
                      lesson: state.lesson ?? lesson,
                    );
                  },
                  icon: const Icon(
                    FluentIcons.add_circle_24_regular,
                    color: Colors.amber,
                  ),
                  tooltip: "নতুন শব্দ ও মাখরাজ যোগ করুন",
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: adminCubit.toggleStudioMode,
                  icon: Icon(
                    adminState.isStudioMode
                        ? FluentIcons.mic_sparkle_24_filled
                        : FluentIcons.mic_sparkle_24_regular,
                    color: adminState.isStudioMode ? Colors.amber : null,
                  ),
                  tooltip: adminState.isStudioMode
                      ? "স্টুডিও মোড বন্ধ করুন"
                      : "স্টুডিও মোড চালু করুন",
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(FluentIcons.person_accounts_24_regular),
                  tooltip: "ক্বারী প্রোফাইল ও লগইন",
                  onPressed: () => QariAuthSheet.show(context),
                ),
              ],

              // Script Toggle (Indopak / Uthmani)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: InkWell(
                  onTap: cubit.toggleScript,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      state.scriptType == "indopak" ? "ইন্দোপাক" : "উসমানী",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
              ),

              const Gap(4),

              // Transliteration Toggle
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.all(6),
                onPressed: cubit.toggleTransliteration,
                icon: Icon(
                  state.showTransliteration
                      ? FluentIcons.text_font_size_24_filled
                      : FluentIcons.text_font_size_24_regular,
                  color: state.showTransliteration ? primaryColor : null,
                ),
                tooltip: "বাংলা উচ্চারণ টগল",
              ),

              // Tajweed Highlight Toggle
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.all(6),
                onPressed: cubit.toggleTajweedColors,
                icon: Icon(
                  state.showTajweedColors
                      ? FluentIcons.color_24_filled
                      : FluentIcons.color_24_regular,
                  color: state.showTajweedColors ? Colors.teal : null,
                ),
                tooltip: "তাজবীদ কালার টগল",
              ),
              const Gap(4),
            ],
          ),
          bottomNavigationBar: QaidaPlaybackBar(
            isSequencePlaying: state.isSequencePlaying,
            speed: state.playbackSpeed,
            repeatCount: state.repeatCount,
            isFullyDownloaded: state.isFullyDownloaded,
            isDownloading: state.isDownloading,
            downloadProgress: state.downloadProgress,
            onToggleAutoPlay: cubit.toggleAutoPlaySequence,
            onSpeedChanged: cubit.setSpeed,
            onRepeatCountChanged: cubit.setRepeatCount,
            onDownloadTap: cubit.downloadLessonAudio,
            onStartQuizTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => QaidaQuizScreen(
                    lesson: state.lesson!,
                    manifest: state.manifest,
                  ),
                ),
              );
            },
          ),
          floatingActionButton: adminState.isStudioMode
              ? FloatingActionButton.extended(
                  onPressed: () {
                    AddLessonItemSheet.show(
                      context: context,
                      trackId: lesson.trackId,
                      lesson: state.lesson ?? lesson,
                    );
                  },
                  icon: const Icon(FluentIcons.add_circle_24_filled),
                  label: const Text("শব্দ ও মাখরাজ যোগ"),
                  backgroundColor: Colors.amber.shade700,
                  foregroundColor: Colors.white,
                )
              : null,
          body: Column(
            children: [
              // Admin Studio Mode Control Banner
              if (adminState.isStudioMode) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.amber.withValues(alpha: 0.15),
                  child: Row(
                    children: [
                      const Icon(
                        FluentIcons.mic_sparkle_20_filled,
                        color: Colors.amber,
                        size: 20,
                      ),
                      const Gap(8),
                      const Text(
                        "স্টুডিও মোড সক্রিয়",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          AddLessonItemSheet.show(
                            context: context,
                            trackId: lesson.trackId,
                            lesson: state.lesson ?? lesson,
                          );
                        },
                        icon: const Icon(FluentIcons.add_circle_20_regular, size: 16),
                        label: const Text(
                          "শব্দ যোগ করুন",
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        ),
                      ),
                      const Gap(6),
                      FilterChip(
                        label: const Text(
                          "মিসিং অডিও",
                          style: TextStyle(fontSize: 11),
                        ),
                        selected: adminState.showMissingOnly,
                        onSelected: (_) => adminCubit.toggleShowMissingOnly(),
                      ),
                    ],
                  ),
                ),
              ],

              // Rule Summary Banner (if present)
              if (lesson.ruleSummaryBn != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.08),
                    border: Border(
                      bottom: BorderSide(
                        color: primaryColor.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        FluentIcons.lightbulb_20_regular,
                        size: 20,
                        color: primaryColor,
                      ),
                      const Gap(10),
                      Expanded(
                        child: Text(
                          lesson.ruleSummaryBn!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Dynamic Modular Lesson Interaction View (Strategy Pattern)
              Expanded(
                child: Builder(
                  builder: (context) {
                    switch (lesson.lessonType) {
                      case "vowel_drill":
                        return VowelDrillLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "similar_sounds_comparison":
                        return SimilarSoundsLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "compound_deconstruction":
                        return CompoundDeconstructionLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "madd_leen_meter":
                        return MaddLeenMeterLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "qalqalah_bounce":
                        return QalqalahBounceLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "tashdid_rhythm":
                        return TashdidLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "advanced_madd":
                        return AdvancedMaddLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "nun_sakin_rules":
                        return NunSakinLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "meem_sakin_rules":
                        return MeemSakinLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "raa_rules":
                        return RaaRulesLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "waqf_simulator":
                        return WaqfSimulatorLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "surah_recitation":
                        return SurahRecitationLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                      case "alphabet_grid":
                      default:
                        return AlphabetGridLessonView(
                          lesson: lesson,
                          state: state,
                          cubit: cubit,
                          adminCubit: adminCubit,
                          isStudioMode: adminState.isStudioMode,
                          showMissingOnly: adminState.showMissingOnly,
                        );
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
