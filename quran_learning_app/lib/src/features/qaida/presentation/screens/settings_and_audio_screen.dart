import "package:dio/dio.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_admin_dashboard_screen.dart";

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
      for (int i = 0; i < lessons.length; i++) {
        if (_cancelToken?.isCancelled == true) break;
        final lesson = lessons[i];
        final manifest = await _manifestDs.getLessonManifest(
          lesson.lessonId,
          trackId: trackId,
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
        const SnackBar(
          content: Text(
            "রিমোট অডিও ক্যাশ পরিষ্কার হয়েছে (লোকাল রেকর্ডিং সুরক্ষিত আছে)",
          ),
        ),
      );
    }
  }

  Future<void> _configureOptionalQariEmail() async {
    final emailCtrl = TextEditingController(
      text: _hostBridge.currentUserEmail ?? "",
    );
    final passCtrl = TextEditingController();
    final hasToken =
        (_hostBridge.cloudSessionToken?.trim().isNotEmpty ?? false);

    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("ক্লাউড ক্বারী লগইন (ঐচ্ছিক)"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "অফলাইন রেকর্ডিংয়ের জন্য লগইন প্রয়োজন নেই। ক্লাউড R2-তে প্রকাশ করতে অনুমোদিত ক্বারী ইমেইল ও স্টুডিও পাসকোড দিয়ে লগইন করুন।",
              style: TextStyle(fontSize: 12.5),
            ),
            const Gap(12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "ক্বারী ইমেইল",
                hintText: "qari@example.com",
              ),
            ),
            const Gap(10),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "স্টুডিও পাসকোড",
                hintText: hasToken
                    ? "সেশন পরিবর্তন করতে পাসকোড দিন"
                    : "পাসকোড লিখুন",
              ),
            ),
          ],
        ),
        actions: [
          if (hasToken || emailCtrl.text.trim().isNotEmpty)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop("logout"),
              child: const Text("লগআউট"),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop("cancel"),
            child: const Text("বাতিল"),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop("save"),
            child: const Text("লগইন / সংরক্ষণ"),
          ),
        ],
      ),
    );

    final email = emailCtrl.text.trim();
    final passcode = passCtrl.text.trim();
    emailCtrl.dispose();
    passCtrl.dispose();

    if (action == "logout" || (action == "save" && email.isEmpty)) {
      await _hostBridge.setActiveQariEmail(null);
      await _hostBridge.setCloudSessionToken(null);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ক্লাউড সেশন মুছে ফেলা হয়েছে")),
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
        if (mounted) {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "ক্লাউড লগইন সফল: ${session.name ?? session.email}",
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
                "অডিও ক্যাশ ও সেটিংস",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: p.ink,
                ),
              ),
              const Gap(2),
              Text(
                "সব ডাটা লোকাল · শুধুমাত্র অডিও অনলাইন থেকে ক্যাশ হয়",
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
                                ? "বর্তমান ভূমিকা: উস্তাদ / ক্বারী মোড"
                                : "বর্তমান ভূমিকা: শিক্ষার্থী মোড",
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
                          ? "শিক্ষার্থী তালিকা, সবক লগ, ক্লাসরুম বোর্ড এবং ভয়েস স্টুডিও সক্রিয়।"
                          : "ধারাবাহিক চর্চা, দুর্বল হরফ পুনরাবৃত্তি, লেখা মশক ও কুইজ সক্রিয়।",
                      style: TextStyle(fontSize: 12, color: p.mutedInk),
                    ),
                    const Gap(12),
                    _SegmentedPillRow<bool>(
                      selectedValue: prefs.isTeacherMode,
                      onChanged: (v) => prefsCubit.setTeacherMode(v),
                      options: const [
                        (value: false, label: "শিক্ষার্থী মোড"),
                        (value: true, label: "উস্তাদ মোড"),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(20),

              // Audio Cache Overview
              const SectionHeader(
                title: kIsWeb ? "ওয়েব অডিও স্ট্রিমিং" : "অফলাইন অডিও ক্যাশ",
                subtitle: kIsWeb
                    ? "ব্রাউজারে তিলাওয়াত সরাসরি অনলাইন থেকে স্ট্রিম হয়"
                    : "ক্যাশ করলে ইন্টারনেট ছাড়াই তিলাওয়াত শোনা যাবে",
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
                          "ওয়েব সংস্করণে ক্বারীর তিলাওয়াত সরাসরি ক্লাউড থেকে চলে; অফলাইন ফাইল ডাউনলোড শুধু মোবাইল অ্যাপে সক্রিয় থাকে।",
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
                              label: "ডাউনলোড ক্যাশ",
                              value: _formatBytes(_remoteBytes),
                              sub:
                                  "${BanglaNumeralHelper.toBanglaDigits(_cachedFiles)}টি ফাইল",
                            ),
                          ),
                          const Gap(12),
                          Expanded(
                            child: _CacheStatTile(
                              label: "উস্তাদ রেকর্ডিং",
                              value: _formatBytes(_localRecBytes),
                              sub:
                                  "${BanglaNumeralHelper.toBanglaDigits(_localRecCount)}টি ফাইল",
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
                                      track.titleBn,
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
                                  child: const Text("বাতিল"),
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
                                  label: const Text("সব ডাউনলোড"),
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
                          label: const Text("রিমোট ক্যাশ পরিষ্কার করুন"),
                        ),
                      ],
                    ],
                  ),
                ),
              const Gap(20),

              // Appearance & Reading Preferences
              const SectionHeader(
                title: "পড়ার ও প্রদর্শনী সেটিংস",
                padding: EdgeInsets.zero,
              ),
              const Gap(10),
              MushafCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "থিম",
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
                      options: const [
                        (value: ThemeMode.system, label: "সিস্টেম"),
                        (value: ThemeMode.light, label: "আলো"),
                        (value: ThemeMode.dark, label: "তাহাজ্জুদ"),
                      ],
                    ),
                    const Gap(12),
                    Text(
                      "আরবি হরফের ধরন",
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
                      options: const [
                        (value: "indopak", label: "ইন্দোপাক"),
                        (value: "uthmani", label: "উসমানী"),
                      ],
                    ),
                    const Gap(6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text("বাংলা উচ্চারণ দেখান"),
                      value: prefs.showTransliteration,
                      onChanged: prefsCubit.setShowTransliteration,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text("তাজবীদ রং চিহ্ন দেখান"),
                      value: prefs.showTajweedColors,
                      onChanged: prefsCubit.setShowTajweedColors,
                    ),
                  ],
                ),
              ),

              if (prefs.isTeacherMode) ...[
                const Gap(20),
                const SectionHeader(
                  title: "উস্তাদ অডিও স্টুডিও",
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
                        title: const Text(
                          "ক্বারী অডিও ড্যাশবোর্ড",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          "নূরানী ও নাদিয়াতুল কায়দার অডিও কভারেজ ও রেকর্ডিং",
                        ),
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
                        leading: Icon(
                          FluentIcons.mail_24_regular,
                          color: p.emerald,
                        ),
                        title: const Text("ক্লাউড ক্বারী লগইন (ঐচ্ছিক)"),
                        subtitle: Text(
                          () {
                            final email = _hostBridge.currentUserEmail;
                            final hasToken =
                                _hostBridge.cloudSessionToken?.isNotEmpty ??
                                    false;
                            if (email != null && hasToken) {
                              return "সাইন-ইন সক্রিয় • $email";
                            }
                            if (email != null) {
                              return "শুধু ইমেইল সংরক্ষিত ($email) • আপলোডের জন্য পাসকোড দিন";
                            }
                            return "অফলাইন মোড (লগইন ঐচ্ছিক)";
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
