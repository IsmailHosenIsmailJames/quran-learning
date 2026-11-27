import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_lesson_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_quiz_screen.dart";

class QaidaHomeScreen extends StatelessWidget {
  const QaidaHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<QaidaHomeCubit>()..loadHomeData(),
      child: const _QaidaHomeView(),
    );
  }
}

class _QaidaHomeView extends StatelessWidget {
  const _QaidaHomeView();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final prefs = context.watch<AppPreferencesCubit>().state;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<QaidaHomeCubit, QaidaHomeState>(
          builder: (context, state) {
            if (state.isLoading && state.lessons.isEmpty) {
              return Center(
                child: CircularProgressIndicator(color: p.emerald),
              );
            }

            if (state.errorMessage != null && state.lessons.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        FluentIcons.book_exclamation_mark_24_regular,
                        size: 44,
                        color: p.danger,
                      ),
                      const Gap(12),
                      Text(
                        "পাঠ্যসূচী লোড করতে সমস্যা হয়েছে",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: p.ink,
                        ),
                      ),
                      const Gap(16),
                      FilledButton(
                        onPressed: () =>
                            context.read<QaidaHomeCubit>().loadHomeData(),
                        child: const Text("আবার চেষ্টা করুন"),
                      ),
                    ],
                  ),
                ),
              );
            }

            return RefreshIndicator(
              color: p.emerald,
              onRefresh: () => context.read<QaidaHomeCubit>().loadHomeData(),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _EditorialHeader(isTeacherMode: prefs.isTeacherMode),
                          const Gap(14),
                          _TrackSegmentedSwitcher(state: state),
                          const Gap(16),
                          _ContinueHeroCard(
                            state: state,
                            isTeacherMode: prefs.isTeacherMode,
                          ),
                          const Gap(20),
                        ],
                      ),
                    ),
                  ),
                  ..._buildStageSlivers(context, state),
                  const SliverToBoxAdapter(child: SizedBox(height: 28)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildStageSlivers(BuildContext context, QaidaHomeState state) {
    final stages = _groupLessonsByStage(state.selectedTrackId, state.lessons);
    final List<Widget> slivers = [];

    for (final stage in stages) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Row(
              children: [
                Text(
                  stage.titleBn,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: context.palette.ink,
                  ),
                ),
                const Gap(8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: context.palette.recessed,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "${BanglaNumeralHelper.toBanglaDigits(stage.lessons.length)}টি পাঠ",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.palette.mutedInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: stage.lessons.length,
            separatorBuilder: (_, __) => const Gap(10),
            itemBuilder: (context, index) {
              final lesson = stage.lessons[index];
              return _LessonCard(lesson: lesson, state: state);
            },
          ),
        ),
      );

      slivers.add(const SliverToBoxAdapter(child: Gap(14)));
    }

    return slivers;
  }

  List<_LessonStage> _groupLessonsByStage(
    String trackId,
    List<QaidaLesson> lessons,
  ) {
    if (lessons.isEmpty) return [];

    if (trackId == "nadiatul") {
      return [
        _LessonStage(
          "পর্যায় ১ · হরফ ও মুরাক্কাব পরিচিতি",
          lessons.where((l) => l.order <= 4).toList(),
        ),
        _LessonStage(
          "পর্যায় ২ · হরকত, তানবীন ও মাদ",
          lessons.where((l) => l.order >= 5 && l.order <= 10).toList(),
        ),
        _LessonStage(
          "পর্যায় ৩ · তাশদীদ ও তাজবীদের কায়দা",
          lessons.where((l) => l.order >= 11 && l.order <= 15).toList(),
        ),
        _LessonStage(
          "পর্যায় ৪ · রসমুল খত ও পূর্ণ তিলাওয়াত",
          lessons.where((l) => l.order >= 16).toList(),
        ),
      ].where((s) => s.lessons.isNotEmpty).toList();
    }

    return [
      _LessonStage(
        "পর্যায় ১ · হরফ, হরকত ও মুরাক্কাব",
        lessons.where((l) => l.order <= 4).toList(),
      ),
      _LessonStage(
        "পর্যায় ২ · মাদ, জযম ও তাশদীদ",
        lessons.where((l) => l.order >= 5 && l.order <= 7).toList(),
      ),
      _LessonStage(
        "পর্যায় ৩ · তাজবীদের মূল কায়দাসমূহ",
        lessons.where((l) => l.order >= 8 && l.order <= 12).toList(),
      ),
      _LessonStage(
        "পর্যায় ৪ · সালাতের দু'আ ও সূরা তিলাওয়াত",
        lessons.where((l) => l.order >= 13).toList(),
      ),
    ].where((s) => s.lessons.isNotEmpty).toList();
  }
}

class _LessonStage {
  final String titleBn;
  final List<QaidaLesson> lessons;

  _LessonStage(this.titleBn, this.lessons);
}

class _EditorialHeader extends StatelessWidget {
  final bool isTeacherMode;

  const _EditorialHeader({required this.isTeacherMode});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "সহজ কুরআন শিক্ষা",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: p.ink,
                  letterSpacing: -0.3,
                ),
              ),
              const Gap(2),
              Text(
                "নূরানী ও নাদিয়াতুল কায়দা · সম্পূর্ণ অফলাইন পাঠ্যক্রম",
                style: TextStyle(
                  fontSize: 12,
                  color: p.mutedInk,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () => context.read<AppPreferencesCubit>().toggleRole(),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: isTeacherMode ? p.goldSoft : p.emeraldSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: (isTeacherMode ? p.gold : p.emerald)
                    .withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isTeacherMode
                      ? FluentIcons.person_board_20_filled
                      : FluentIcons.hat_graduation_20_filled,
                  size: 16,
                  color: isTeacherMode ? p.gold : p.emerald,
                ),
                const Gap(6),
                Text(
                  isTeacherMode ? "উস্তাদ" : "শিক্ষার্থী",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isTeacherMode ? p.gold : p.emerald,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TrackSegmentedSwitcher extends StatelessWidget {
  final QaidaHomeState state;

  const _TrackSegmentedSwitcher({required this.state});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (state.tracks.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.recessed,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: state.tracks.map((track) {
          final isSelected = track.trackId == state.selectedTrackId;
          final countText =
              BanglaNumeralHelper.toBanglaDigits(track.totalLessons);
          return Expanded(
            child: InkWell(
              onTap: () =>
                  context.read<QaidaHomeCubit>().selectTrack(track.trackId),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
                decoration: BoxDecoration(
                  color: isSelected ? p.paper : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: isSelected
                      ? Border.all(color: p.border)
                      : Border.all(color: Colors.transparent),
                ),
                child: Column(
                  children: [
                    Text(
                      track.titleBn.isNotEmpty ? track.titleBn : track.titleEn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? p.emerald : p.mutedInk,
                      ),
                    ),
                    const Gap(1),
                    Text(
                      "$countTextটি অধ্যায়",
                      style: TextStyle(
                        fontSize: 10.5,
                        color: isSelected ? p.gold : p.mutedInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ContinueHeroCard extends StatelessWidget {
  final QaidaHomeState state;
  final bool isTeacherMode;

  const _ContinueHeroCard({
    required this.state,
    required this.isTeacherMode,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final activeTrack = state.tracks.firstWhere(
      (t) => t.trackId == state.selectedTrackId,
      orElse: () => const QaidaTrack(
        trackId: "noorani",
        titleBn: "নূরানী কায়দা",
        titleEn: "Noorani Qaida",
      ),
    );

    final continueLesson = state.lessons.isEmpty
        ? null
        : state.lessons.firstWhere(
            (l) => l.lessonId == state.lastLessonId,
            orElse: () => state.lessons.first,
          );

    final percentInt = (state.overallMasteryPercent * 100).round();

    return Container(
      decoration: BoxDecoration(
        color: p.emerald,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.emerald),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: GeometricFiligreePainter(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isTeacherMode
                                  ? "উস্তাদ পাঠদান প্যানেল"
                                  : "${activeTrack.titleBn} · ধারাবাহিক চর্চা",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Gap(10),
                          Text(
                            continueLesson != null
                                ? "পাঠ ${BanglaNumeralHelper.toBanglaDigits(continueLesson.order.toString().padLeft(2, '0'))}: ${continueLesson.titleBn}"
                                : activeTrack.titleBn,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Gap(14),
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: state.overallMasteryPercent,
                            strokeWidth: 5,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.18),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              p.goldSoft,
                            ),
                          ),
                          Center(
                            child: Text(
                              "${BanglaNumeralHelper.toBanglaDigits(percentInt)}%",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Gap(14),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _HeroMiniStat(
                      icon: Icons.local_fire_department_rounded,
                      label:
                          "${BanglaNumeralHelper.toBanglaDigits(state.stats.streakDays)} দিন ধারাবাহিক",
                    ),
                    _HeroMiniStat(
                      icon: FluentIcons.checkmark_starburst_20_filled,
                      label:
                          "সম্পন্ন ${BanglaNumeralHelper.toBanglaDigits(state.overallCompletedItems)}/${BanglaNumeralHelper.toBanglaDigits(state.overallTotalItems)}",
                    ),
                  ],
                ),
                const Gap(14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (continueLesson != null)
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context)
                              .push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      QaidaLessonScreen(lesson: continueLesson),
                                ),
                              )
                              .then((_) {
                            if (context.mounted) {
                              context.read<QaidaHomeCubit>().refreshProgress();
                            }
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: p.emerald,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(FluentIcons.play_20_filled, size: 17),
                        label: Text(
                          isTeacherMode ? "সবক খুলুন" : "পড়া চালিয়ে যান",
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    if (!isTeacherMode && state.weakItemsTotal > 0)
                      OutlinedButton.icon(
                        onPressed: () => _launchWeakRevision(context, state),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          FluentIcons.arrow_repeat_all_20_regular,
                          size: 16,
                        ),
                        label: Text(
                          "পুনরাবৃত্তি (${BanglaNumeralHelper.toBanglaDigits(state.weakItemsTotal)})",
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _launchWeakRevision(BuildContext context, QaidaHomeState state) {
    for (final lesson in state.lessons) {
      final prog = state.progressMap[lesson.lessonId];
      if (prog != null && prog.weakItemIds.isNotEmpty) {
        final weakItems = lesson.items
            .where((i) => prog.weakItemIds.contains(i.itemId))
            .toList();
        if (weakItems.isNotEmpty) {
          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder: (_) => QaidaQuizScreen(
                    lesson: lesson,
                    manifest: const {},
                    focusItems: weakItems,
                  ),
                ),
              )
              .then((_) {
            if (context.mounted) {
              context.read<QaidaHomeCubit>().refreshProgress();
            }
          });
          return;
        }
      }
    }
  }
}

class _HeroMiniStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroMiniStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.white.withValues(alpha: 0.9)),
        const Gap(5),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.92),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _LessonCard extends StatelessWidget {
  final QaidaLesson lesson;
  final QaidaHomeState state;

  const _LessonCard({required this.lesson, required this.state});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final progress = state.progressMap[lesson.lessonId];
    final cacheStatus = state.cacheStatusMap[lesson.lessonId];
    final totalCount = lesson.items.length;
    final practicedCount = progress?.completedItemIds.length ?? 0;
    final stars = progress?.stars ?? 0;
    final isDone = stars > 0;
    final ratio =
        totalCount > 0 ? (practicedCount / totalCount).clamp(0.0, 1.0) : 0.0;

    final isSurah = lesson.lessonType == "surah_recitation";
    final countStr = BanglaNumeralHelper.toBanglaDigits(totalCount);

    return MushafCard(
      onTap: () {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => QaidaLessonScreen(lesson: lesson),
              ),
            )
            .then((_) {
          if (context.mounted) {
            context.read<QaidaHomeCubit>().refreshProgress();
          }
        });
      },
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AyahMedallion(
            number: lesson.order,
            size: 46,
            isCompleted: isDone,
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.titleBn,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                if (lesson.subtitleBn != null &&
                    lesson.subtitleBn!.isNotEmpty) ...[
                  const Gap(3),
                  Text(
                    lesson.subtitleBn!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: p.mutedInk,
                    ),
                  ),
                ],
                const Gap(8),
                Row(
                  children: [
                    Text(
                      isSurah ? "$countStrটি আয়াত/দু'আ" : "$countStrটি হরফ/শব্দ",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: p.mutedInk,
                      ),
                    ),
                    if (cacheStatus != null && cacheStatus.cachedCount > 0) ...[
                      const Gap(8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: cacheStatus.isFullyCached
                              ? p.emeraldSoft
                              : p.recessed,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              cacheStatus.isFullyCached
                                  ? FluentIcons.checkmark_circle_12_filled
                                  : FluentIcons.arrow_download_16_regular,
                              size: 11,
                              color: cacheStatus.isFullyCached
                                  ? p.emerald
                                  : p.mutedInk,
                            ),
                            const Gap(3),
                            Text(
                              cacheStatus.isFullyCached
                                  ? "অফলাইন"
                                  : BanglaNumeralHelper.toBanglaDigits(cacheStatus.cachedCount),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: cacheStatus.isFullyCached
                                    ? p.emerald
                                    : p.mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (stars > 0)
                      Row(
                        children: List.generate(
                          3,
                          (i) => Icon(
                            i < stars
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 15,
                            color: i < stars ? p.gold : p.border,
                          ),
                        ),
                      ),
                  ],
                ),
                if (ratio > 0) ...[
                  const Gap(7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 3.5,
                      backgroundColor: p.recessed,
                      valueColor: AlwaysStoppedAnimation<Color>(p.emerald),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Gap(8),
          Icon(
            FluentIcons.chevron_right_20_regular,
            size: 18,
            color: p.mutedInk,
          ),
        ],
      ),
    );
  }
}
