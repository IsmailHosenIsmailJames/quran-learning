import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_teacher_local_ds.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/sabak_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/student_profile.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/audio_teacher_selector_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/classroom_board_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_quiz_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/add_lesson_item_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/admin_audio_upload_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_compound_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_contrast_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_page_grid_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_recitation_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_tajweed_rules_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/makhraj_detail_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/qaida_playback_bar.dart";

class QaidaLessonScreen extends StatelessWidget {
  final QaidaLesson lesson;
  final StudentProfile? teachingStudent;
  final String? overrideReciterId;
  final String? overrideReciterName;

  const QaidaLessonScreen({
    super.key,
    required this.lesson,
    this.teachingStudent,
    this.overrideReciterId,
    this.overrideReciterName,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<QaidaLessonCubit>()
            ..initLesson(
              lesson,
              overrideReciterId: overrideReciterId,
              overrideReciterName: overrideReciterName,
            ),
        ),
        BlocProvider(
          create: (_) => getIt<QaidaAdminCubit>(),
        ),
      ],
      child: _QaidaLessonView(teachingStudent: teachingStudent),
    );
  }
}

class _QaidaLessonView extends StatefulWidget {
  final StudentProfile? teachingStudent;

  const _QaidaLessonView({this.teachingStudent});

  @override
  State<_QaidaLessonView> createState() => _QaidaLessonViewState();
}

class _QaidaLessonViewState extends State<_QaidaLessonView> {
  bool _ruleExpanded = false;
  StudentProfile? _activeStudent;

  @override
  void initState() {
    super.initState();
    _activeStudent = widget.teachingStudent;
  }

  Future<void> _markStudentItem(
    QaidaLesson lesson,
    QaidaItem item,
    bool mastered,
  ) async {
    final s = _activeStudent;
    if (s == null) return;
    final updated =
        await getIt<QaidaTeacherLocalDataSource>().markStudentItemStatus(
      studentId: s.id,
      itemKey: "${lesson.lessonId}::${item.itemId}",
      mastered: mastered,
    );
    if (mounted && updated != null) {
      setState(() => _activeStudent = updated);
    }
  }

  Future<void> _saveSabakLog(QaidaLesson lesson) async {
    final s = _activeStudent;
    if (s == null) return;
    final l10n = context.l10n;

    int rating = 5;
    String notes = "";
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.saveSabakDialogTitle(s.name)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.lessonLabel(lesson.localizedTitle(l10n)),
                style: TextStyle(
                  fontSize: 13,
                  color: context.palette.mutedInk,
                ),
              ),
              const Gap(12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => IconButton(
                    onPressed: () => setDialogState(() => rating = i + 1),
                    icon: Icon(
                      i < rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: context.palette.gold,
                      size: 30,
                    ),
                  ),
                ),
              ),
              const Gap(8),
              TextFormField(
                maxLines: 3,
                onChanged: (v) => notes = v,
                decoration: InputDecoration(
                  labelText: l10n.teacherNotesNextGoal,
                  hintText: l10n.teacherNotesHint,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.saveBtn),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final entry = SabakEntry(
        id: "sabak_${DateTime.now().millisecondsSinceEpoch}",
        studentId: s.id,
        lessonId: lesson.lessonId,
        lessonTitleBn: lesson.titleBn,
        lessonTitleEn: lesson.titleEn,
        rating: rating,
        notes: notes.trim(),
        masteredCount: s.masteredItemIds
            .where((k) => k.startsWith("${lesson.lessonId}::"))
            .length,
        revisionCount: s.revisionItemIds
            .where((k) => k.startsWith("${lesson.lessonId}::"))
            .length,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );
      await getIt<QaidaTeacherLocalDataSource>().addSabakLog(entry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.sabakSavedSuccess)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final prefs = context.watch<AppPreferencesCubit>().state;
    final adminState = context.watch<QaidaAdminCubit>().state;

    return BlocBuilder<QaidaLessonCubit, QaidaLessonState>(
      builder: (context, state) {
        final lesson = state.lesson;
        if (lesson == null || state.isLoading) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator(color: p.emerald)),
          );
        }

        final cubit = context.read<QaidaLessonCubit>();
        final adminCubit = context.read<QaidaAdminCubit>();
        final effectiveStudio = prefs.isTeacherMode && adminState.isStudioMode;
        final trackLabel = lesson.trackId == "nadiatul"
            ? l10n.trackNadiatul
            : l10n.trackNoorani;
        final ruleSummary = lesson.localizedRuleSummary(l10n);

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 4,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  lesson.localizedTitle(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: p.ink,
                  ),
                ),
                Text(
                  l10n.lessonTrackSubtitle(lesson.order, trackLabel),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: p.mutedInk,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ClassroomBoardScreen(
                        lesson: lesson,
                        manifest: state.manifest,
                        student: _activeStudent,
                      ),
                    ),
                  );
                },
                icon: Icon(
                  prefs.isTeacherMode
                      ? FluentIcons.whiteboard_24_regular
                      : FluentIcons.full_screen_maximize_24_regular,
                ),
                tooltip: prefs.isTeacherMode
                    ? l10n.classroomBoard
                    : l10n.focusMode,
              ),
              if (prefs.isTeacherMode)
                IconButton(
                  onPressed: () => _showUstadToolsSheet(
                    context,
                    lesson,
                    cubit,
                    adminCubit,
                    state,
                  ),
                  icon: Icon(
                    effectiveStudio
                        ? FluentIcons.mic_sparkle_24_filled
                        : FluentIcons.wrench_24_regular,
                    color: effectiveStudio ? p.gold : null,
                  ),
                  tooltip: l10n.ustadTools,
                )
              else if (state.isDownloading)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      value: state.downloadProgress > 0
                          ? state.downloadProgress
                          : null,
                      strokeWidth: 2.2,
                      color: p.emerald,
                    ),
                  ),
                )
              else
                IconButton(
                  onPressed: cubit.downloadLessonAudio,
                  icon: Icon(
                    state.isFullyDownloaded
                        ? FluentIcons.checkmark_circle_24_filled
                        : FluentIcons.arrow_download_24_regular,
                    color: state.isFullyDownloaded ? p.success : null,
                  ),
                  tooltip: state.isFullyDownloaded
                      ? l10n.offlineAudioReady
                      : l10n.downloadLessonAudio,
                ),
              IconButton(
                onPressed: () => _showDisplaySettingsSheet(context, cubit, state),
                icon: const Icon(FluentIcons.text_font_size_24_regular),
                tooltip: l10n.lessonAndScriptSettings,
              ),
            ],
          ),
          bottomNavigationBar: QaidaPlaybackBar(
            isSequencePlaying: state.isSequencePlaying,
            speed: state.playbackSpeed,
            repeatCount: state.repeatCount,
            onToggleAutoPlay: cubit.toggleAutoPlaySequence,
            onSpeedChanged: (s) {
              cubit.setSpeed(s);
              context.read<AppPreferencesCubit>().setPlaybackSpeed(s);
            },
            onRepeatCountChanged: cubit.setRepeatCount,
            onStartQuizTap: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (_) => QaidaQuizScreen(
                        lesson: lesson,
                        manifest: state.manifest,
                      ),
                    ),
                  )
                  .then((_) => cubit.refreshProgress());
            },
          ),
          floatingActionButton: effectiveStudio &&
                  getIt<QaidaProgressHiveDataSource>().getActiveUserRoleSync() !=
                      "teacher"
              ? FloatingActionButton.extended(
                  onPressed: () {
                    AddLessonItemSheet.show(
                      context: context,
                      trackId: lesson.trackId,
                      lesson: lesson,
                    );
                  },
                  backgroundColor: p.gold,
                  foregroundColor: p.paper,
                  icon: const Icon(FluentIcons.add_circle_24_filled),
                  label: Text(l10n.newWord),
                )
              : null,
          body: ResponsiveCenter(
            maxWidth: 920,
            child: Column(
              children: [
              if (_activeStudent != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: p.goldSoft,
                    border: Border(bottom: BorderSide(color: p.border)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        FluentIcons.hat_graduation_20_filled,
                        size: 18,
                        color: p.gold,
                      ),
                      const Gap(8),
                      Expanded(
                        child: Text(
                          l10n.studentLabel(_activeStudent!.name),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: p.ink,
                          ),
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: () => _saveSabakLog(lesson),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(
                          l10n.saveSabak,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              if (!prefs.isTeacherMode)
                InkWell(
                  onTap: () async {
                    final result = await Navigator.of(context)
                        .push<AudioTeacherSelectionResult>(
                      MaterialPageRoute(
                        builder: (_) => AudioTeacherSelectorScreen(
                          trackId: lesson.trackId,
                          lessonId: lesson.lessonId,
                          lessonTitle: lesson.localizedTitle(l10n),
                        ),
                      ),
                    );
                    if (result != null && context.mounted) {
                      final nextPrefs = context.read<AppPreferencesCubit>().state;
                      final targetId = nextPrefs.effectiveReciterIdForLesson(
                        lesson.lessonId,
                      );
                      await cubit.switchReciter(
                        reciterId: targetId,
                        isOverride: nextPrefs.lessonReciterOverrides
                            .containsKey(lesson.lessonId),
                        reciterMeta: result.reciter,
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: p.recessed.withValues(alpha: 0.7),
                      border: Border(bottom: BorderSide(color: p.border)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          FluentIcons.person_voice_20_filled,
                          size: 17,
                          color: p.emerald,
                        ),
                        const Gap(8),
                        Expanded(
                          child: Text(
                            () {
                              final meta = prefs.resolveReciterMeta(
                                state.activeReciterId,
                              );
                              final teacherName = state.activeReciterId == "default"
                                  ? l10n.officialDefaultQari
                                  : (state.activeReciterName ??
                                      meta?.displayName(
                                        preferEnglish: !l10n.isBangla,
                                      ) ??
                                      state.activeReciterId);
                              return "${l10n.audioTeacherPillPrefix}: $teacherName";
                            }(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: p.ink,
                            ),
                          ),
                        ),
                        if (state.isLessonReciterOverride)
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: p.goldSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              l10n.thisLessonOverrideBadge,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: p.gold,
                              ),
                            ),
                          ),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: p.mutedInk,
                        ),
                      ],
                    ),
                  ),
                ),
              if (effectiveStudio)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: p.goldSoft.withValues(alpha: 0.7),
                    border: Border(bottom: BorderSide(color: p.border)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        FluentIcons.mic_sparkle_20_filled,
                        size: 18,
                        color: p.gold,
                      ),
                      const Gap(8),
                      Text(
                        l10n.audioStudioActive,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: p.ink,
                        ),
                      ),
                      const Spacer(),
                      FilterChip(
                        label: Text(
                          l10n.missingAudioFilter,
                          style: const TextStyle(fontSize: 11),
                        ),
                        selected: adminState.showMissingOnly,
                        onSelected: (_) => adminCubit.toggleShowMissingOnly(),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _buildUnifiedLessonView(
                  context: context,
                  lesson: lesson,
                  state: state,
                  cubit: cubit,
                  adminCubit: adminCubit,
                  isStudioMode: effectiveStudio,
                  showMissingOnly: adminState.showMissingOnly,
                  topSlivers: [
                    if (ruleSummary != null && ruleSummary.isNotEmpty)
                      SliverToBoxAdapter(
                        child: InkWell(
                          onTap: () =>
                              setState(() => _ruleExpanded = !_ruleExpanded),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: p.emeraldSoft.withValues(alpha: 0.55),
                              border:
                                  Border(bottom: BorderSide(color: p.border)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  FluentIcons.lightbulb_20_regular,
                                  size: 18,
                                  color: p.emerald,
                                ),
                                const Gap(8),
                                Expanded(
                                  child: Text(
                                    ruleSummary,
                                    maxLines: _ruleExpanded ? 10 : 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.4,
                                      color: p.ink,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const Gap(6),
                                Icon(
                                  _ruleExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: p.emerald,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUnifiedLessonView({
    required BuildContext context,
    required QaidaLesson lesson,
    required QaidaLessonState state,
    required QaidaLessonCubit cubit,
    required QaidaAdminCubit adminCubit,
    required bool isStudioMode,
    required bool showMissingOnly,
    List<Widget> topSlivers = const [],
  }) {
    final config = LessonViewConfig(
      lesson: lesson,
      state: state,
      cubit: cubit,
      adminCubit: adminCubit,
      isStudioMode: isStudioMode,
      showMissingOnly: showMissingOnly,
      activeStudent: _activeStudent,
      topSlivers: topSlivers,
      onItemTap: (item) => cubit.playItem(item),
      onItemLongPress: (item) {
        MakhrajDetailSheet.show(
          context: context,
          item: item,
          scriptType: state.scriptType,
          onPlayAudio: () => cubit.playItem(item),
          onPlaySlowAudio: () => cubit.playItem(item, temporarySpeed: 0.7),
          lesson: lesson,
          trackId: lesson.trackId,
        );
      },
      onAdminRecordTap: (item) {
        AdminAudioUploadSheet.show(
          context: context,
          adminCubit: adminCubit,
          trackId: lesson.trackId,
          lessonId: lesson.lessonId,
          allItems: lesson.items,
          initialIndex: lesson.items.indexOf(item),
          manifest: state.manifest,
          onUploadSuccess: () => cubit.refreshManifest(),
        );
      },
      onMarkStudentItem: (item, mastered) =>
          _markStudentItem(lesson, item, mastered),
    );

    switch (lesson.lessonType) {
      case "compound_deconstruction":
        return QaidaCompoundView(config: config);
      case "similar_sounds_comparison":
        return QaidaContrastView(config: config);
      case "advanced_madd":
      case "nun_sakin_rules":
      case "meem_sakin_rules":
      case "raa_rules":
      case "waqf_simulator":
        return QaidaTajweedRulesView(config: config);
      case "surah_recitation":
        return QaidaRecitationView(config: config);
      case "alphabet_grid":
      case "vowel_drill":
      case "madd_leen_meter":
      case "qalqalah_bounce":
      case "tashdid_rhythm":
      default:
        return QaidaPageGridView(config: config);
    }
  }

  void _showDisplaySettingsSheet(
    BuildContext context,
    QaidaLessonCubit cubit,
    QaidaLessonState state,
  ) {
    final prefsCubit = context.read<AppPreferencesCubit>();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: cubit,
        child: BlocBuilder<QaidaLessonCubit, QaidaLessonState>(
          builder: (ctx, liveState) {
            final p = ctx.palette;
            final l10n = ctx.l10n;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.lessonDisplaySettings,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                    ),
                    const Gap(14),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: Center(child: Text(l10n.indopakScript)),
                            selected: liveState.scriptType == "indopak",
                            onSelected: (_) {
                              cubit.setScript("indopak");
                              prefsCubit.setScriptType("indopak");
                            },
                          ),
                        ),
                        const Gap(10),
                        Expanded(
                          child: ChoiceChip(
                            label: Center(child: Text(l10n.uthmaniScript)),
                            selected: liveState.scriptType == "uthmani",
                            onSelected: (_) {
                              cubit.setScript("uthmani");
                              prefsCubit.setScriptType("uthmani");
                            },
                          ),
                        ),
                      ],
                    ),
                    const Gap(10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.showTransliteration),
                      value: liveState.showTransliteration,
                      onChanged: (v) {
                        cubit.toggleTransliteration();
                        prefsCubit.setShowTransliteration(v);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.showTajweedColors),
                      value: liveState.showTajweedColors,
                      onChanged: (v) {
                        cubit.toggleTajweedColors();
                        prefsCubit.setShowTajweedColors(v);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showUstadToolsSheet(
    BuildContext context,
    QaidaLesson lesson,
    QaidaLessonCubit cubit,
    QaidaAdminCubit adminCubit,
    QaidaLessonState lessonState,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: adminCubit),
        ],
        child: Builder(
          builder: (ctx) {
            final p = ctx.palette;
            final l10n = ctx.l10n;
            final liveLessonState = ctx.watch<QaidaLessonCubit>().state;
            final liveAdminState = ctx.watch<QaidaAdminCubit>().state;

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.ustadTools,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                    ),
                    const Gap(4),
                    Text(
                      lesson.localizedTitle(l10n),
                      style: TextStyle(fontSize: 12, color: p.mutedInk),
                    ),
                    const Gap(14),
                    MushafCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      backgroundColor: liveAdminState.isStudioMode
                          ? p.goldSoft
                          : p.recessed.withValues(alpha: 0.5),
                      accentColor:
                          liveAdminState.isStudioMode ? p.gold : p.border,
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          FluentIcons.mic_sparkle_24_filled,
                          color:
                              liveAdminState.isStudioMode ? p.gold : p.mutedInk,
                        ),
                        title: Text(
                          l10n.audioRecordingStudio,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          l10n.tapLetterToRecord,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        value: liveAdminState.isStudioMode,
                        onChanged: (_) => adminCubit.toggleStudioMode(),
                      ),
                    ),
                    const Gap(10),
                    if (getIt<QaidaProgressHiveDataSource>()
                            .getActiveUserRoleSync() !=
                        "teacher") ...[
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: p.border),
                        ),
                        leading: Icon(
                          FluentIcons.add_circle_24_regular,
                          color: p.gold,
                        ),
                        title: Text(
                          l10n.addNewWordAndMakhraj,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          AddLessonItemSheet.show(
                            context: context,
                            trackId: lesson.trackId,
                            lesson: liveLessonState.lesson ?? lesson,
                          );
                        },
                      ),
                      const Gap(10),
                    ],
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: p.border),
                      ),
                      leading: liveLessonState.isDownloading
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                value: liveLessonState.downloadProgress > 0
                                    ? liveLessonState.downloadProgress
                                    : null,
                                strokeWidth: 2.2,
                                color: p.emerald,
                              ),
                            )
                          : Icon(
                              liveLessonState.isFullyDownloaded
                                  ? FluentIcons.checkmark_circle_24_filled
                                  : FluentIcons.arrow_download_24_regular,
                              color: liveLessonState.isFullyDownloaded
                                  ? p.success
                                  : p.emerald,
                            ),
                      title: Text(
                        liveLessonState.isFullyDownloaded
                            ? l10n.offlineAudioReady
                            : l10n.downloadLessonAudio,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      onTap: liveLessonState.isDownloading
                          ? null
                          : () {
                              cubit.downloadLessonAudio();
                            },
                    ),
                    const Gap(10),
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: p.border),
                      ),
                      leading: Icon(
                        FluentIcons.whiteboard_24_regular,
                        color: p.emerald,
                      ),
                      title: Text(
                        l10n.openClassroomBoard,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ClassroomBoardScreen(
                              lesson: lesson,
                              manifest: liveLessonState.manifest,
                              student: _activeStudent,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
