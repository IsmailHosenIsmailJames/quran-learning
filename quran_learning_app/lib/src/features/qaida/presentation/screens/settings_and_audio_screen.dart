import "package:dio/dio.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/google_teacher_auth_service.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/audio_teacher_selector_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_admin_dashboard_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/teacher_profile_setup_dialog.dart";

/// Tab 4: Role Switcher, Reading Preferences, Offline Audio Cache Manager,
/// and Teacher Voice Studio access.
class SettingsAndAudioScreen extends StatefulWidget {
  const SettingsAndAudioScreen({super.key});

  @override
  State<SettingsAndAudioScreen> createState() => _SettingsAndAudioScreenState();
}

class _SettingsAndAudioScreenState extends State<SettingsAndAudioScreen> {
  final QaidaAudioCacheDataSource _cacheDs =
      getIt<QaidaAudioCacheDataSource>();
  final QaidaCurriculumLocalDataSource _localDs =
      getIt<QaidaCurriculumLocalDataSource>();
  final QaidaManifestRemoteDataSource _manifestDs =
      getIt<QaidaManifestRemoteDataSource>();
  final QaidaProgressHiveDataSource _hiveDs =
      getIt<QaidaProgressHiveDataSource>();
  final IQaidaRepository _repo = getIt<IQaidaRepository>();
  final QaidaHostBridge _hostBridge = getIt<QaidaHostBridge>();

  int _remoteBytes = 0;
  int _localRecBytes = 0;
  int _cachedFiles = 0;
  int _localRecCount = 0;
  List<QaidaTrack> _tracks = [];
  Map<String, List<QaidaLesson>> _lessonsByTrack = {};
  String? _downloadingTrackId;
  double _trackDownloadProgress = 0.0;
  CancelToken? _cancelToken;
  bool _isGoogleSigningIn = false;

  @override
  void initState() {
    super.initState();
    _loadAudioOverview();
  }

  Future<void> _loadAudioOverview() async {
    int remoteBytes = 0;
    int localBytes = 0;
    int files = 0;
    int recs = 0;
    if (!kIsWeb) {
      try {
        remoteBytes = await _cacheDs.getTotalRemoteCacheBytes();
        localBytes = await _cacheDs.getTotalLocalRecordingBytes();
        files = await _cacheDs.countCachedFiles();
        recs = await _cacheDs.countLocalRecordings();
      } catch (e) {
        debugPrint("Audio cache overview skipped: $e");
      }
    }
    final tracks = await _localDs.getTracks();

    final Map<String, List<QaidaLesson>> map = {};
    for (final t in tracks) {
      final list = <QaidaLesson>[];
      for (final f in t.lessonFileNames) {
        try {
          list.add(
            await _localDs.getLessonDetail(
              trackId: t.trackId,
              lessonFileName: f,
            ),
          );
        } catch (_) {}
      }
      map[t.trackId] = list;
    }

    if (mounted) {
      setState(() {
        _remoteBytes = remoteBytes;
        _localRecBytes = localBytes;
        _cachedFiles = files;
        _localRecCount = recs;
        _tracks = tracks;
        _lessonsByTrack = map;
      });
    }
  }

  Future<void> _downloadEntireTrack(String trackId) async {
    if (_downloadingTrackId != null) return;
    final lessons = _lessonsByTrack[trackId] ?? const [];
    if (lessons.isEmpty) return;

    _cancelToken = CancelToken();
    setState(() {
      _downloadingTrackId = trackId;
      _trackDownloadProgress = 0.0;
    });

    try {
      final prefs = context.read<AppPreferencesCubit>().state;
      for (int i = 0; i < lessons.length; i++) {
        if (_cancelToken?.isCancelled == true) break;
        final lesson = lessons[i];
        final reciterId = prefs.effectiveReciterIdForLesson(lesson.lessonId);
        final joined = _hiveDs.getJoinedReciterByIdSync(reciterId);
        final manifest = await _manifestDs.getLessonManifest(
          lesson.lessonId,
          trackId: trackId,
          reciterId: reciterId,
          joinCode: joined?.joinCode,
          fallbackToDefault: prefs.fallbackToDefaultAudio,
        );
        if (manifest.isNotEmpty) {
          await _repo.downloadLessonAudio(
            lessonId: lesson.lessonId,
            entries: manifest,
            cancelToken: _cancelToken,
          );
        }
        if (mounted) {
          setState(() {
            _trackDownloadProgress = (i + 1) / lessons.length;
          });
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _downloadingTrackId = null;
          _trackDownloadProgress = 0.0;
        });
        _loadAudioOverview();
      }
    }
  }

  Future<void> _clearRemoteCache() async {
    await _cacheDs.clearAllRemoteCache();
    await _loadAudioOverview();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.remoteCacheCleared),
        ),
      );
    }
  }

  Future<void> _configureOptionalQariEmail() async {
    final l10n = context.l10n;
    String emailInput = _hostBridge.currentUserEmail ?? "";
    String passcodeInput = "";
    final hasToken =
        (_hostBridge.cloudSessionToken?.trim().isNotEmpty ?? false);

    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cloudQariLoginTitle),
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
                hintText: hasToken
                    ? l10n.enterPasscodeToSwitch
                    : l10n.enterPasscodeHint,
              ),
            ),
          ],
        ),
        actions: [
          if (hasToken || emailInput.trim().isNotEmpty)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop("logout"),
              child: Text(l10n.logout),
            ),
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

    final email = emailInput.trim();
    final passcode = passcodeInput.trim();

    if (action == "logout" || (action == "save" && email.isEmpty)) {
      await _hostBridge.setActiveQariEmail(null);
      await _hostBridge.setCloudSessionToken(null);
      await _hiveDs.setLinkedReciterId(null);
      await _hiveDs.setActiveUserRole(null);
      await _hiveDs.setActiveTeacherJoinCode(null);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.cloudSessionCleared)),
        );
      }
      return;
    }

    if (action != "save") return;

    if (passcode.isNotEmpty) {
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
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.cloudLoginSuccess(session.name ?? session.email),
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                e.toString().replaceFirst("Exception: ", ""),
              ),
            ),
          );
        }
      }
    } else {
      await _hostBridge.setActiveQariEmail(email);
      if (mounted) setState(() {});
    }
  }

  Future<void> _signInTeacherWithGoogle() async {
    if (_isGoogleSigningIn) return;
    final l10n = context.l10n;
    setState(() => _isGoogleSigningIn = true);
    try {
      final result = await getIt<GoogleTeacherAuthService>().signInWithGoogle();
      if (!mounted || result == null) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.cloudLoginSuccess(result.suggestedName),
          ),
        ),
      );
      if ((result.isNewProfile ||
              !_hiveDs.hasConfirmedTeacherNameSync(result.email)) &&
          mounted) {
        await TeacherProfileSetupDialog.show(
          context,
          email: result.email,
          initialName: result.suggestedName,
          initialQualification: result.reciter.qualification,
          initialCountry: result.reciter.country,
          initialBio: result.reciter.bio,
          isPostSignInPrompt: true,
        );
        if (mounted) setState(() {});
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
      if (mounted) setState(() => _isGoogleSigningIn = false);
    }
  }

  Future<void> _signOutCloudTeacher() async {
    final l10n = context.l10n;
    await getIt<GoogleTeacherAuthService>().signOut();
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cloudSessionCleared)),
      );
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return "$bytes B";
    if (bytes < 1024 * 1024) {
      return "${(bytes / 1024).toStringAsFixed(1)} KB";
    }
    return "${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB";
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final prefsCubit = context.read<AppPreferencesCubit>();
    final prefs = context.watch<AppPreferencesCubit>().state;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: p.emerald,
          onRefresh: _loadAudioOverview,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
            children: [
              Text(
                l10n.settingsTitle,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: p.ink,
                ),
              ),
              const Gap(2),
              Text(
                l10n.settingsSubtitle,
                style: TextStyle(fontSize: 12.5, color: p.mutedInk),
              ),
              const Gap(18),

              // Role Switcher
              MushafCard(
                backgroundColor:
                    prefs.isTeacherMode ? p.goldSoft : p.emeraldSoft,
                accentColor: prefs.isTeacherMode ? p.gold : p.emerald,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          prefs.isTeacherMode
                              ? FluentIcons.person_board_24_filled
                              : FluentIcons.hat_graduation_24_filled,
                          color: prefs.isTeacherMode ? p.gold : p.emerald,
                        ),
                        const Gap(10),
                        Expanded(
                          child: Text(
                            prefs.isTeacherMode
                                ? l10n.currentRoleTeacher
                                : l10n.currentRoleLearner,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: p.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(6),
                    Text(
                      prefs.isTeacherMode
                          ? l10n.teacherModeDesc
                          : l10n.learnerModeDesc,
                      style: TextStyle(fontSize: 12, color: p.mutedInk),
                    ),
                    const Gap(12),
                    _SegmentedPillRow<bool>(
                      selectedValue: prefs.isTeacherMode,
                      onChanged: (v) => prefsCubit.setTeacherMode(v),
                      options: [
                        (value: false, label: l10n.learnerModePill),
                        (value: true, label: l10n.teacherModePill),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(20),

              // Audio Cache Overview
              SectionHeader(
                title: kIsWeb
                    ? l10n.webAudioStreaming
                    : l10n.offlineAudioCache,
                subtitle: kIsWeb
                    ? l10n.webAudioStreamingSub
                    : l10n.offlineAudioCacheSub,
                padding: EdgeInsets.zero,
              ),
              const Gap(10),
              if (kIsWeb)
                MushafCard(
                  padding: const EdgeInsets.all(14),
                  backgroundColor: p.recessed.withValues(alpha: 0.55),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        FluentIcons.cloud_checkmark_24_regular,
                        color: p.emerald,
                        size: 22,
                      ),
                      const Gap(12),
                      Expanded(
                        child: Text(
                          l10n.webAudioNotice,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: p.ink.withValues(alpha: 0.88),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                MushafCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _CacheStatTile(
                              label: l10n.downloadCacheLabel,
                              value: _formatBytes(_remoteBytes),
                              sub: l10n.filesCount(_cachedFiles),
                            ),
                          ),
                          const Gap(12),
                          Expanded(
                            child: _CacheStatTile(
                              label: l10n.teacherRecordingsLabel,
                              value: _formatBytes(_localRecBytes),
                              sub: l10n.filesCount(_localRecCount),
                            ),
                          ),
                        ],
                      ),
                      const Gap(12),
                      ..._tracks.map((track) {
                        final isThisDownloading =
                            _downloadingTrackId == track.trackId;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      track.localizedTitle(l10n),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        color: p.ink,
                                      ),
                                    ),
                                    if (isThisDownloading)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: LinearProgressIndicator(
                                          value: _trackDownloadProgress,
                                          minHeight: 4,
                                          color: p.emerald,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const Gap(8),
                              if (isThisDownloading)
                                TextButton(
                                  onPressed: () => _cancelToken?.cancel(),
                                  child: Text(l10n.cancel),
                                )
                              else
                                OutlinedButton.icon(
                                  onPressed: _downloadingTrackId == null
                                      ? () =>
                                          _downloadEntireTrack(track.trackId)
                                      : null,
                                  icon: const Icon(
                                    FluentIcons.arrow_download_20_regular,
                                    size: 16,
                                  ),
                                  label: Text(l10n.downloadAll),
                                ),
                            ],
                          ),
                        );
                      }),
                      if (_remoteBytes > 0) ...[
                        const Gap(4),
                        TextButton.icon(
                          onPressed: _clearRemoteCache,
                          style:
                              TextButton.styleFrom(foregroundColor: p.danger),
                          icon: const Icon(
                            FluentIcons.delete_20_regular,
                            size: 17,
                          ),
                          label: Text(l10n.clearRemoteCache),
                        ),
                      ],
                    ],
                  ),
                ),
              const Gap(20),

              // Appearance & Reading Preferences
              SectionHeader(
                title: l10n.readingDisplaySettings,
                padding: EdgeInsets.zero,
              ),
              const Gap(10),
              MushafCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.languageLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: p.mutedInk,
                      ),
                    ),
                    const Gap(8),
                    _SegmentedPillRow<String>(
                      selectedValue: prefs.languageCode,
                      onChanged: (code) => prefsCubit.setLanguage(code),
                      options: [
                        (value: "en", label: l10n.langEnglishOption),
                        (value: "bn", label: l10n.langBanglaOption),
                      ],
                    ),
                    const Gap(12),
                    Text(
                      l10n.themeLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: p.mutedInk,
                      ),
                    ),
                    const Gap(8),
                    _SegmentedPillRow<ThemeMode>(
                      selectedValue: prefs.themeMode,
                      onChanged: prefsCubit.setThemeMode,
                      options: [
                        (value: ThemeMode.system, label: l10n.themeSystem),
                        (value: ThemeMode.light, label: l10n.themeLight),
                        (value: ThemeMode.dark, label: l10n.themeDark),
                      ],
                    ),
                    const Gap(12),
                    Text(
                      l10n.arabicScriptType,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: p.mutedInk,
                      ),
                    ),
                    const Gap(8),
                    _SegmentedPillRow<String>(
                      selectedValue: prefs.scriptType,
                      onChanged: prefsCubit.setScriptType,
                      options: [
                        (value: "indopak", label: l10n.indopakShort),
                        (value: "uthmani", label: l10n.uthmaniShort),
                      ],
                    ),
                    const Gap(6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.showTransliteration),
                      value: prefs.showTransliteration,
                      onChanged: prefsCubit.setShowTransliteration,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.showTajweedColors),
                      value: prefs.showTajweedColors,
                      onChanged: prefsCubit.setShowTajweedColors,
                    ),
                  ],
                ),
              ),

              const Gap(20),

              // Audio Teacher (Qari) Selector
              SectionHeader(
                title: l10n.audioTeacherSectionTitle,
                padding: EdgeInsets.zero,
              ),
              const Gap(10),
              MushafCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        FluentIcons.person_voice_24_filled,
                        color: p.emerald,
                      ),
                      title: Text(
                        l10n.currentAudioTeacherLabel,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        () {
                          final meta =
                              prefs.resolveReciterMeta(prefs.selectedReciterId);
                          if (prefs.selectedReciterId == "default") {
                            return l10n.officialDefaultQari;
                          }
                          return meta?.displayName(
                                preferEnglish: !prefs.isBangla,
                              ) ??
                              prefs.selectedReciterId;
                        }(),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AudioTeacherSelectorScreen(),
                          ),
                        );
                      },
                    ),
                    const Gap(6),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AudioTeacherSelectorScreen(),
                          ),
                        );
                      },
                      icon: const Icon(FluentIcons.search_20_regular, size: 17),
                      label: Text(l10n.chooseTeacherOrJoinBtn),
                    ),
                    const Gap(4),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.fallbackToDefaultTitle,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        l10n.fallbackToDefaultSub,
                        style: TextStyle(fontSize: 11.5, color: p.mutedInk),
                      ),
                      value: prefs.fallbackToDefaultAudio,
                      onChanged: prefsCubit.setFallbackToDefaultAudio,
                    ),
                    if (!prefs.isTeacherMode) ...[
                      Divider(color: p.border),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          FluentIcons.person_board_24_filled,
                          color: p.gold,
                        ),
                        title: Text(
                          l10n.areYouATeacherCta,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          prefsCubit.setTeacherMode(true);
                          final allLessons = [
                            ...?_lessonsByTrack["noorani"],
                            ...?_lessonsByTrack["nadiatul"],
                          ];
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => QaidaAdminDashboardScreen(
                                tracks: _tracks,
                                allLessons: allLessons,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),

              if (prefs.isTeacherMode) ...[
                const Gap(20),
                SectionHeader(
                  title: l10n.teacherAudioStudio,
                  padding: EdgeInsets.zero,
                ),
                const Gap(10),
                MushafCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          FluentIcons.mic_sparkle_24_filled,
                          color: p.gold,
                        ),
                        title: Text(
                          l10n.qariAudioDashboard,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(l10n.qariAudioDashboardSub),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          final allLessons = [
                            ...?_lessonsByTrack["noorani"],
                            ...?_lessonsByTrack["nadiatul"],
                          ];
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => QaidaAdminDashboardScreen(
                                tracks: _tracks,
                                allLessons: allLessons,
                              ),
                            ),
                          );
                        },
                      ),
                      Divider(color: p.border),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: _isGoogleSigningIn
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: p.emerald,
                                ),
                              )
                            : Icon(
                                FluentIcons.person_accounts_24_filled,
                                color: p.emerald,
                              ),
                        title: Text(
                          l10n.signInWithGoogleTeacherBtn,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          () {
                            final email = _hostBridge.currentUserEmail;
                            final hasToken =
                                _hostBridge.cloudSessionToken?.isNotEmpty ??
                                    false;
                            final joinCode =
                                _hiveDs.getActiveTeacherJoinCodeSync();
                            final teacherName =
                                _hiveDs.getActiveTeacherNameSync();
                            if (email != null && hasToken) {
                              final who = (teacherName != null &&
                                      teacherName.isNotEmpty)
                                  ? "$teacherName ($email)"
                                  : email;
                              return joinCode != null
                                  ? "${l10n.signedInActive(who)} · $joinCode"
                                  : l10n.signedInActive(who);
                            }
                            return l10n.signInWithGoogleTeacherSub;
                          }(),
                        ),
                        trailing:
                            (_hostBridge.cloudSessionToken?.isNotEmpty ?? false)
                                ? TextButton(
                                    onPressed: _signOutCloudTeacher,
                                    child: Text(l10n.logout),
                                  )
                                : const Icon(Icons.chevron_right_rounded),
                        onTap: _signInTeacherWithGoogle,
                      ),
                      Divider(color: p.border),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          FluentIcons.key_24_regular,
                          color: p.mutedInk,
                        ),
                        title: Text(l10n.staffPasscodeSignInBtn),
                        subtitle: Text(
                          () {
                            final email = _hostBridge.currentUserEmail;
                            final hasToken =
                                _hostBridge.cloudSessionToken?.isNotEmpty ??
                                    false;
                            if (email != null && hasToken) {
                              return l10n.signedInActive(email);
                            }
                            if (email != null) {
                              return l10n.emailSavedPasscodeNeeded(email);
                            }
                            return l10n.offlineModeLoginOptional;
                          }(),
                        ),
                        trailing: const Icon(Icons.edit_outlined, size: 18),
                        onTap: _configureOptionalQariEmail,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentedPillRow<T> extends StatelessWidget {
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final List<({T value, String label})> options;

  const _SegmentedPillRow({
    required this.selectedValue,
    required this.onChanged,
    required this.options,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.recessed,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt.value == selectedValue;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(opt.value),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected ? p.emeraldSoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: isSelected
                      ? Border.all(color: p.emerald.withValues(alpha: 0.45))
                      : null,
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      opt.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? p.emerald : p.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CacheStatTile extends StatelessWidget {
  final String label;
  final String value;
  final String sub;

  const _CacheStatTile({
    required this.label,
    required this.value,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.recessed.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11.5, color: p.mutedInk)),
          const Gap(4),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: p.emerald,
            ),
          ),
          Text(sub, style: TextStyle(fontSize: 11, color: p.mutedInk)),
        ],
      ),
    );
  }
}
