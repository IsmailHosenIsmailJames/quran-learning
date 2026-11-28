import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_teacher_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/google_teacher_auth_service.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/student_profile.dart";
import "package:quran_learning/src/features/qaida/domain/entities/teacher_workspace_status.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/classroom_board_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_admin_dashboard_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/student_detail_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/teacher_profile_setup_dialog.dart";

/// Teacher / Ustad Workspace (Tab 2 in Teacher Mode):
/// Classroom Board Launcher, Cloud Teacher Sign-In / Join Code & Studio Access,
/// plus 100% Local Student Roster & Sabak Logs.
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
  final QaidaHostBridge _hostBridge = getIt<QaidaHostBridge>();
  final QaidaProgressHiveDataSource _hiveDs =
      getIt<QaidaProgressHiveDataSource>();

  List<StudentProfile> _students = [];
  bool _loading = true;
  TeacherWorkspaceProfile? _workspace;
  bool _loadingWorkspace = false;
  bool _isSigningIn = false;
  String? _workspaceError;

  @override
  void initState() {
    super.initState();
    _loadStudents();
    _loadTeacherWorkspace();
  }

  Future<void> _loadTeacherWorkspace() async {
    final token = _hostBridge.cloudSessionToken?.trim();
    if (token == null || token.isEmpty) {
      if (mounted) {
        setState(() {
          _workspace = null;
          _loadingWorkspace = false;
          _workspaceError = null;
        });
      }
      return;
    }

    setState(() {
      _loadingWorkspace = true;
      _workspaceError = null;
    });
    try {
      final profile = await _manifestDs.getMyTeacherWorkspace(token);
      if (profile.reciter.joinCode != null) {
        await _hiveDs.setActiveTeacherJoinCode(profile.reciter.joinCode);
      }
      if (profile.reciter.name.trim().isNotEmpty) {
        await _hiveDs.setActiveTeacherName(profile.reciter.name);
      }
      if (mounted) {
        setState(() {
          _workspace = profile;
          _loadingWorkspace = false;
          _workspaceError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingWorkspace = false;
          _workspaceError = e.toString().replaceFirst("Exception: ", "");
        });
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isSigningIn) return;
    final l10n = context.l10n;
    setState(() => _isSigningIn = true);
    try {
      final result = await getIt<GoogleTeacherAuthService>().signInWithGoogle();
      if (!mounted || result == null) return;
      await _loadTeacherWorkspace();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.cloudLoginSuccess(result.suggestedName)),
          ),
        );
        if (result.isNewProfile ||
            !_hiveDs.hasConfirmedTeacherNameSync(result.email)) {
          final updated = await TeacherProfileSetupDialog.show(
            context,
            email: result.email,
            initialName: _workspace?.reciter.name ?? result.suggestedName,
            initialQualification:
                _workspace?.reciter.qualification ?? result.reciter.qualification,
            initialCountry: _workspace?.reciter.country ?? result.reciter.country,
            initialBio: _workspace?.reciter.bio ?? result.reciter.bio,
            isPostSignInPrompt: true,
          );
          if (updated != null && mounted) {
            await _loadTeacherWorkspace();
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst("Exception: ", "")),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  Future<void> _signOutTeacher() async {
    final l10n = context.l10n;
    if (getIt.isRegistered<GoogleTeacherAuthService>()) {
      await getIt<GoogleTeacherAuthService>().signOut();
    } else {
      await _hostBridge.setActiveQariEmail(null);
      await _hostBridge.setCloudSessionToken(null);
      await _hiveDs.setLinkedReciterId(null);
      await _hiveDs.setActiveUserRole(null);
      await _hiveDs.setActiveTeacherJoinCode(null);
      await _hiveDs.setActiveTeacherName(null);
    }
    if (mounted) {
      setState(() {
        _workspace = null;
        _workspaceError = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cloudSessionCleared)),
      );
    }
  }

  Future<void> _rotateJoinCode() async {
    final token = _hostBridge.cloudSessionToken?.trim();
    if (token == null || token.isEmpty) return;
    final l10n = context.l10n;
    try {
      final nextCode = await _manifestDs.rotateTeacherJoinCode(token);
      await _hiveDs.setActiveTeacherJoinCode(nextCode);
      await _loadTeacherWorkspace();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.codeRotatedMsg)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst("Exception: ", "")),
          ),
        );
      }
    }
  }

  Future<void> _openAudioStudio() async {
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
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QaidaAdminDashboardScreen(
          tracks: tracks,
          allLessons: allLessons,
        ),
      ),
    );
    if (mounted) {
      _loadTeacherWorkspace();
    }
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
    final l10n = context.l10n;
    String studentName = "";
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
                l10n.addNewStudent,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: ctx.palette.ink,
                ),
              ),
              const Gap(14),
              TextFormField(
                autofocus: true,
                onChanged: (v) => studentName = v,
                decoration: InputDecoration(
                  labelText: l10n.studentNameRequired,
                  hintText: l10n.studentNameHint,
                ),
              ),
              const Gap(12),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(l10n.trackNoorani)),
                      selected: selectedTrack == "noorani",
                      onSelected: (_) => setS(() => selectedTrack = "noorani"),
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(l10n.trackNadiatul)),
                      selected: selectedTrack == "nadiatul",
                      onSelected: (_) => setS(() => selectedTrack = "nadiatul"),
                    ),
                  ),
                ],
              ),
              const Gap(18),
              FilledButton(
                onPressed: () {
                  if (studentName.trim().isNotEmpty) {
                    Navigator.of(ctx).pop(true);
                  }
                },
                child: Text(l10n.addToList),
              ),
            ],
          ),
        ),
      ),
    );

    if (added == true && studentName.trim().isNotEmpty) {
      final now = DateTime.now().millisecondsSinceEpoch;
      await _teacherDs.saveStudent(
        StudentProfile(
          id: "student_$now",
          name: studentName.trim(),
          avatarIndex: _students.length % 4,
          trackId: selectedTrack,
          currentLessonId: "${selectedTrack}_l01",
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _loadStudents();
    }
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

    final l10n = context.l10n;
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
              title: Text(l.localizedTitle(l10n)),
              subtitle: Text(
                l.trackId == "nadiatul" ? l10n.trackNadiatul : l10n.trackNoorani,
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

  Future<void> _openEditTeacherProfile() async {
    final email = _hostBridge.currentUserEmail ?? "";
    final rec = _workspace?.reciter;
    final initialName = rec?.name ??
        _hiveDs.getActiveTeacherNameSync() ??
        (email.isNotEmpty
            ? GoogleTeacherAuthService.deriveDisplayName(email: email)
            : "");
    final updated = await TeacherProfileSetupDialog.show(
      context,
      email: email,
      initialName: initialName,
      initialQualification: rec?.qualification,
      initialCountry: rec?.country,
      initialBio: rec?.bio,
      isPostSignInPrompt: false,
    );
    if (updated != null && mounted) {
      await _loadTeacherWorkspace();
    } else if (mounted) {
      setState(() {});
    }
  }

  Widget _buildCloudStudioCard(AppPalette p, AppStrings l10n) {
    final hasToken =
        (_hostBridge.cloudSessionToken?.trim().isNotEmpty ?? false);
    final activeCode =
        _workspace?.reciter.joinCode ?? _hiveDs.getActiveTeacherJoinCodeSync();
    final email = _hostBridge.currentUserEmail ?? "";
    final cachedName = _workspace?.reciter.name ??
        _hiveDs.getActiveTeacherNameSync() ??
        (email.isNotEmpty
            ? GoogleTeacherAuthService.deriveDisplayName(email: email)
            : "");

    return MushafCard(
      accentColor: p.gold,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: p.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  FluentIcons.person_board_24_filled,
                  color: p.gold,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (hasToken && cachedName.isNotEmpty)
                          ? cachedName
                          : l10n.teacherCloudStudioCardTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: p.ink,
                      ),
                    ),
                    if (hasToken && email.isNotEmpty)
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: p.mutedInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              if (hasToken) ...[
                IconButton(
                  onPressed: _openEditTeacherProfile,
                  tooltip: l10n.editProfileBtn,
                  icon: const Icon(Icons.edit_outlined, size: 19),
                ),
                TextButton(
                  onPressed: _signOutTeacher,
                  child: Text(l10n.logout),
                ),
              ],
            ],
          ),
          const Gap(10),
          if (!hasToken) ...[
            Text(
              l10n.teacherCloudStudioSignedOutDesc,
              style: TextStyle(fontSize: 12.5, height: 1.4, color: p.mutedInk),
            ),
            const Gap(12),
            FilledButton.icon(
              onPressed: _isSigningIn ? null : _signInWithGoogle,
              style: FilledButton.styleFrom(
                backgroundColor: p.emerald,
                foregroundColor: p.paper,
              ),
              icon: _isSigningIn
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: p.paper,
                      ),
                    )
                  : const Icon(FluentIcons.person_accounts_20_filled, size: 18),
              label: Text(l10n.signInWithGoogleTeacherBtn),
            ),
            const Gap(8),
            OutlinedButton.icon(
              onPressed: _openAudioStudio,
              icon: const Icon(FluentIcons.mic_sparkle_20_regular, size: 18),
              label: Text(l10n.openAudioStudioAndSubmissionsBtn),
            ),
          ] else ...[
            if (_loadingWorkspace)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(minHeight: 3),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: p.recessed,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.studentJoinCodeLabel,
                    style: TextStyle(fontSize: 11, color: p.mutedInk),
                  ),
                  const Gap(4),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      SelectableText(
                        (activeCode != null && activeCode.isNotEmpty)
                            ? activeCode
                            : "—",
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          letterSpacing: 1.0,
                          color: p.emerald,
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (activeCode != null && activeCode.isNotEmpty)
                            TextButton.icon(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: activeCode),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.codeCopiedMsg)),
                                );
                              },
                              icon: const Icon(
                                FluentIcons.copy_20_regular,
                                size: 16,
                              ),
                              label: Text(l10n.copyCodeBtn),
                            ),
                          OutlinedButton.icon(
                            onPressed: _rotateJoinCode,
                            icon: const Icon(
                              FluentIcons.arrow_sync_20_regular,
                              size: 16,
                            ),
                            label: Text(l10n.generateNewCodeBtn),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_workspaceError != null) ...[
              const Gap(8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.workspaceSyncFailedMsg,
                      style: TextStyle(fontSize: 11.5, color: p.danger),
                    ),
                  ),
                  TextButton(
                    onPressed: _loadTeacherWorkspace,
                    child: Text(l10n.retryBtn),
                  ),
                ],
              ),
            ],
            const Gap(10),
            FilledButton.tonalIcon(
              onPressed: _openAudioStudio,
              icon: const Icon(FluentIcons.mic_sparkle_20_regular, size: 18),
              label: Text(l10n.openAudioStudioAndSubmissionsBtn),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddStudentSheet,
        backgroundColor: p.emerald,
        foregroundColor: p.paper,
        icon: const Icon(FluentIcons.person_add_20_filled),
        label: Text(l10n.newStudent),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: p.emerald))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                children: [
                  Text(
                    l10n.teacherWorkspaceTitle,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: p.ink,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    l10n.teacherWorkspaceSubtitle,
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
                                l10n.openClassroomBoard,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15.5,
                                  color: p.ink,
                                ),
                              ),
                              Text(
                                l10n.openClassroomBoardSub,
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
                  const Gap(14),
                  _buildCloudStudioCard(p, l10n),
                  const Gap(22),
                  SectionHeader(
                    title: l10n.studentsHeader(_students.length),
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
                            l10n.noStudentsYet,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: p.ink,
                            ),
                          ),
                          const Gap(4),
                          Text(
                            l10n.noStudentsDesc,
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
                                      "${s.trackId == 'nadiatul' ? l10n.trackNadiatulShort : l10n.trackNooraniShort} · ${l10n.masteredShort(s.masteredItemIds.length)}",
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
