import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/google_teacher_auth_service.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/entities/teacher_workspace_status.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_lesson_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/add_lesson_item_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/teacher_profile_setup_dialog.dart";

/// Redesigned Teacher / Qari Audio Coverage & Recording Studio supporting
/// both Noorani & Nadiatul tracks.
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
      create: (_) => getIt<QaidaAdminCubit>()..loadCoverageStats(allLessons),
      child: _QaidaAdminDashboardView(tracks: tracks, allLessons: allLessons),
    );
  }
}

class _QaidaAdminDashboardView extends StatefulWidget {
  final List<QaidaTrack> tracks;
  final List<QaidaLesson> allLessons;

  const _QaidaAdminDashboardView({
    required this.tracks,
    required this.allLessons,
  });

  @override
  State<_QaidaAdminDashboardView> createState() =>
      _QaidaAdminDashboardViewState();
}

class _QaidaAdminDashboardViewState extends State<_QaidaAdminDashboardView> {
  final QaidaManifestRemoteDataSource _manifestDs =
      getIt<QaidaManifestRemoteDataSource>();
  final QaidaHostBridge _hostBridge = getIt<QaidaHostBridge>();
  final QaidaProgressHiveDataSource _hiveDs =
      getIt<QaidaProgressHiveDataSource>();

  String _selectedTrackId = "noorani";
  TeacherWorkspaceProfile? _workspace;
  bool _loadingWorkspace = false;
  bool _isSigningIn = false;
  String? _workspaceError;

  @override
  void initState() {
    super.initState();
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
        context.read<QaidaAdminCubit>().loadCoverageStats(
              widget.allLessons,
              trackId: _selectedTrackId,
            );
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

  Future<void> _signOutCloudTeacher() async {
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
      context.read<QaidaAdminCubit>().loadCoverageStats(
            widget.allLessons,
            trackId: _selectedTrackId,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cloudSessionCleared)),
      );
    }
  }

  Future<void> _openStaffPasscodeDialog() async {
    final l10n = context.l10n;
    String emailInput = _hostBridge.currentUserEmail ?? "";
    String passcodeInput = "";

    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.staffPasscodeSignInBtn),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.cloudQariLoginDesc,
              style: const TextStyle(fontSize: 12.5),
            ),
            const Gap(12),
            TextFormField(
              initialValue: emailInput,
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) => emailInput = v,
              decoration: InputDecoration(
                labelText: l10n.qariEmailLabel,
                hintText: "qari@example.com",
              ),
            ),
            const Gap(10),
            TextFormField(
              obscureText: true,
              onChanged: (v) => passcodeInput = v,
              decoration: InputDecoration(
                labelText: l10n.studioPasscodeLabel,
                hintText: l10n.enterPasscodeHint,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop("cancel"),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop("save"),
            child: Text(l10n.loginSave),
          ),
        ],
      ),
    );

    if (action != "save") return;
    final email = emailInput.trim();
    final passcode = passcodeInput.trim();
    if (email.isEmpty || passcode.isEmpty) return;

    try {
      final session = await _manifestDs.signInQariWithPasscode(
        email: email,
        passcode: passcode,
      );
      await _hostBridge.setActiveQariEmail(session.email);
      await _hostBridge.setCloudSessionToken(session.token);
      await _hiveDs.setLinkedReciterId(session.linkedReciterId);
      await _hiveDs.setActiveUserRole(session.role);
      await _hiveDs.setActiveTeacherJoinCode(session.joinCode);
      if (mounted) {
        await _loadTeacherWorkspace();
        if (mounted) {
          context.read<QaidaAdminCubit>().loadCoverageStats(
                widget.allLessons,
                trackId: _selectedTrackId,
              );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.cloudLoginSuccess(session.name ?? session.email),
              ),
            ),
          );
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
          SnackBar(content: Text(e.toString().replaceFirst("Exception: ", ""))),
        );
      }
    }
  }

  Future<void> _showEditProfileDialog() async {
    final rec = _workspace?.reciter;
    final token = _hostBridge.cloudSessionToken?.trim();
    if (rec == null || token == null || token.isEmpty) return;

    final updated = await TeacherProfileSetupDialog.show(
      context,
      email: _hostBridge.currentUserEmail ?? "",
      initialName: rec.name,
      initialQualification: rec.qualification,
      initialCountry: rec.country,
      initialBio: rec.bio,
      isPostSignInPrompt: false,
    );
    if (updated != null && mounted) {
      await _loadTeacherWorkspace();
    }
  }

  Future<void> _submitLessonPublic(QaidaLesson lesson) async {
    final token = _hostBridge.cloudSessionToken?.trim();
    if (token == null || token.isEmpty) return;
    final l10n = context.l10n;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.submitPublicTermsTitle),
        content: Text(
          l10n.submitPublicTermsBody,
          style: const TextStyle(fontSize: 13, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.submitPublicBtn),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _manifestDs.submitLessonForPublicReview(
        token: token,
        trackId: lesson.trackId,
        lessonId: lesson.lessonId,
      );
      await _loadTeacherWorkspace();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.lessonSubmittedForReviewMsg)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst("Exception: ", ""))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                "assets/images/app_icon.png",
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const Gap(10),
            Expanded(
              child: Text(
                l10n.qariAudioStudio,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: BlocBuilder<QaidaAdminCubit, QaidaAdminState>(
        builder: (context, state) {
          final isGlobalTeacherRole =
              _hiveDs.getActiveUserRoleSync() == "teacher";
          final hasToken =
              (_hostBridge.cloudSessionToken?.trim().isNotEmpty ?? false);
          final cachedCode = _hiveDs.getActiveTeacherJoinCodeSync();
          final filteredLessons = widget.allLessons
              .where((l) => l.trackId == _selectedTrackId)
              .toList();

          int trackTotal = 0;
          int trackUploaded = 0;
          for (final l in filteredLessons) {
            trackTotal += l.items.length;
            final cloudCount =
                _workspace?.lessons[l.lessonId]?.uploadedCount ?? 0;
            final localCount = state.lessonCoverageMap[l.lessonId] ?? 0;
            trackUploaded +=
                cloudCount > localCount ? cloudCount : localCount;
          }
          final percent =
              trackTotal > 0 ? (trackUploaded / trackTotal).clamp(0.0, 1.0) : 0.0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_loadingWorkspace)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(minHeight: 3),
                ),
              if (!hasToken) ...[
                _TeacherSignInPromptCard(
                  isSigningIn: _isSigningIn,
                  onGoogleSignIn: _signInWithGoogle,
                  onPasscodeSignIn: _openStaffPasscodeDialog,
                ),
                const Gap(14),
              ] else if (_workspace != null) ...[
                _TeacherWorkspaceCard(
                  workspace: _workspace!,
                  ownerEmail: _hostBridge.currentUserEmail,
                  onCopyCode: () {
                    final code = _workspace!.reciter.joinCode;
                    if (code != null && code.isNotEmpty) {
                      Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.codeCopiedMsg)),
                      );
                    }
                  },
                  onRotateCode: _rotateJoinCode,
                  onEditProfile: _showEditProfileDialog,
                  onSignOut: _signOutCloudTeacher,
                ),
                const Gap(14),
              ] else ...[
                _SignedInFallbackCard(
                  email: _hostBridge.currentUserEmail ?? "",
                  teacherName: _hiveDs.getActiveTeacherNameSync() ??
                      ((_hostBridge.currentUserEmail ?? "").isNotEmpty
                          ? GoogleTeacherAuthService.deriveDisplayName(
                              email: _hostBridge.currentUserEmail!,
                            )
                          : null),
                  cachedCode: cachedCode,
                  workspaceError: _workspaceError,
                  onCopyCode: () {
                    if (cachedCode != null && cachedCode.isNotEmpty) {
                      Clipboard.setData(ClipboardData(text: cachedCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.codeCopiedMsg)),
                      );
                    }
                  },
                  onRotateCode: _rotateJoinCode,
                  onRetry: _loadTeacherWorkspace,
                  onSignOut: _signOutCloudTeacher,
                ),
                const Gap(14),
              ],
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(l10n.trackNoorani)),
                      selected: _selectedTrackId == "noorani",
                      onSelected: (_) {
                        setState(() => _selectedTrackId = "noorani");
                        context.read<QaidaAdminCubit>().loadCoverageStats(
                              widget.allLessons,
                              trackId: "noorani",
                            );
                      },
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(l10n.trackNadiatul)),
                      selected: _selectedTrackId == "nadiatul",
                      onSelected: (_) {
                        setState(() => _selectedTrackId = "nadiatul");
                        context.read<QaidaAdminCubit>().loadCoverageStats(
                              widget.allLessons,
                              trackId: "nadiatul",
                            );
                      },
                    ),
                  ),
                ],
              ),
              const Gap(14),
              MushafCard(
                backgroundColor: p.emeraldSoft.withValues(alpha: 0.65),
                accentColor: p.emerald,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          FluentIcons.mic_sparkle_24_filled,
                          color: p.emerald,
                        ),
                        const Gap(8),
                        Text(
                          l10n.audioCoverage,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15.5,
                            color: p.ink,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          "${l10n.digits((percent * 100).round())}%",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: p.emerald,
                          ),
                        ),
                      ],
                    ),
                    const Gap(12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 8,
                        backgroundColor: p.paper,
                        valueColor: AlwaysStoppedAnimation<Color>(p.emerald),
                      ),
                    ),
                    const Gap(8),
                    Text(
                      l10n.audioAddedItemsCount(trackUploaded, trackTotal),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: p.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(20),
              SectionHeader(
                title: l10n.chaptersHeader(filteredLessons.length),
                padding: EdgeInsets.zero,
              ),
              const Gap(10),
              ...filteredLessons.map((lesson) {
                final totalItems = lesson.items.length;
                final cloudStatus = _workspace?.lessons[lesson.lessonId];
                final localUploaded =
                    state.lessonCoverageMap[lesson.lessonId] ?? 0;
                final uploadedCount = cloudStatus != null &&
                        cloudStatus.uploadedCount > localUploaded
                    ? cloudStatus.uploadedCount
                    : localUploaded;
                final customCount =
                    state.lessonCustomItemCounts[lesson.lessonId] ?? 0;
                final isComplete =
                    totalItems > 0 && uploadedCount >= totalItems;
                final pubStatus = cloudStatus?.publicationStatus ?? "private";
                final isDefaultReciter = _workspace?.reciter.isDefault ?? false;
                final showSubmitFooter = !isDefaultReciter &&
                    !(hasToken &&
                        (pubStatus == "approved" ||
                            pubStatus == "pending_review"));

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MushafCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AyahMedallion(
                              number: lesson.order,
                              size: 40,
                              isCompleted: isComplete,
                            ),
                            const Gap(12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lesson.localizedTitle(l10n),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: p.ink,
                                    ),
                                  ),
                                  const Gap(2),
                                  Text(
                                    l10n.audioCompletedRatio(
                                      uploadedCount,
                                      totalItems,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isComplete ? p.success : p.mutedInk,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (_workspace != null &&
                                      !_workspace!.reciter.isDefault)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: _PublicationBadge(
                                        status: pubStatus,
                                      ),
                                    ),
                                  if (cloudStatus?.reviewNotes != null &&
                                      cloudStatus!.reviewNotes!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Text(
                                        cloudStatus.reviewNotes!,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: p.danger,
                                        ),
                                      ),
                                    ),
                                  if (!isGlobalTeacherRole && customCount > 0)
                                    Text(
                                      l10n.customWordsCount(customCount),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: p.gold,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (!isGlobalTeacherRole)
                              IconButton(
                                icon: Icon(
                                  FluentIcons.add_circle_20_regular,
                                  color: p.gold,
                                ),
                                onPressed: () {
                                  AddLessonItemSheet.show(
                                    context: context,
                                    trackId: lesson.trackId,
                                    lesson: lesson,
                                    onItemSaved: () => context
                                        .read<QaidaAdminCubit>()
                                        .loadCoverageStats(
                                          widget.allLessons,
                                          trackId: _selectedTrackId,
                                        ),
                                  );
                                },
                              ),
                            FilledButton.tonal(
                              onPressed: () {
                                Navigator.of(context)
                                    .push(
                                      MaterialPageRoute(
                                        builder: (_) => QaidaLessonScreen(
                                          lesson: lesson,
                                          overrideReciterId:
                                              _workspace?.reciter.id ??
                                                  _hiveDs
                                                      .getLinkedReciterIdSync(),
                                          overrideReciterName:
                                              _workspace?.reciter.name,
                                        ),
                                      ),
                                    )
                                    .then((_) {
                                  if (context.mounted) {
                                    _loadTeacherWorkspace();
                                    context
                                        .read<QaidaAdminCubit>()
                                        .loadCoverageStats(
                                          widget.allLessons,
                                          trackId: _selectedTrackId,
                                        );
                                  }
                                });
                              },
                              child: Text(l10n.openBtn),
                            ),
                          ],
                        ),
                        if (showSubmitFooter) ...[
                          const Gap(10),
                          SizedBox(
                            width: double.infinity,
                            child: !hasToken
                                ? OutlinedButton.icon(
                                    onPressed: _isSigningIn
                                        ? null
                                        : _signInWithGoogle,
                                    icon: const Icon(
                                      FluentIcons.globe_arrow_up_20_regular,
                                      size: 17,
                                    ),
                                    label: Text(l10n.signInToSubmitPublicBtn),
                                  )
                                : isComplete
                                    ? FilledButton.icon(
                                        onPressed: () =>
                                            _submitLessonPublic(lesson),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: p.emerald,
                                          foregroundColor: p.paper,
                                        ),
                                        icon: const Icon(
                                          FluentIcons.globe_arrow_up_20_regular,
                                          size: 17,
                                        ),
                                        label: Text(l10n.submitPublicBtn),
                                      )
                                    : OutlinedButton.icon(
                                        onPressed: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                l10n
                                                    .completeLessonBeforeSubmitMsg,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          FluentIcons.globe_arrow_up_20_regular,
                                          size: 17,
                                        ),
                                        label: Text(
                                          l10n.submitPublicProgressBtn(
                                            uploadedCount,
                                            totalItems,
                                          ),
                                        ),
                                      ),
                          ),
                        ],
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

class _TeacherSignInPromptCard extends StatelessWidget {
  final bool isSigningIn;
  final VoidCallback onGoogleSignIn;
  final VoidCallback onPasscodeSignIn;

  const _TeacherSignInPromptCard({
    required this.isSigningIn,
    required this.onGoogleSignIn,
    required this.onPasscodeSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;

    return MushafCard(
      padding: const EdgeInsets.all(16),
      accentColor: p.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(FluentIcons.person_board_24_filled, color: p.gold),
              const Gap(10),
              Expanded(
                child: Text(
                  l10n.teacherCloudStudioCardTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: p.ink,
                  ),
                ),
              ),
            ],
          ),
          const Gap(8),
          Text(
            l10n.teacherCloudStudioSignedOutDesc,
            style: TextStyle(fontSize: 12.5, height: 1.4, color: p.mutedInk),
          ),
          const Gap(12),
          FilledButton.icon(
            onPressed: isSigningIn ? null : onGoogleSignIn,
            style: FilledButton.styleFrom(
              backgroundColor: p.emerald,
              foregroundColor: p.paper,
            ),
            icon: isSigningIn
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
          const Gap(6),
          TextButton.icon(
            onPressed: onPasscodeSignIn,
            icon: const Icon(FluentIcons.key_20_regular, size: 17),
            label: Text(l10n.staffPasscodeSignInBtn),
          ),
        ],
      ),
    );
  }
}

class _SignedInFallbackCard extends StatelessWidget {
  final String email;
  final String? teacherName;
  final String? cachedCode;
  final String? workspaceError;
  final VoidCallback onCopyCode;
  final VoidCallback onRotateCode;
  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  const _SignedInFallbackCard({
    required this.email,
    this.teacherName,
    required this.cachedCode,
    required this.workspaceError,
    required this.onCopyCode,
    required this.onRotateCode,
    required this.onRetry,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;

    return MushafCard(
      padding: const EdgeInsets.all(16),
      accentColor: p.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(FluentIcons.person_board_24_filled, color: p.gold),
              const Gap(8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (teacherName != null && teacherName!.trim().isNotEmpty)
                          ? teacherName!
                          : l10n.teacherAudioWorkspaceTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: p.ink,
                      ),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        style: TextStyle(fontSize: 11.5, color: p.mutedInk),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onSignOut,
                tooltip: l10n.logout,
                icon: const Icon(Icons.logout_rounded, size: 19),
              ),
            ],
          ),
          if (cachedCode != null && cachedCode!.isNotEmpty) ...[
            const Gap(10),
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
                        cachedCode!,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: 1.0,
                          color: p.emerald,
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          TextButton.icon(
                            onPressed: onCopyCode,
                            icon: const Icon(
                              FluentIcons.copy_20_regular,
                              size: 16,
                            ),
                            label: Text(l10n.copyCodeBtn),
                          ),
                          OutlinedButton.icon(
                            onPressed: onRotateCode,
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
          ],
          if (workspaceError != null) ...[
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
                  onPressed: onRetry,
                  child: Text(l10n.retryBtn),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TeacherWorkspaceCard extends StatelessWidget {
  final TeacherWorkspaceProfile workspace;
  final String? ownerEmail;
  final VoidCallback onCopyCode;
  final VoidCallback onRotateCode;
  final VoidCallback onEditProfile;
  final VoidCallback onSignOut;

  const _TeacherWorkspaceCard({
    required this.workspace,
    this.ownerEmail,
    required this.onCopyCode,
    required this.onRotateCode,
    required this.onEditProfile,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final rec = workspace.reciter;
    final usedMb =
        (rec.storageBytesUsed / (1024 * 1024)).toStringAsFixed(1);
    final quotaMb =
        (workspace.storageQuotaBytes / (1024 * 1024)).toStringAsFixed(0);
    final cleanEmail = ownerEmail?.trim() ?? "";

    return MushafCard(
      padding: const EdgeInsets.all(16),
      accentColor: p.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                FluentIcons.person_board_24_filled,
                color: p.gold,
              ),
              const Gap(8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rec.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: p.ink,
                      ),
                    ),
                    if (cleanEmail.isNotEmpty)
                      Text(
                        cleanEmail,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: p.mutedInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(
                      "${l10n.teacherAudioWorkspaceTitle} · $usedMb / $quotaMb MB",
                      style: TextStyle(fontSize: 11.5, color: p.mutedInk),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEditProfile,
                tooltip: l10n.editProfileBtn,
                icon: const Icon(Icons.edit_outlined, size: 19),
              ),
              IconButton(
                onPressed: onSignOut,
                tooltip: l10n.logout,
                icon: const Icon(Icons.logout_rounded, size: 19),
              ),
            ],
          ),
          if (!rec.isDefault && rec.joinCode != null) ...[
            const Gap(10),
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
                        rec.joinCode!,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: 1.0,
                          color: p.emerald,
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          TextButton.icon(
                            onPressed: onCopyCode,
                            icon: const Icon(
                              FluentIcons.copy_20_regular,
                              size: 16,
                            ),
                            label: Text(l10n.copyCodeBtn),
                          ),
                          OutlinedButton.icon(
                            onPressed: onRotateCode,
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
            const Gap(6),
            Text(
              l10n.completeLessonToSubmitHint,
              style: TextStyle(fontSize: 11.5, color: p.mutedInk),
            ),
          ],
        ],
      ),
    );
  }
}

class _PublicationBadge extends StatelessWidget {
  final String status;

  const _PublicationBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final (String label, Color bg, Color fg) = switch (status) {
      "approved" => (l10n.verifiedBadge, p.emeraldSoft, p.emerald),
      "pending_review" => (l10n.pendingReviewBadge, p.goldSoft, p.gold),
      "rejected" => (
          l10n.changesRequestedBadge,
          p.danger.withValues(alpha: 0.12),
          p.danger,
        ),
      _ => (l10n.privateBadge, p.recessed, p.mutedInk),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
