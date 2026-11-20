import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_lesson_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/add_lesson_item_sheet.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";

class QaidaAdminDashboardScreen extends StatelessWidget {
  final List<QaidaTrack> tracks;
  final List<QaidaLesson> allLessons;

  const QaidaAdminDashboardScreen({
    super.key,
    required this.tracks,
    required this.allLessons,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<QaidaAdminCubit>()..loadCoverageStats(allLessons),
      child: _QaidaAdminDashboardView(tracks: tracks, allLessons: allLessons),
    );
  }
}

class _QaidaAdminDashboardView extends StatelessWidget {
  final List<QaidaTrack> tracks;
  final List<QaidaLesson> allLessons;

  const _QaidaAdminDashboardView({
    required this.tracks,
    required this.allLessons,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "কায়দা অডিও ড্যাশবোর্ড",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<QaidaAdminCubit, QaidaAdminState>(
        builder: (context, state) {
          final total = state.coverageTotal;
          final uploaded = state.coverageUploaded;
          final percent = total > 0 ? (uploaded / total).clamp(0.0, 1.0) : 0.0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Top Overall Coverage Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(FluentIcons.mic_sparkle_24_filled, color: primaryColor),
                        const Gap(10),
                        const Text(
                          "সর্বমোট অডিও কভারেজ",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const Spacer(),
                        Text(
                          "${(percent * 100).toInt()}%",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const Gap(14),
                    LinearProgressIndicator(
                      value: percent,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    const Gap(10),
                    Text(
                      "$uploaded / $total টি হরফে অডিও সংযুক্ত আছে",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.hintColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const Gap(24),

              Text(
                "অধ্যায়ভিত্তিক স্ট্যাটাস (${allLessons.length}টি অধ্যায়)",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Gap(12),

              ...allLessons.map((lesson) {
                final int totalItems = lesson.items.length;
                final int uploadedCount =
                    state.lessonCoverageMap[lesson.lessonId] ?? 0;
                final int customCount =
                    state.lessonCustomItemCounts[lesson.lessonId] ?? 0;
                final bool isComplete =
                    totalItems > 0 && uploadedCount >= totalItems;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isComplete
                          ? Colors.green.withValues(alpha: 0.3)
                          : theme.dividerColor.withValues(alpha: 0.15),
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isComplete
                          ? Colors.green.withValues(alpha: 0.15)
                          : primaryColor.withValues(alpha: 0.1),
                      child: Text(
                        "${lesson.order}",
                        style: TextStyle(
                          color: isComplete ? Colors.green : primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      lesson.titleBn,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$uploadedCount / $totalItems টি অডিও আপলোড সম্পন্ন",
                          style: TextStyle(
                            fontSize: 12,
                            color: isComplete ? Colors.green : theme.hintColor,
                          ),
                        ),
                        if (customCount > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              children: [
                                const Icon(
                                  FluentIcons.sparkle_16_filled,
                                  size: 13,
                                  color: Colors.amber,
                                ),
                                const Gap(4),
                                Text(
                                  "$customCount টি অতিরিক্ত শব্দ ও মাখরাজ যুক্ত",
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(FluentIcons.add_circle_20_regular),
                          tooltip: "নতুন শব্দ ও মাখরাজ যোগ",
                          color: Colors.amber.shade800,
                          onPressed: () {
                            AddLessonItemSheet.show(
                              context: context,
                              trackId: lesson.trackId,
                              lesson: lesson,
                              onItemSaved: () {
                                context.read<QaidaAdminCubit>().loadCoverageStats(allLessons);
                              },
                            );
                          },
                        ),
                        const Gap(4),
                        FilledButton.tonal(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    QaidaLessonScreen(lesson: lesson),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text("স্টুডিও"),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
