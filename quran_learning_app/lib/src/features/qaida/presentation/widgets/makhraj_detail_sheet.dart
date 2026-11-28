import "dart:async";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:just_audio/just_audio.dart";
import "package:path_provider/path_provider.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/letter_tracing_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/add_lesson_item_sheet.dart";
import "package:record/record.dart";

/// Rich Focus Inspection Sheet for any Qaida item:
/// Makhraj articulation, letter forms, normal & slow audio, self-record compare,
/// bookmarking, tracing practice, and Teacher-only editing.
class MakhrajDetailSheet extends StatefulWidget {
  final QaidaItem item;
  final String scriptType;
  final VoidCallback onPlayAudio;
  final VoidCallback? onPlaySlowAudio;
  final QaidaLesson? lesson;
  final String? trackId;

  const MakhrajDetailSheet({
    super.key,
    required this.item,
    required this.scriptType,
    required this.onPlayAudio,
    this.onPlaySlowAudio,
    this.lesson,
    this.trackId,
  });

  static Future<void> show({
    required BuildContext context,
    required QaidaItem item,
    required String scriptType,
    required VoidCallback onPlayAudio,
    VoidCallback? onPlaySlowAudio,
    QaidaLesson? lesson,
    String? trackId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MakhrajDetailSheet(
        item: item,
        scriptType: scriptType,
        onPlayAudio: onPlayAudio,
        onPlaySlowAudio: onPlaySlowAudio,
        lesson: lesson,
        trackId: trackId,
      ),
    );
  }

  @override
  State<MakhrajDetailSheet> createState() => _MakhrajDetailSheetState();
}

class _MakhrajDetailSheetState extends State<MakhrajDetailSheet> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _userPlayer = AudioPlayer();
  final QaidaProgressHiveDataSource _hiveDs =
      getIt<QaidaProgressHiveDataSource>();
  late final QaidaAudioEngine? _audioEngine =
      getIt.isRegistered<QaidaAudioEngine>() ? getIt<QaidaAudioEngine>() : null;

  StreamSubscription<PlayerState>? _userPlayerSub;
  StreamSubscription<String?>? _qariItemSub;
  StreamSubscription<bool>? _qariPlayingSub;

  bool _isRecording = false;
  String? _recordedFilePath;
  bool _isPlayingUserVoice = false;
  bool _isPlayingQariVoice = false;
  bool _isComparePlaying = false;
  int _compareSeqToken = 0;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _loadBookmark();
    _userPlayerSub = _userPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingUserVoice = state.playing &&
              state.processingState != ProcessingState.completed;
        });
      }
    });
    final engine = _audioEngine;
    if (engine != null) {
      _qariItemSub = engine.activeItemIdStream.listen((_) => _syncQariState());
      _qariPlayingSub = engine.isPlayingStream.listen((_) => _syncQariState());
    }
  }

  void _syncQariState() {
    final engine = _audioEngine;
    if (!mounted || engine == null) return;
    final playingThis = engine.currentlyPlayingItemId == widget.item.itemId &&
        engine.isPlaying;
    if (playingThis != _isPlayingQariVoice) {
      setState(() => _isPlayingQariVoice = playingThis);
    }
  }

  Future<void> _loadBookmark() async {
    final lessonId = widget.lesson?.lessonId ?? "";
    if (lessonId.isEmpty) return;
    final bookmarked =
        await _hiveDs.isBookmarked(lessonId, widget.item.itemId);
    if (mounted) setState(() => _isBookmarked = bookmarked);
  }

  Future<void> _toggleBookmark() async {
    final lessonId = widget.lesson?.lessonId ?? "";
    if (lessonId.isEmpty) return;
    final next = await _hiveDs.toggleBookmark(lessonId, widget.item.itemId);
    if (mounted) {
      setState(() => _isBookmarked = next);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            next
                ? context.l10n.savedToBookmarks
                : context.l10n.removedFromBookmarks,
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  void dispose() {
    _compareSeqToken++;
    _userPlayerSub?.cancel();
    _qariItemSub?.cancel();
    _qariPlayingSub?.cancel();
    _recorder.dispose();
    _userPlayer.dispose().catchError((_) {});
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    _compareSeqToken++;
    if (_isComparePlaying && mounted) {
      setState(() => _isComparePlaying = false);
    }
    if (_isRecording) {
      final path = await _recorder.stop();
      if (mounted) {
        setState(() {
          _isRecording = false;
          _recordedFilePath = path;
        });
      }
    } else {
      await _userPlayer.stop();
      await _audioEngine?.stop();
      if (await _recorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final path =
            "${tempDir.path}/qaida_rec_${widget.item.itemId}_${DateTime.now().millisecondsSinceEpoch}.m4a";
        await _recorder.start(const RecordConfig(), path: path);
        if (mounted) {
          setState(() {
            _isRecording = true;
            _recordedFilePath = null;
          });
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.micPermissionNeeded)),
        );
      }
    }
  }

  Future<void> _playQariVoice() async {
    _compareSeqToken++;
    if (_isComparePlaying && mounted) {
      setState(() => _isComparePlaying = false);
    }
    await _userPlayer.stop();
    widget.onPlayAudio();
  }

  Future<void> _playUserRecording() async {
    if (_recordedFilePath == null) return;
    _compareSeqToken++;
    if (_isComparePlaying && mounted) {
      setState(() => _isComparePlaying = false);
    }
    if (_userPlayer.playing) {
      await _userPlayer.stop();
    } else {
      await _audioEngine?.stop();
      await _userPlayer.stop();
      await _userPlayer.setFilePath(_recordedFilePath!);
      await _userPlayer.play();
    }
  }

  Future<void> _playCompareSequence() async {
    if (_recordedFilePath == null) return;
    if (_isComparePlaying) {
      _compareSeqToken++;
      await _audioEngine?.stop();
      await _userPlayer.stop();
      if (mounted) setState(() => _isComparePlaying = false);
      return;
    }

    final token = ++_compareSeqToken;
    setState(() => _isComparePlaying = true);

    try {
      await _userPlayer.stop();
      widget.onPlayAudio();

      final engine = _audioEngine;
      if (engine != null) {
        // Give async playItem a brief moment to start before awaiting completion.
        await Future.delayed(const Duration(milliseconds: 220));
        if (token != _compareSeqToken || !mounted) return;
        if (engine.currentlyPlayingItemId != null || engine.isPlaying) {
          await engine.activeItemIdStream
              .firstWhere((id) => id == null || token != _compareSeqToken)
              .timeout(const Duration(seconds: 8), onTimeout: () => null);
        }
      }

      if (token != _compareSeqToken || !mounted) return;
      await Future.delayed(const Duration(milliseconds: 350));
      if (token != _compareSeqToken || !mounted || _recordedFilePath == null) {
        return;
      }

      await _userPlayer.stop();
      await _userPlayer.setFilePath(_recordedFilePath!);
      await _userPlayer.play();
      await _userPlayer.playerStateStream
          .firstWhere(
            (s) =>
                s.processingState == ProcessingState.completed ||
                token != _compareSeqToken,
          )
          .timeout(const Duration(seconds: 8), onTimeout: () => _userPlayer.playerState);
    } finally {
      if (token == _compareSeqToken && mounted) {
        setState(() => _isComparePlaying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final isTeacherMode =
        context.watch<AppPreferencesCubit>().state.isTeacherMode;

    final arabicText = qaidaArabicText(widget.item, widget.scriptType);
    final fontFamily = qaidaArabicFontFamily(widget.scriptType);
    final makhraj = widget.item.makhraj;
    final forms = widget.item.forms;
    final primaryTranslit = widget.item.localizedTransliteration(l10n);
    final hint = widget.item.localizedHint(l10n);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: p.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const Gap(16),

              // Header: Arabic Specimen + Name + Audio / Bookmark
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: p.emeraldSoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: p.emerald.withValues(alpha: 0.35),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        arabicText,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 44,
                          color: p.emerald,
                          height: widget.scriptType == "indopak" ? 1.45 : 1.2,
                        ),
                      ),
                    ),
                  ),
                  const Gap(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          primaryTranslit,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                          ),
                        ),
                        if (l10n.isBangla &&
                            widget.item.transliterationEn.isNotEmpty) ...[
                          const Gap(2),
                          Text(
                            widget.item.transliterationEn,
                            style: TextStyle(
                              fontSize: 13,
                              color: p.mutedInk,
                            ),
                          ),
                        ],
                        if (widget.item.tajweedTag != "none") ...[
                          const Gap(6),
                          TajweedRulePill(
                            label:
                                l10n.tajweedTagPillLabel(widget.item.tajweedTag),
                            color:
                                tajweedColorForTag(widget.item.tajweedTag, p),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      if (widget.lesson != null)
                        IconButton(
                          onPressed: _toggleBookmark,
                          icon: Icon(
                            _isBookmarked
                                ? FluentIcons.bookmark_24_filled
                                : FluentIcons.bookmark_24_regular,
                            color: _isBookmarked ? p.gold : p.mutedInk,
                          ),
                          tooltip: l10n.bookmarkTooltip,
                        ),
                    ],
                  ),
                ],
              ),

              const Gap(14),

              // Audio Playback Row (Normal & Slow 0.7x + Trace Writing)
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: widget.onPlayAudio,
                      icon: const Icon(
                        FluentIcons.speaker_2_20_filled,
                        size: 18,
                      ),
                      label: Text(l10n.listenPronunciation),
                    ),
                  ),
                  if (widget.onPlaySlowAudio != null) ...[
                    const Gap(8),
                    OutlinedButton.icon(
                      onPressed: widget.onPlaySlowAudio,
                      icon: const Icon(
                        FluentIcons.top_speed_20_regular,
                        size: 17,
                      ),
                      label: Text(l10n.slowSpeed),
                    ),
                  ],
                  const Gap(8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LetterTracingScreen(
                            items: widget.lesson?.items ?? [widget.item],
                            initialIndex: widget.lesson != null
                                ? widget.lesson!.items
                                    .indexOf(widget.item)
                                    .clamp(0, widget.lesson!.items.length - 1)
                                : 0,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    child: const Icon(FluentIcons.pen_20_regular, size: 18),
                  ),
                ],
              ),

              const Gap(16),

              // Makhraj Articulation Card
              if (makhraj != null &&
                  (makhraj.localizedTitle(l10n).isNotEmpty ||
                      makhraj.localizedGuide(l10n).isNotEmpty)) ...[
                MushafCard(
                  backgroundColor: p.recessed.withValues(alpha: 0.55),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            FluentIcons.sound_wave_circle_24_regular,
                            size: 20,
                            color: p.emerald,
                          ),
                          const Gap(8),
                          Expanded(
                            child: Text(
                              makhraj.localizedTitle(l10n),
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: p.emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (l10n.isBangla &&
                          makhraj.titleEn != null &&
                          makhraj.titleEn!.isNotEmpty) ...[
                        const Gap(2),
                        Text(
                          makhraj.titleEn!,
                          style: TextStyle(fontSize: 11.5, color: p.mutedInk),
                        ),
                      ],
                      const Gap(8),
                      Text(
                        makhraj.localizedGuide(l10n),
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          color: p.ink,
                        ),
                      ),
                      if (l10n.isBangla &&
                          makhraj.guideEn != null &&
                          makhraj.guideEn!.isNotEmpty) ...[
                        const Gap(6),
                        Text(
                          makhraj.guideEn!,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: p.mutedInk,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Gap(14),
              ],

              // Hint Card if present
              if (hint != null && hint.isNotEmpty) ...[
                MushafCard(
                  backgroundColor: p.goldSoft.withValues(alpha: 0.65),
                  accentColor: p.gold,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        FluentIcons.lightbulb_20_regular,
                        size: 18,
                        color: p.gold,
                      ),
                      const Gap(8),
                      Expanded(
                        child: Text(
                          hint,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(14),
              ],

              // Self-Record & Side-by-Side Qari Compare
              MushafCard(
                backgroundColor: p.recessed.withValues(alpha: 0.45),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          FluentIcons.mic_20_regular,
                          size: 18,
                          color: p.emerald,
                        ),
                        const Gap(8),
                        Expanded(
                          child: Text(
                            l10n.recordAndCompareTitle,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: p.ink,
                            ),
                          ),
                        ),
                        if (_recordedFilePath != null && !_isRecording)
                          InkWell(
                            onTap: _toggleRecording,
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.refresh_rounded,
                                    size: 15,
                                    color: p.mutedInk,
                                  ),
                                  const Gap(4),
                                  Text(
                                    l10n.reRecord,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.mutedInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Gap(12),
                    Row(
                      children: [
                        Expanded(
                          child: _VoiceCompareButton(
                            icon: _isPlayingQariVoice
                                ? FluentIcons.speaker_2_24_filled
                                : FluentIcons.speaker_2_20_regular,
                            label: l10n.qariVoice,
                            subtitle: _isPlayingQariVoice
                                ? l10n.playing
                                : l10n.listen,
                            accentColor: p.emerald,
                            isActive: _isPlayingQariVoice,
                            onTap: _playQariVoice,
                          ),
                        ),
                        const Gap(10),
                        Expanded(
                          child: _recordedFilePath != null && !_isRecording
                              ? _VoiceCompareButton(
                                  icon: _isPlayingUserVoice
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  label: l10n.myVoice,
                                  subtitle: _isPlayingUserVoice
                                      ? l10n.playing
                                      : l10n.listen,
                                  accentColor: p.gold,
                                  isActive: _isPlayingUserVoice,
                                  onTap: _playUserRecording,
                                )
                              : _VoiceCompareButton(
                                  icon: _isRecording
                                      ? Icons.stop_rounded
                                      : Icons.fiber_manual_record_rounded,
                                  label: _isRecording
                                      ? l10n.stopRecording
                                      : l10n.speakYourself,
                                  subtitle: _isRecording
                                      ? l10n.recordingDots
                                      : l10n.recordLabel,
                                  accentColor:
                                      _isRecording ? p.danger : p.gold,
                                  isActive: _isRecording,
                                  onTap: _toggleRecording,
                                ),
                        ),
                      ],
                    ),
                    if (_recordedFilePath != null && !_isRecording) ...[
                      const Gap(10),
                      FilledButton.tonalIcon(
                        onPressed: _playCompareSequence,
                        style: FilledButton.styleFrom(
                          backgroundColor: _isComparePlaying
                              ? p.emerald.withValues(alpha: 0.16)
                              : p.paper,
                          foregroundColor: p.emerald,
                          side: BorderSide(color: p.border),
                        ),
                        icon: Icon(
                          _isComparePlaying
                              ? Icons.stop_rounded
                              : FluentIcons.arrow_swap_20_regular,
                          size: 18,
                        ),
                        label: Text(
                          _isComparePlaying
                              ? l10n.stopComparison
                              : l10n.playSequentially,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Letter Shapes (Forms) Breakdown
              if (forms != null &&
                  (forms.initial != null ||
                      forms.medial != null ||
                      forms.finalForm != null)) ...[
                const Gap(16),
                Text(
                  l10n.letterFormsTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: p.ink,
                  ),
                ),
                const Gap(10),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    children: [
                      _FormTile(
                        label: l10n.formIsolated,
                        character: forms.isolated ?? arabicText,
                        fontFamily: fontFamily,
                      ),
                      const Gap(8),
                      _FormTile(
                        label: l10n.formInitial,
                        character: forms.initial ?? "-",
                        fontFamily: fontFamily,
                      ),
                      const Gap(8),
                      _FormTile(
                        label: l10n.formMedial,
                        character: forms.medial ?? "-",
                        fontFamily: fontFamily,
                      ),
                      const Gap(8),
                      _FormTile(
                        label: l10n.formFinal,
                        character: forms.finalForm ?? "-",
                        fontFamily: fontFamily,
                      ),
                    ],
                  ),
                ),
              ],

              // Teacher-only edit footer
              if (isTeacherMode && widget.lesson != null) ...[
                const Gap(16),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    AddLessonItemSheet.show(
                      context: context,
                      trackId: widget.trackId ?? widget.lesson!.trackId,
                      lesson: widget.lesson!,
                      existingItem: widget.item,
                    );
                  },
                  icon: Icon(
                    FluentIcons.edit_20_regular,
                    size: 18,
                    color: p.gold,
                  ),
                  label: Text(
                    widget.item.isCustom
                        ? l10n.teacherEditCustom
                        : l10n.teacherCreateCustom,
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

class _FormTile extends StatelessWidget {
  final String label;
  final String character;
  final String fontFamily;

  const _FormTile({
    required this.label,
    required this.character,
    required this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: MushafCard(
        backgroundColor: p.recessed.withValues(alpha: 0.45),
        padding: const EdgeInsets.symmetric(vertical: 10),
        borderRadius: 12,
        child: Column(
          children: [
            Text(
              character,
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 28,
                color: p.ink,
              ),
            ),
            const Gap(4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: p.mutedInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceCompareButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color accentColor;
  final bool isActive;
  final VoidCallback onTap;

  const _VoiceCompareButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accentColor,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MushafCard(
      isActive: isActive,
      accentColor: accentColor,
      backgroundColor: isActive
          ? accentColor.withValues(alpha: 0.14)
          : p.paper,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      borderRadius: 14,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: accentColor),
          ),
          const Gap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: p.ink,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isActive ? accentColor : p.mutedInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
