import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_admin_dashboard_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_lesson_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/qari_auth_sheet.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";

class QaidaHomeScreen extends StatelessWidget {
  const QaidaHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<QaidaHomeCubit>()..loadHomeData(),
      child: const _QaidaHomeScreenView(),
    );
  }
}

class _QaidaHomeScreenView extends StatelessWidget {
  const _QaidaHomeScreenView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "কুরআন শিক্ষা (কায়দা)",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(FluentIcons.mic_sparkle_24_filled, color: Colors.amber),
            tooltip: "ক্বারী অডিও স্টুডিও",
            onPressed: () {
              final state = context.read<QaidaHomeCubit>().state;
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => QaidaAdminDashboardScreen(
                    tracks: state.tracks,
                    allLessons: state.lessons,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(FluentIcons.person_accounts_24_regular),
            tooltip: "ক্বারী ও শিক্ষক প্রোফাইল (Login)",
            onPressed: () {
              QariAuthSheet.show(context);
            },
          ),
          IconButton(
            icon: const Icon(FluentIcons.arrow_clockwise_24_regular),
            tooltip: "রিফ্রেশ করুন",
            onPressed: () {
              context.read<QaidaHomeCubit>().loadHomeData();
            },
          ),
        ],
      ),
      body: BlocBuilder<QaidaHomeCubit, QaidaHomeState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null && state.lessons.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const Gap(12),
                  Text(
                    "তথ্য লোড করতে সমস্যা হয়েছে",
                    style: theme.textTheme.titleMedium,
                  ),
                  const Gap(16),
                  FilledButton(
                    onPressed: () =>
                        context.read<QaidaHomeCubit>().loadHomeData(),
                    child: const Text("আবার চেষ্টা করুন"),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<QaidaHomeCubit>().loadHomeData(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                // Track Switcher Tabs (Noorani vs Nadiatul)
                _buildTrackSwitcher(context, state),

                const Gap(16),

                // Continue Learning / Progress Hero Card
                _buildProgressHeroCard(context, state, primaryColor),

                const Gap(24),

                // Lessons Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "পাঠ্যসূচী (${state.lessons.length}টি অধ্যায়)",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      state.selectedTrackId == "noorani"
                          ? "নূরানী পাঠক্রম"
                          : "নাদিয়াতুল পাঠক্রম",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const Gap(12),

                // Lessons List
                ...state.lessons.map(
                  (lesson) => _buildLessonTile(context, lesson, state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrackSwitcher(BuildContext context, QaidaHomeState state) {
    if (state.tracks.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: state.tracks.map((track) {
          final isSelected = track.trackId == state.selectedTrackId;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(
                track.titleBn.isNotEmpty ? track.titleBn : track.titleEn,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  context.read<QaidaHomeCubit>().selectTrack(track.trackId);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProgressHeroCard(
    BuildContext context,
    QaidaHomeState state,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final QaidaTrack activeTrack = state.tracks.firstWhere(
      (t) => t.trackId == state.selectedTrackId,
      orElse: () => const QaidaTrack(
        trackId: "noorani",
        titleBn: "নূরানী কায়দা",
        titleEn: "Noorani Qaida",
      ),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  primaryColor.withValues(alpha: 0.25),
                  theme.colorScheme.surfaceContainerHighest,
                ]
              : [
                  primaryColor.withValues(alpha: 0.12),
                  primaryColor.withValues(alpha: 0.04),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  FluentIcons.book_open_globe_24_regular,
                  color: primaryColor,
                  size: 22,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeTrack.titleBn,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "আপনার সামগ্রিক অগ্রগতি",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                "${(state.overallMasteryPercent * 100).toInt()}%",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          const Gap(16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: state.overallMasteryPercent,
              minHeight: 8,
              backgroundColor: primaryColor.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          ),
          const Gap(10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "সম্পন্ন অধ্যায়: ${state.overallCompletedItems}/${state.overallTotalItems}",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (state.lessons.isNotEmpty)
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) => QaidaLessonScreen(
                              lesson: state.lessons.first,
                            ),
                          ),
                        )
                        .then((_) =>
                            context.read<QaidaHomeCubit>().refreshProgress());
                  },
                  icon: const Icon(FluentIcons.play_16_filled, size: 14),
                  label: const Text(
                    "পড়া শুরু করুন",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLessonTile(
    BuildContext context,
    QaidaLesson lesson,
    QaidaHomeState state,
  ) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final progress = state.progressMap[lesson.lessonId];
    final totalCount = lesson.items.length;
    final isDone = progress != null && progress.stars > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDone
              ? Colors.green.withValues(alpha: 0.3)
              : theme.dividerColor.withValues(alpha: 0.15),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder: (context) => QaidaLessonScreen(lesson: lesson),
                ),
              )
              .then((_) => context.read<QaidaHomeCubit>().refreshProgress());
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Order Badge Number
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDone
                      ? Colors.green.withValues(alpha: 0.15)
                      : primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  "${lesson.order}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDone ? Colors.green : primaryColor,
                  ),
                ),
              ),

              const Gap(16),

              // Title & Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.titleBn,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (lesson.subtitleBn != null) ...[
                      const Gap(2),
                      Text(
                        lesson.subtitleBn!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const Gap(6),
                    Row(
                      children: [
                        Text(
                          lesson.lessonType == "surah_recitation"
                              ? "$totalCountটি আয়াত/দু'আ"
                              : "$totalCountটি হরফ/শব্দ",
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.hintColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (progress != null && progress.stars > 0) ...[
                          const Gap(8),
                          Row(
                            children: List.generate(
                              3,
                              (index) => Icon(
                                index < progress.stars
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 14,
                                color: Colors.amber,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const Gap(8),

              // Trailing Arrow Icon
              Icon(
                FluentIcons.chevron_right_24_regular,
                color: theme.hintColor.withValues(alpha: 0.6),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
