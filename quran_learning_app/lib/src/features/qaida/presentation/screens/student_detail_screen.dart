import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_teacher_local_ds.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/sabak_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/student_profile.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/classroom_board_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_lesson_screen.dart";

/// Individual student profile, live Sabak launcher, and Sabak history log.
class StudentDetailScreen extends StatefulWidget {
  final StudentProfile student;

  const StudentDetailScreen({super.key, required this.student});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  final QaidaTeacherLocalDataSource _teacherDs =
      getIt<QaidaTeacherLocalDataSource>();
  final QaidaCurriculumLocalDataSource _localDs =
      getIt<QaidaCurriculumLocalDataSource>();
  final QaidaManifestRemoteDataSource _manifestDs =
      getIt<QaidaManifestRemoteDataSource>();

  late StudentProfile _student;
  List<SabakEntry> _logs = [];
  List<QaidaLesson> _trackLessons = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _student = widget.student;
    _reload();
  }

  Future<void> _reload() async {
    final fresh = await _teacherDs.getStudent(_student.id);
    final logs = await _teacherDs.getSabakLogs(_student.id);
    final tracks = await _localDs.getTracks();
    final track = tracks.firstWhere(
      (t) => t.trackId == _student.trackId,
      orElse: () => tracks.first,
    );
    final List<QaidaLesson> lessons = [];
    for (final file in track.lessonFileNames) {
      try {
        lessons.add(
          await _localDs.getLessonDetail(
            trackId: track.trackId,
            lessonFileName: file,
          ),
        );
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        if (fresh != null) _student = fresh;
        _logs = logs;
        _trackLessons = lessons;
        _loading = false;
      });
    }
  }

  QaidaLesson? get _currentLesson {
    if (_trackLessons.isEmpty) return null;
    return _trackLessons.firstWhere(
      (l) => l.lessonId == _student.currentLessonId,
      orElse: () => _trackLessons.first,
    );
  }

  Future<void> _addManualSabakNote() async {
    if (_trackLessons.isEmpty) return;
    final l10n = context.l10n;
    QaidaLesson selectedLesson = _currentLesson ?? _trackLessons.first;
    int rating = 5;
    String notes = "";

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(l10n.newSabakNoteTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedLesson.lessonId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.chooseLessonField),
                  items: _trackLessons
                      .map(
                        (l) => DropdownMenuItem<String>(
                          value: l.lessonId,
                          child: Text(
                            l10n.lessonOptionLabel(
                              l.order,
                              l.localizedTitle(l10n),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setS(() {
                        selectedLesson = _trackLessons.firstWhere(
                          (l) => l.lessonId == val,
                        );
                      });
                    }
                  },
                ),
                const Gap(12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (i) => IconButton(
                      onPressed: () => setS(() => rating = i + 1),
                      icon: Icon(
                        i < rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: context.palette.gold,
                      ),
                    ),
                  ),
                ),
                const Gap(8),
                TextFormField(
                  maxLines: 3,
                  onChanged: (v) => notes = v,
                  decoration: InputDecoration(
                    labelText: l10n.teacherCommentLabel,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.saveShort),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      await _teacherDs.addSabakLog(
        SabakEntry(
          id: "sabak_${DateTime.now().millisecondsSinceEpoch}",
          studentId: _student.id,
          lessonId: selectedLesson.lessonId,
          lessonTitleBn: selectedLesson.titleBn,
          lessonTitleEn: selectedLesson.titleEn,
          rating: rating,
          notes: notes.trim(),
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final lesson = _currentLesson;

    return Scaffold(
      appBar: AppBar(
        title: Text(_student.name),
        actions: [
          IconButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.deleteStudentTitle),
                  content: Text(l10n.deleteStudentConfirm(_student.name)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: FilledButton.styleFrom(backgroundColor: p.danger),
                      child: Text(l10n.deleteBtn),
                    ),
                  ],
                ),
              );
              if (confirm == true && mounted) {
                await _teacherDs.deleteStudent(_student.id);
                if (mounted) Navigator.of(context).pop();
              }
            },
            icon: Icon(FluentIcons.delete_24_regular, color: p.danger),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: p.emerald))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                MushafCard(
                  backgroundColor: p.emeraldSoft.withValues(alpha: 0.55),
                  accentColor: p.emerald,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _student.trackId == "nadiatul"
                            ? l10n.trackNadiatul
                            : l10n.trackNoorani,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.emerald,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        lesson != null
                            ? l10n.currentLessonLabel(
                                lesson.order,
                                lesson.localizedTitle(l10n),
                              )
                            : l10n.selectLesson,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: p.ink,
                        ),
                      ),
                      const Gap(10),
                      Row(
                        children: [
                          TajweedRulePill(
                            label: l10n
                                .masteredColon(_student.masteredItemIds.length),
                            color: p.success,
                          ),
                          const Gap(8),
                          TajweedRulePill(
                            label: l10n
                                .revisionColon(_student.revisionItemIds.length),
                            color: p.warning,
                          ),
                        ],
                      ),
                      if (lesson != null) ...[
                        const Gap(14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () {
                                  Navigator.of(context)
                                      .push(
                                        MaterialPageRoute(
                                          builder: (_) => QaidaLessonScreen(
                                            lesson: lesson,
                                            teachingStudent: _student,
                                          ),
                                        ),
                                      )
                                      .then((_) => _reload());
                                },
                                icon: const Icon(
                                  FluentIcons.book_open_20_filled,
                                  size: 18,
                                ),
                                label: Text(l10n.startLesson),
                              ),
                            ),
                            const Gap(8),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final manifest =
                                    await _manifestDs.getLessonManifest(
                                  lesson.lessonId,
                                  trackId: lesson.trackId,
                                );
                                if (context.mounted) {
                                  Navigator.of(context)
                                      .push(
                                        MaterialPageRoute(
                                          builder: (_) => ClassroomBoardScreen(
                                            lesson: lesson,
                                            manifest: manifest,
                                            student: _student,
                                          ),
                                        ),
                                      )
                                      .then((_) => _reload());
                                }
                              },
                              icon: const Icon(
                                FluentIcons.whiteboard_20_regular,
                                size: 18,
                              ),
                              label: Text(l10n.boardBtn),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Gap(20),
                SectionHeader(
                  title: l10n.sabakHistory(_logs.length),
                  padding: EdgeInsets.zero,
                  trailing: TextButton.icon(
                    onPressed: _addManualSabakNote,
                    icon: const Icon(FluentIcons.add_16_regular, size: 16),
                    label: Text(l10n.newNote),
                  ),
                ),
                const Gap(10),
                if (_logs.isEmpty)
                  MushafCard(
                    backgroundColor: p.recessed.withValues(alpha: 0.45),
                    child: Text(
                      l10n.noSabakNotes,
                      style: TextStyle(color: p.mutedInk),
                    ),
                  )
                else
                  ..._logs.map((log) {
                    final dt =
                        DateTime.fromMillisecondsSinceEpoch(log.createdAt);
                    final dateStr =
                        "${l10n.digits(dt.day)}/${l10n.digits(dt.month)}/${l10n.digits(dt.year)}";
                    final matchedLesson = _trackLessons
                        .where((l) => l.lessonId == log.lessonId)
                        .firstOrNull;
                    final titleText = matchedLesson != null
                        ? matchedLesson.localizedTitle(l10n)
                        : log.localizedLessonTitle(l10n);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: MushafCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    titleText,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: p.ink,
                                    ),
                                  ),
                                ),
                                Text(
                                  dateStr,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: p.mutedInk,
                                  ),
                                ),
                              ],
                            ),
                            const Gap(6),
                            Row(
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  i < log.rating
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 16,
                                  color: i < log.rating ? p.gold : p.border,
                                ),
                              ),
                            ),
                            if (log.notes.isNotEmpty) ...[
                              const Gap(6),
                              Text(
                                log.notes,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: p.mutedInk,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
