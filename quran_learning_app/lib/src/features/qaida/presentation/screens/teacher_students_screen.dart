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
import "package:quran_learning/src/features/qaida/domain/entities/student_profile.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/classroom_board_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/student_detail_screen.dart";

/// Teacher / Ustad Workspace (Tab 2 in Teacher Mode):
/// Quick Classroom Board Launcher + 100% Local Student Roster & Sabak Logs.
class TeacherStudentsScreen extends StatefulWidget {
  const TeacherStudentsScreen({super.key});

  @override
  State<TeacherStudentsScreen> createState() => _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState extends State<TeacherStudentsScreen> {
  final QaidaTeacherLocalDataSource _teacherDs =
      getIt<QaidaTeacherLocalDataSource>();
  final QaidaCurriculumLocalDataSource _localDs =
      getIt<QaidaCurriculumLocalDataSource>();
  final QaidaManifestRemoteDataSource _manifestDs =
      getIt<QaidaManifestRemoteDataSource>();

  List<StudentProfile> _students = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final list = await _teacherDs.getStudents();
    if (mounted) {
      setState(() {
        _students = list;
        _loading = false;
      });
    }
  }

  Future<void> _openAddStudentSheet() async {
    final nameCtrl = TextEditingController();
    String selectedTrack = "noorani";

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "নতুন শিক্ষার্থী যোগ করুন",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: ctx.palette.ink,
                ),
              ),
              const Gap(14),
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: "শিক্ষার্থীর নাম *",
                  hintText: "যেমন: আব্দুর রহমান",
                ),
              ),
              const Gap(12),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text("নূরানী কায়দা")),
                      selected: selectedTrack == "noorani",
                      onSelected: (_) => setS(() => selectedTrack = "noorani"),
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text("নাদিয়াতুল কায়দা")),
                      selected: selectedTrack == "nadiatul",
                      onSelected: (_) => setS(() => selectedTrack = "nadiatul"),
                    ),
                  ),
                ],
              ),
              const Gap(18),
              FilledButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isNotEmpty) {
                    Navigator.of(ctx).pop(true);
                  }
                },
                child: const Text("তালিকায় যোগ করুন"),
              ),
            ],
          ),
        ),
      ),
    );

    if (added == true && nameCtrl.text.trim().isNotEmpty) {
      final now = DateTime.now().millisecondsSinceEpoch;
      await _teacherDs.saveStudent(
        StudentProfile(
          id: "student_$now",
          name: nameCtrl.text.trim(),
          avatarIndex: _students.length % 4,
          trackId: selectedTrack,
          currentLessonId: "${selectedTrack}_l01",
          createdAt: now,
          updatedAt: now,
        ),
      );
      _loadStudents();
    }
    nameCtrl.dispose();
  }

  Future<void> _launchQuickBoard() async {
    final tracks = await _localDs.getTracks();
    final List<QaidaLesson> allLessons = [];
    for (final t in tracks) {
      for (final f in t.lessonFileNames) {
        try {
          allLessons.add(
            await _localDs.getLessonDetail(
              trackId: t.trackId,
              lessonFileName: f,
            ),
          );
        } catch (_) {}
      }
    }
    if (!mounted || allLessons.isEmpty) return;

    final chosen = await showModalBottomSheet<QaidaLesson>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: allLessons.length,
          itemBuilder: (ctx, i) {
            final l = allLessons[i];
            return ListTile(
              leading: AyahMedallion(number: l.order, size: 36),
              title: Text(l.titleBn),
              subtitle: Text(
                l.trackId == "nadiatul" ? "নাদিয়াতুল কায়দা" : "নূরানী কায়দা",
              ),
              onTap: () => Navigator.of(ctx).pop(l),
            );
          },
        ),
      ),
    );

    if (chosen != null && mounted) {
      final manifest = await _manifestDs.getLessonManifest(
        chosen.lessonId,
        trackId: chosen.trackId,
      );
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                ClassroomBoardScreen(lesson: chosen, manifest: manifest),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddStudentSheet,
        backgroundColor: p.emerald,
        foregroundColor: p.paper,
        icon: const Icon(FluentIcons.person_add_20_filled),
        label: const Text("নতুন শিক্ষার্থী"),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: p.emerald))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                children: [
                  Text(
                    "উস্তাদ পাঠদান ও শিক্ষার্থী তালিকা",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: p.ink,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    "সব তথ্য আপনার ডিভাইসে অফলাইনে সংরক্ষিত থাকে",
                    style: TextStyle(fontSize: 12.5, color: p.mutedInk),
                  ),
                  const Gap(16),
                  MushafCard(
                    onTap: _launchQuickBoard,
                    backgroundColor: p.emeraldSoft.withValues(alpha: 0.65),
                    accentColor: p.emerald,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: p.emerald.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            FluentIcons.whiteboard_24_filled,
                            color: p.emerald,
                          ),
                        ),
                        const Gap(14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "ক্লাসরুম বোর্ড খুলুন",
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15.5,
                                  color: p.ink,
                                ),
                              ),
                              Text(
                                "বড় হরফ ও কলম দিয়ে সরাসরি বোর্ডে পড়ান",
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
                          color: p.emerald,
                        ),
                      ],
                    ),
                  ),
                  const Gap(22),
                  SectionHeader(
                    title:
                        "শিক্ষার্থী (${BanglaNumeralHelper.toBanglaDigits(_students.length)}জন)",
                    padding: EdgeInsets.zero,
                  ),
                  const Gap(10),
                  if (_students.isEmpty)
                    MushafCard(
                      backgroundColor: p.recessed.withValues(alpha: 0.45),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            FluentIcons.people_community_24_regular,
                            size: 36,
                            color: p.mutedInk,
                          ),
                          const Gap(10),
                          Text(
                            "এখনো কোনো শিক্ষার্থী যোগ করা হয়নি",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: p.ink,
                            ),
                          ),
                          const Gap(4),
                          Text(
                            "প্রতিটি শিক্ষার্থীর সবক, দুর্বল হরফ ও অগ্রগতি ট্র্যাক করতে নিচের বাটন থেকে যোগ করুন।",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: p.mutedInk),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._students.map((s) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MushafCard(
                          onTap: () {
                            Navigator.of(context)
                                .push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        StudentDetailScreen(student: s),
                                  ),
                                )
                                .then((_) => _loadStudents());
                          },
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: p.goldSoft,
                                child: Text(
                                  s.name.characters.first,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: p.gold,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              const Gap(14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                        color: p.ink,
                                      ),
                                    ),
                                    const Gap(2),
                                    Text(
                                      "${s.trackId == 'nadiatul' ? 'নাদিয়াতুল' : 'নূরানী'} · পারদর্শী ${BanglaNumeralHelper.toBanglaDigits(s.masteredItemIds.length)}টি",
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
                                color: p.mutedInk,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
      ),
    );
  }
}
