import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/learning_stats.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/letter_tracing_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_quiz_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";

/// Learner Practice Hub: Daily Goal & Streak, Weak Items Revision, Bookmarks,
/// Letter Writing Canvas, and Quick Lesson Quizzes (100% local).
class PracticeHubScreen extends StatefulWidget {
  const PracticeHubScreen({super.key});

  @override
  State<PracticeHubScreen> createState() => _PracticeHubScreenState();
}

class _PracticeHubScreenState extends State<PracticeHubScreen> {
  final QaidaProgressHiveDataSource _hiveDs =
      getIt<QaidaProgressHiveDataSource>();
  final QaidaCurriculumLocalDataSource _localDs =
      getIt<QaidaCurriculumLocalDataSource>();
  final QaidaManifestRemoteDataSource _manifestDs =
      getIt<QaidaManifestRemoteDataSource>();
  final QaidaAudioEngine _audioEngine = getIt<QaidaAudioEngine>();

  bool _loading = true;
  LearningStats _stats = const LearningStats();
  List<QaidaLesson> _allLessons = [];
  List<({QaidaLesson lesson, QaidaItem item})> _weakItems = [];
  List<({QaidaLesson lesson, QaidaItem item})> _bookmarkedItems = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final stats = await _hiveDs.getLearningStats();
    final progressMap = await _hiveDs.getAllProgress();
    final bookmarks = await _hiveDs.getBookmarks();
    final tracks = await _localDs.getTracks();

    final List<QaidaLesson> loaded = [];
    for (final track in tracks) {
      for (final file in track.lessonFileNames) {
        try {
          loaded.add(
            await _localDs.getLessonDetail(
              trackId: track.trackId,
              lessonFileName: file,
            ),
          );
        } catch (_) {}
      }
    }

    final List<({QaidaLesson lesson, QaidaItem item})> weak = [];
    final List<({QaidaLesson lesson, QaidaItem item})> starred = [];

    for (final lesson in loaded) {
      final prog = progressMap[lesson.lessonId];
      for (final item in lesson.items) {
        if (prog != null && prog.weakItemIds.contains(item.itemId)) {
          weak.add((lesson: lesson, item: item));
        }
        if (bookmarks.contains(
          QaidaProgressHiveDataSource.bookmarkKey(lesson.lessonId, item.itemId),
        )) {
          starred.add((lesson: lesson, item: item));
        }
      }
    }

    if (mounted) {
      setState(() {
        _stats = stats;
        _allLessons = loaded;
        _weakItems = weak;
        _bookmarkedItems = starred;
        _loading = false;
      });
    }
  }

  Future<void> _playItem(QaidaLesson lesson, QaidaItem item) async {
    final manifest = await _manifestDs.getLessonManifest(
      lesson.lessonId,
      trackId: lesson.trackId,
    );
    await _audioEngine.playItem(
      trackId: lesson.trackId,
      lessonId: lesson.lessonId,
      itemId: item.itemId,
      audioUrl: manifest[item.itemId]?.url,
      version: manifest[item.itemId]?.version ?? 1,
    );
    await _hiveDs.recordPracticeActivity(itemsIncrement: 1);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final scriptType = context.watch<AppPreferencesCubit>().state.scriptType;
    final arabicFont = qaidaArabicFontFamily(scriptType);

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: p.emerald))
            : RefreshIndicator(
                color: p.emerald,
                onRefresh: _loadData,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                  children: [
                    Text(
                      l10n.practiceHubTitle,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      l10n.practiceHubSubtitle,
                      style: TextStyle(fontSize: 12.5, color: p.mutedInk),
                    ),
                    const Gap(16),

                    // Streak & Daily Goal Card
                    _DailyGoalCard(stats: _stats),
                    const Gap(18),

                    // Letter Tracing Card
                    MushafCard(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LetterTracingScreen(
                              items: LetterTracingScreen.defaultAlphabetItems,
                              scriptType: scriptType,
                            ),
                          ),
                        );
                      },
                      padding: const EdgeInsets.all(16),
                      backgroundColor: p.goldSoft.withValues(alpha: 0.5),
                      accentColor: p.gold,
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: p.gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              FluentIcons.pen_sparkle_24_filled,
                              color: p.gold,
                              size: 24,
                            ),
                          ),
                          const Gap(14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.letterTracingTitle,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: p.ink,
                                  ),
                                ),
                                const Gap(2),
                                Text(
                                  l10n.letterTracingSubtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: p.mutedInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            FluentIcons.chevron_right_20_regular,
                            color: p.gold,
                          ),
                        ],
                      ),
                    ),
                    const Gap(22),

                    // Weak Items Section
                    SectionHeader(
                      title: l10n.needsRevisionHeader(_weakItems.length),
                      subtitle: l10n.needsRevisionSubtitle,
                      padding: EdgeInsets.zero,
                    ),
                    const Gap(10),
                    if (_weakItems.isEmpty)
                      MushafCard(
                        backgroundColor: p.recessed.withValues(alpha: 0.45),
                        child: Row(
                          children: [
                            Icon(
                              FluentIcons.checkmark_starburst_20_filled,
                              color: p.success,
                            ),
                            const Gap(10),
                            Expanded(
                              child: Text(
                                l10n.noWeakItemsMsg,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: p.mutedInk,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SizedBox(
                        height: 112,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _weakItems.length,
                          separatorBuilder: (_, __) => const Gap(10),
                          itemBuilder: (context, index) {
                            final pair = _weakItems[index];
                            return SizedBox(
                              width: 102,
                              child: MushafCard(
                                padding: const EdgeInsets.all(10),
                                accentColor: p.tajweedHeavy,
                                onTap: () => _playItem(pair.lesson, pair.item),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      qaidaArabicText(pair.item, scriptType),
                                      textDirection: TextDirection.rtl,
                                      style: TextStyle(
                                        fontFamily: arabicFont,
                                        fontSize: 30,
                                        color: p.tajweedHeavy,
                                      ),
                                    ),
                                    const Gap(4),
                                    Text(
                                      pair.item.localizedTransliteration(l10n),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const Gap(22),

                    // Bookmarks Section
                    SectionHeader(
                      title: l10n.savedBookmarksHeader(_bookmarkedItems.length),
                      subtitle: l10n.savedBookmarksSubtitle,
                      padding: EdgeInsets.zero,
                    ),
                    const Gap(10),
                    if (_bookmarkedItems.isEmpty)
                      MushafCard(
                        backgroundColor: p.recessed.withValues(alpha: 0.45),
                        child: Text(
                          l10n.noBookmarksMsg,
                          style: TextStyle(fontSize: 13, color: p.mutedInk),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _bookmarkedItems.map((pair) {
                          return SizedBox(
                            width: 100,
                            child: MushafCard(
                              padding: const EdgeInsets.all(10),
                              onTap: () => _playItem(pair.lesson, pair.item),
                              child: Column(
                                children: [
                                  Text(
                                    qaidaArabicText(pair.item, scriptType),
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontFamily: arabicFont,
                                      fontSize: 28,
                                      color: p.emerald,
                                    ),
                                  ),
                                  const Gap(4),
                                  Text(
                                    pair.item.localizedTransliteration(l10n),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    const Gap(22),

                    // Quick Quiz Launcher
                    SectionHeader(
                      title: l10n.chapterQuizzesTitle,
                      subtitle: l10n.chapterQuizzesSubtitle,
                      padding: EdgeInsets.zero,
                    ),
                    const Gap(10),
                    ..._allLessons.take(6).map((lesson) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MushafCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          onTap: () async {
                            final manifest = await _manifestDs.getLessonManifest(
                              lesson.lessonId,
                              trackId: lesson.trackId,
                            );
                            if (context.mounted) {
                              Navigator.of(context)
                                  .push(
                                    MaterialPageRoute(
                                      builder: (_) => QaidaQuizScreen(
                                        lesson: lesson,
                                        manifest: manifest,
                                      ),
                                    ),
                                  )
                                  .then((_) => _loadData());
                            }
                          },
                          child: Row(
                            children: [
                              AyahMedallion(number: lesson.order, size: 38),
                              const Gap(12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lesson.localizedTitle(l10n),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: p.ink,
                                      ),
                                    ),
                                    Text(
                                      lesson.trackId == "nadiatul"
                                          ? l10n.trackNadiatul
                                          : l10n.trackNoorani,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: p.mutedInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                FluentIcons.quiz_new_20_regular,
                                color: p.emerald,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
      ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  final LearningStats stats;

  const _DailyGoalCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final ratio = stats.dailyGoal > 0
        ? (stats.todayPracticedCount / stats.dailyGoal).clamp(0.0, 1.0)
        : 0.0;

    return MushafCard(
      backgroundColor: p.emeraldSoft.withValues(alpha: 0.65),
      accentColor: p.emerald,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_fire_department_rounded, color: p.gold, size: 24),
              const Gap(8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.streakDaysCount(stats.streakDays),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                        color: p.ink,
                      ),
                    ),
                    Text(
                      l10n.todayPracticeCount(
                        stats.todayPracticedCount,
                        stats.dailyGoal,
                      ),
                      style: TextStyle(fontSize: 12, color: p.mutedInk),
                    ),
                  ],
                ),
              ),
              Text(
                l10n.quizzesCount(stats.totalQuizzesCompleted),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: p.emerald,
                ),
              ),
            ],
          ),
          const Gap(12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: p.paper,
              valueColor: AlwaysStoppedAnimation<Color>(p.emerald),
            ),
          ),
        ],
      ),
    );
  }
}
