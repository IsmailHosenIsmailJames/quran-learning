import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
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
    QaidaLesson selectedLesson = _currentLesson ?? _trackLessons.first;
    int rating = 5;
    final notesCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text("নতুন সবক নোট"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedLesson.lessonId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: "পাঠ নির্বাচন"),
                  items: _trackLessons
                      .map(
                        (l) => DropdownMenuItem<String>(
                          value: l.lessonId,
                          child: Text(
                            "পাঠ ${BanglaNumeralHelper.toBanglaDigits(l.order)}: ${l.titleBn}",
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
                TextField(
                  controller: notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: "উস্তাদের মন্তব্য",
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text("বাতিল"),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text("সংরক্ষণ"),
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
          rating: rating,
          notes: notesCtrl.text.trim(),
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      _reload();
    }
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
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
                  title: const Text("শিক্ষার্থী মুছতে চান?"),
                  content: Text("${_student.name} এবং সব সবক নোট মুছে যাবে।"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text("বাতিল"),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: FilledButton.styleFrom(backgroundColor: p.danger),
                      child: const Text("মুছে ফেলুন"),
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
                            ? "নাদিয়াতুল কায়দা"
                            : "নূরানী কায়দা",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.emerald,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        lesson != null
                            ? "বর্তমান পাঠ: পাঠ ${BanglaNumeralHelper.toBanglaDigits(lesson.order)} — ${lesson.titleBn}"
                            : "পাঠ নির্বাচন করুন",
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
                            label:
                                "পারদর্শী: ${BanglaNumeralHelper.toBanglaDigits(_student.masteredItemIds.length)}",
                            color: p.success,
                          ),
                          const Gap(8),
                          TajweedRulePill(
                            label:
                                "পুনরাবৃত্তি: ${BanglaNumeralHelper.toBanglaDigits(_student.revisionItemIds.length)}",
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
                                label: const Text("সবক শুরু করুন"),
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
                              label: const Text("বোর্ড"),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Gap(20),
                SectionHeader(
                  title:
                      "সবক ইতিহাস (${BanglaNumeralHelper.toBanglaDigits(_logs.length)})",
                  padding: EdgeInsets.zero,
                  trailing: TextButton.icon(
                    onPressed: _addManualSabakNote,
                    icon: const Icon(FluentIcons.add_16_regular, size: 16),
                    label: const Text("নতুন নোট"),
                  ),
                ),
                const Gap(10),
                if (_logs.isEmpty)
                  MushafCard(
                    backgroundColor: p.recessed.withValues(alpha: 0.45),
                    child: Text(
                      "এখনো কোনো সবক নোট সংরক্ষণ করা হয়নি।",
                      style: TextStyle(color: p.mutedInk),
                    ),
                  )
                else
                  ..._logs.map((log) {
                    final dt =
                        DateTime.fromMillisecondsSinceEpoch(log.createdAt);
                    final dateStr =
                        "${BanglaNumeralHelper.toBanglaDigits(dt.day)}/${BanglaNumeralHelper.toBanglaDigits(dt.month)}/${BanglaNumeralHelper.toBanglaDigits(dt.year)}";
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
                                    log.lessonTitleBn,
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
