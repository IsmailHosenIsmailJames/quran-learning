import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:just_audio/just_audio.dart";
import "package:material_ui/material_ui.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_reciter.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";

class AudioTeacherSelectionResult {
  final QaidaReciter? reciter;
  final bool resetToGlobal;

  const AudioTeacherSelectionResult({
    this.reciter,
    this.resetToGlobal = false,
  });
}

class AudioTeacherSelectorScreen extends StatefulWidget {
  final String? trackId;
  final String? lessonId;
  final String? lessonTitle;

  const AudioTeacherSelectorScreen({
    super.key,
    this.trackId,
    this.lessonId,
    this.lessonTitle,
  });

  bool get isLessonMode => lessonId != null && lessonId!.isNotEmpty;

  @override
  State<AudioTeacherSelectorScreen> createState() =>
      _AudioTeacherSelectorScreenState();
}

class _AudioTeacherSelectorScreenState
    extends State<AudioTeacherSelectorScreen> {
  final QaidaManifestRemoteDataSource _manifestDs =
      getIt<QaidaManifestRemoteDataSource>();
  final TextEditingController _searchCtrl = TextEditingController();
  final AudioPlayer _previewPlayer = AudioPlayer();

  List<QaidaReciter> _publicReciters = [];
  bool _isLoadingPublic = true;
  String? _previewingReciterId;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _previewPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed && mounted) {
        setState(() => _previewingReciterId = null);
      }
    });
    _loadPublicReciters();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _previewPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadPublicReciters() async {
    setState(() => _isLoadingPublic = true);
    try {
      final list = await _manifestDs.listPublicReciters(
        trackId: widget.trackId,
        lessonId: widget.lessonId,
      );
      if (!mounted) return;
      context.read<AppPreferencesCubit>().cachePublicReciters(list);
      setState(() {
        _publicReciters = list;
        _isLoadingPublic = false;
      });
    } catch (_) {
      if (!mounted) return;
      final cached = context.read<AppPreferencesCubit>().state.publicRecitersCache;
      setState(() {
        _publicReciters = cached;
        _isLoadingPublic = false;
      });
    }
  }

  Future<void> _togglePreview(QaidaReciter reciter) async {
    final url = reciter.sampleAudioUrl;
    if (url == null || url.isEmpty) return;

    if (_previewingReciterId == reciter.id) {
      await _previewPlayer.stop();
      if (mounted) setState(() => _previewingReciterId = null);
      return;
    }

    try {
      await _previewPlayer.stop();
      setState(() => _previewingReciterId = reciter.id);
      await _previewPlayer.setUrl(url);
      await _previewPlayer.play();
    } catch (_) {
      if (mounted) setState(() => _previewingReciterId = null);
    }
  }

  Future<void> _selectReciter(QaidaReciter reciter) async {
    final prefsCubit = context.read<AppPreferencesCubit>();
    if (widget.isLessonMode) {
      await prefsCubit.setLessonReciter(widget.lessonId!, reciter);
    } else {
      await prefsCubit.setGlobalReciter(reciter);
    }
    if (!mounted) return;
    Navigator.of(context).pop(
      AudioTeacherSelectionResult(reciter: reciter),
    );
  }

  Future<void> _resetToGlobal() async {
    if (!widget.isLessonMode) return;
    final prefsCubit = context.read<AppPreferencesCubit>();
    await prefsCubit.setLessonReciter(widget.lessonId!, null);
    final globalId = prefsCubit.state.selectedReciterId;
    final globalMeta = prefsCubit.state.resolveReciterMeta(globalId);
    if (!mounted) return;
    Navigator.of(context).pop(
      AudioTeacherSelectionResult(
        reciter: globalMeta,
        resetToGlobal: true,
      ),
    );
  }

  Future<void> _showJoinByCodeDialog() async {
    final l10n = context.l10n;
    String inputCode = "";
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.enterTeacherCodeTitle),
        content: TextFormField(
          textCapitalization: TextCapitalization.characters,
          autofocus: true,
          onChanged: (v) => inputCode = v,
          decoration: InputDecoration(
            hintText: l10n.enterTeacherCodeHint,
            prefixIcon: const Icon(FluentIcons.key_24_regular),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(inputCode.trim()),
            child: Text(l10n.joinWithCodeBtn),
          ),
        ],
      ),
    );

    if (code == null || code.isEmpty || !mounted) return;

    try {
      final reciter = await _manifestDs.joinReciterByCode(code);
      if (!mounted) return;
      await context.read<AppPreferencesCubit>().addJoinedReciter(reciter);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.teacherJoinedSuccess)),
      );
      await _selectReciter(reciter);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst("Exception: ", "")),
        ),
      );
    }
  }

  Future<void> _showReportDialog(QaidaReciter reciter) async {
    final l10n = context.l10n;
    String reason = l10n.reportReasonIncorrect;
    String detailsInput = "";

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.reportAudioTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reciter.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Gap(10),
              RadioGroup<String>(
                groupValue: reason,
                onChanged: (v) {
                  if (v != null) setDialogState(() => reason = v);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final opt in [
                      l10n.reportReasonIncorrect,
                      l10n.reportReasonQuality,
                      l10n.reportReasonOther,
                    ])
                      RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(opt, style: const TextStyle(fontSize: 13)),
                        value: opt,
                      ),
                  ],
                ),
              ),
              const Gap(8),
              TextFormField(
                maxLines: 2,
                onChanged: (v) => detailsInput = v,
                decoration: InputDecoration(
                  hintText: l10n.reportDetailsHint,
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
              child: Text(l10n.submitReportBtn),
            ),
          ],
        ),
      ),
    );

    final details = detailsInput.trim();
    if (submitted != true || !mounted) return;

    try {
      await _manifestDs.reportAudioContent(
        reciterId: reciter.id,
        trackId: widget.trackId,
        lessonId: widget.lessonId,
        reason: reason,
        details: details,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reportSubmittedSuccess)),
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

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final prefs = context.watch<AppPreferencesCubit>().state;

    final effectiveId = widget.isLessonMode
        ? prefs.effectiveReciterIdForLesson(widget.lessonId!)
        : prefs.selectedReciterId;
    final isOverride = widget.isLessonMode &&
        prefs.lessonReciterOverrides.containsKey(widget.lessonId!);

    final defaultReciter = _publicReciters.firstWhere(
      (r) => r.isDefault || r.id == "default",
      orElse: () => QaidaReciter(
        id: "default",
        name: l10n.officialDefaultQari,
        nameEn: "Official Default Qari",
        bio: l10n.officialDefaultQariSub,
        isDefault: true,
        visibility: "public_verified",
      ),
    );

    final q = _searchQuery.trim().toLowerCase();
    final verifiedOthers = _publicReciters.where((r) {
      if (r.isDefault || r.id == "default") return false;
      if (q.isEmpty) return true;
      final hay = [
        r.name,
        r.nameEn ?? "",
        r.title ?? "",
        r.qualification ?? "",
        r.country ?? "",
        r.bio ?? "",
      ].join(" ").toLowerCase();
      return hay.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isLessonMode
              ? l10n.selectLessonTeacherTitle(widget.lessonTitle ?? "")
              : l10n.selectAudioTeacherTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton.icon(
            onPressed: _showJoinByCodeDialog,
            icon: const Icon(FluentIcons.key_20_regular, size: 18),
            label: Text(l10n.joinWithCodeBtn),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: p.emerald,
        onRefresh: _loadPublicReciters,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            if (isOverride)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MushafCard(
                  backgroundColor: p.goldSoft,
                  accentColor: p.gold,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        FluentIcons.person_voice_24_filled,
                        color: p.gold,
                        size: 20,
                      ),
                      const Gap(10),
                      Expanded(
                        child: Text(
                          l10n.thisLessonOverrideBadge,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: p.ink,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _resetToGlobal,
                        child: Text(l10n.useGlobalTeacherBtn),
                      ),
                    ],
                  ),
                ),
              ),

            // 1. Official Default Qari
            _ReciterTileCard(
              reciter: defaultReciter,
              isSelected: effectiveId == "default",
              isOfficialDefault: true,
              isPreviewing: _previewingReciterId == defaultReciter.id,
              isLessonMode: widget.isLessonMode,
              lessonId: widget.lessonId,
              onSelect: () => _selectReciter(defaultReciter),
              onPreview: defaultReciter.sampleAudioUrl != null
                  ? () => _togglePreview(defaultReciter)
                  : null,
            ),
            const Gap(20),

            // 2. My Teachers (Private / Joined via Code)
            Row(
              children: [
                Expanded(
                  child: SectionHeader(
                    title: l10n.myPrivateTeachersTitle,
                    padding: EdgeInsets.zero,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _showJoinByCodeDialog,
                  icon: const Icon(FluentIcons.add_20_regular, size: 16),
                  label: Text(l10n.joinWithCodeBtn),
                ),
              ],
            ),
            const Gap(10),
            if (prefs.joinedReciters.isEmpty)
              MushafCard(
                padding: const EdgeInsets.all(14),
                backgroundColor: p.recessed.withValues(alpha: 0.55),
                child: Text(
                  l10n.noJoinedTeachersYet,
                  style: TextStyle(fontSize: 12.5, color: p.mutedInk),
                ),
              )
            else
              ...prefs.joinedReciters.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ReciterTileCard(
                    reciter: r,
                    isSelected: effectiveId == r.id,
                    isPrivateJoined: true,
                    isPreviewing: _previewingReciterId == r.id,
                    isLessonMode: widget.isLessonMode,
                    lessonId: widget.lessonId,
                    onSelect: () => _selectReciter(r),
                    onPreview: r.sampleAudioUrl != null
                        ? () => _togglePreview(r)
                        : null,
                    onRemoveJoined: () => context
                        .read<AppPreferencesCubit>()
                        .removeJoinedReciter(r.id),
                    onReport: () => _showReportDialog(r),
                  ),
                ),
              ),
            const Gap(20),

            // 3. Verified Public Teachers Directory
            SectionHeader(
              title: l10n.verifiedPublicTeachersTitle,
              padding: EdgeInsets.zero,
            ),
            const Gap(10),
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: l10n.searchTeachersHint,
                prefixIcon: const Icon(FluentIcons.search_24_regular),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = "");
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
              ),
            ),
            const Gap(12),
            if (_isLoadingPublic)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (verifiedOthers.isEmpty)
              MushafCard(
                padding: const EdgeInsets.all(16),
                backgroundColor: p.recessed.withValues(alpha: 0.5),
                child: Text(
                  l10n.noMatchingTeachersFound,
                  style: TextStyle(fontSize: 12.5, color: p.mutedInk),
                ),
              )
            else
              ...verifiedOthers.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ReciterTileCard(
                    reciter: r,
                    isSelected: effectiveId == r.id,
                    isPreviewing: _previewingReciterId == r.id,
                    isLessonMode: widget.isLessonMode,
                    lessonId: widget.lessonId,
                    onSelect: () => _selectReciter(r),
                    onPreview: r.sampleAudioUrl != null
                        ? () => _togglePreview(r)
                        : null,
                    onReport: () => _showReportDialog(r),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReciterTileCard extends StatelessWidget {
  final QaidaReciter reciter;
  final bool isSelected;
  final bool isOfficialDefault;
  final bool isPrivateJoined;
  final bool isPreviewing;
  final bool isLessonMode;
  final String? lessonId;
  final VoidCallback onSelect;
  final VoidCallback? onPreview;
  final VoidCallback? onRemoveJoined;
  final VoidCallback? onReport;

  const _ReciterTileCard({
    required this.reciter,
    required this.isSelected,
    this.isOfficialDefault = false,
    this.isPrivateJoined = false,
    this.isPreviewing = false,
    this.isLessonMode = false,
    this.lessonId,
    required this.onSelect,
    this.onPreview,
    this.onRemoveJoined,
    this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final subtitleParts = <String>[
      if (reciter.qualification != null && reciter.qualification!.isNotEmpty)
        reciter.qualification!,
      if (reciter.country != null && reciter.country!.isNotEmpty)
        reciter.country!,
      if (!isOfficialDefault && reciter.approvedLessonCount > 0)
        l10n.approvedLessonsSummary(reciter.approvedLessonCount),
    ];

    return MushafCard(
      onTap: onSelect,
      backgroundColor: isSelected ? p.emeraldSoft.withValues(alpha: 0.7) : null,
      accentColor: isSelected ? p.emerald : null,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: isOfficialDefault
                    ? p.emerald.withValues(alpha: 0.14)
                    : p.goldSoft,
                child: Icon(
                  isOfficialDefault
                      ? FluentIcons.shield_checkmark_24_filled
                      : FluentIcons.person_voice_24_filled,
                  color: isOfficialDefault ? p.emerald : p.gold,
                  size: 20,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            reciter.displayName(preferEnglish: !l10n.isBangla),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              color: p.ink,
                            ),
                          ),
                        ),
                        const Gap(6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isPrivateJoined && !reciter.isVerifiedPublic
                                ? p.goldSoft
                                : p.emeraldSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isPrivateJoined && !reciter.isVerifiedPublic
                                ? l10n.privateBadge
                                : l10n.verifiedBadge,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color:
                                  isPrivateJoined && !reciter.isVerifiedPublic
                                      ? p.gold
                                      : p.emerald,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (subtitleParts.isNotEmpty) ...[
                      const Gap(2),
                      Text(
                        subtitleParts.join(" · "),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: p.mutedInk),
                      ),
                    ] else if (reciter.bio != null && reciter.bio!.isNotEmpty) ...[
                      const Gap(2),
                      Text(
                        reciter.bio!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: p.mutedInk),
                      ),
                    ],
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  FluentIcons.checkmark_circle_24_filled,
                  color: p.emerald,
                ),
              if (onRemoveJoined != null || onReport != null)
                PopupMenuButton<String>(
                  onSelected: (val) {
                    if (val == "remove") onRemoveJoined?.call();
                    if (val == "report") onReport?.call();
                  },
                  itemBuilder: (_) => [
                    if (onReport != null)
                      PopupMenuItem(
                        value: "report",
                        child: Text(l10n.reportAudioTitle),
                      ),
                    if (onRemoveJoined != null)
                      PopupMenuItem(
                        value: "remove",
                        child: Text(l10n.deleteBtn),
                      ),
                  ],
                ),
            ],
          ),
          if (onPreview != null ||
              (isLessonMode &&
                  lessonId != null &&
                  reciter.hasLesson(lessonId!) &&
                  !isOfficialDefault)) ...[
            const Gap(8),
            Row(
              children: [
                if (onPreview != null)
                  OutlinedButton.icon(
                    onPressed: onPreview,
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: Icon(
                      isPreviewing
                          ? FluentIcons.stop_20_filled
                          : FluentIcons.play_20_filled,
                      size: 15,
                    ),
                    label: Text(
                      isPreviewing ? l10n.stopPreviewBtn : l10n.previewVoiceBtn,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                const Spacer(),
                if (isLessonMode &&
                    lessonId != null &&
                    reciter.hasLesson(lessonId!) &&
                    !isOfficialDefault)
                  Text(
                    l10n.lessonVerifiedBadge,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: p.emerald,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
