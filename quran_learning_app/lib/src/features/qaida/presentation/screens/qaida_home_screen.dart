import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/audio_teacher_selector_screen.dart";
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
    final l10n = context.l10n;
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
                        l10n.curriculumLoadError,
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
                        child: Text(l10n.retry),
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
                          const Gap(10),
                          _ActiveQariQuickChip(),
                          const Gap(12),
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
    final l10n = context.l10n;
    final stages = _groupLessonsByStage(l10n, state.selectedTrackId, state.lessons);
    final List<Widget> slivers = [];

    for (final stage in stages) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Row(
              children: [
                Text(
                  stage.title,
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
                    l10n.lessonsCountBadge(stage.lessons.length),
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
    AppStrings l10n,
    String trackId,
    List<QaidaLesson> lessons,
  ) {
    if (lessons.isEmpty) return [];

    if (trackId == "nadiatul") {
      return [
        _LessonStage(
          l10n.nadiatulStage1,
          lessons.where((l) => l.order <= 4).toList(),
        ),
        _LessonStage(
          l10n.nadiatulStage2,
          lessons.where((l) => l.order >= 5 && l.order <= 10).toList(),
        ),
        _LessonStage(
          l10n.nadiatulStage3,
          lessons.where((l) => l.order >= 11 && l.order <= 15).toList(),
        ),
        _LessonStage(
          l10n.nadiatulStage4,
          lessons.where((l) => l.order >= 16).toList(),
        ),
      ].where((s) => s.lessons.isNotEmpty).toList();
    }

    return [
      _LessonStage(
        l10n.nooraniStage1,
        lessons.where((l) => l.order <= 4).toList(),
      ),
      _LessonStage(
        l10n.nooraniStage2,
        lessons.where((l) => l.order >= 5 && l.order <= 7).toList(),
      ),
      _LessonStage(
        l10n.nooraniStage3,
        lessons.where((l) => l.order >= 8 && l.order <= 12).toList(),
      ),
      _LessonStage(
        l10n.nooraniStage4,
        lessons.where((l) => l.order >= 13).toList(),
      ),
    ].where((s) => s.lessons.isNotEmpty).toList();
  }
}

class _LessonStage {
  final String title;
  final List<QaidaLesson> lessons;

  _LessonStage(this.title, this.lessons);
}

class _ActiveQariQuickChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final prefs = context.watch<AppPreferencesCubit>().state;
    final meta = prefs.resolveReciterMeta(prefs.selectedReciterId);
    final teacherName = prefs.selectedReciterId == "default"
        ? l10n.officialDefaultQari
        : (meta?.displayName(preferEnglish: !l10n.isBangla) ??
            prefs.selectedReciterId);

    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AudioTeacherSelectorScreen(),
          ),
        );
        if (context.mounted) {
          context.read<QaidaHomeCubit>().refreshProgress();
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: p.paper,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            Icon(
              FluentIcons.person_voice_20_filled,
              size: 16,
              color: p.emerald,
            ),
            const Gap(8),
            Expanded(
              child: Text(
                "${l10n.audioTeacherPillPrefix}: $teacherName",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: p.mutedInk,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorialHeader extends StatelessWidget {
  final bool isTeacherMode;

  const _EditorialHeader({required this.isTeacherMode});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Image.asset(
            "assets/images/app_icon.png",
            width: 40,
            height: 40,
            fit: BoxFit.cover,
          ),
        ),
        const Gap(10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.homeTitle,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: p.ink,
                  letterSpacing: -0.3,
                ),
              ),
              const Gap(2),
              Text(
                l10n.homeSubtitle,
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
                  isTeacherMode ? l10n.roleTeacher : l10n.roleLearner,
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
    final l10n = context.l10n;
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
                      track.localizedTitle(l10n),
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
                      l10n.chaptersCountBadge(track.totalLessons),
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
    final l10n = context.l10n;
    final activeTrack = state.tracks.firstWhere(
      (t) => t.trackId == state.selectedTrackId,
      orElse: () => const QaidaTrack(
        trackId: "noorani",
        titleBn: "নূরানী কায়দা",
        titleEn: "Noorani Qaida",
      ),
    );
    final activeTrackTitle = activeTrack.localizedTitle(l10n);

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
                                  ? l10n.teacherPanelBadge
                                  : l10n.trackContinueBadge(activeTrackTitle),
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
                                ? l10n.lessonNumberedTitle(
                                    continueLesson.order,
                                    continueLesson.localizedTitle(l10n),
                                  )
                                : activeTrackTitle,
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
                              "${l10n.digits(percentInt)}%",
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
                      label: l10n.streakDays(state.stats.streakDays),
                    ),
                    _HeroMiniStat(
                      icon: FluentIcons.checkmark_starburst_20_filled,
                      label: l10n.completedItemsRatio(
                        state.overallCompletedItems,
                        state.overallTotalItems,
                      ),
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
                          isTeacherMode
                              ? l10n.openSabak
                              : l10n.continueLearning,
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
                          l10n.revisionCount(state.weakItemsTotal),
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
    final l10n = context.l10n;
    final progress = state.progressMap[lesson.lessonId];
    final cacheStatus = state.cacheStatusMap[lesson.lessonId];
    final totalCount = lesson.items.length;
    final practicedCount = progress?.completedItemIds.length ?? 0;
    final stars = progress?.stars ?? 0;
    final isDone = stars > 0;
    final ratio =
        totalCount > 0 ? (practicedCount / totalCount).clamp(0.0, 1.0) : 0.0;

    final isSurah = lesson.lessonType == "surah_recitation";
    final subtitle = lesson.localizedSubtitle(l10n);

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
                  lesson.localizedTitle(l10n),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const Gap(3),
                  Text(
                    subtitle,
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
                      isSurah
                          ? l10n.ayahDuaCount(totalCount)
                          : l10n.letterWordCount(totalCount),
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
                                  ? l10n.offlineBadge
                                  : l10n.digits(cacheStatus.cachedCount),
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
