import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:just_audio/just_audio.dart";
import "package:path_provider/path_provider.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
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

  bool _isRecording = false;
  String? _recordedFilePath;
  bool _isPlayingUserVoice = false;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _loadBookmark();
    _userPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingUserVoice = state.playing &&
              state.processingState != ProcessingState.completed;
        });
      }
    });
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
                ? "বুকমার্কে সংরক্ষিত হয়েছে"
                : "বুকমার্ক থেকে সরানো হয়েছে",
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  void dispose() {
    _recorder.dispose();
    _userPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final path = await _recorder.stop();
      if (mounted) {
        setState(() {
          _isRecording = false;
          _recordedFilePath = path;
        });
      }
    } else {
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
          const SnackBar(content: Text("মাইক্রোফোন ব্যবহারের অনুমতি প্রয়োজন")),
        );
      }
    }
  }

  Future<void> _playUserRecording() async {
    if (_recordedFilePath == null) return;
    if (_userPlayer.playing) {
      await _userPlayer.stop();
    } else {
      await _userPlayer.stop();
      await _userPlayer.setFilePath(_recordedFilePath!);
      await _userPlayer.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isTeacherMode =
        context.watch<AppPreferencesCubit>().state.isTeacherMode;

    final arabicText = qaidaArabicText(widget.item, widget.scriptType);
    final fontFamily = qaidaArabicFontFamily(widget.scriptType);
    final makhraj = widget.item.makhraj;
    final forms = widget.item.forms;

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
                          widget.item.transliterationBn.isNotEmpty
                              ? widget.item.transliterationBn
                              : widget.item.transliterationEn,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                          ),
                        ),
                        if (widget.item.transliterationEn.isNotEmpty) ...[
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
                            label: widget.item.tajweedTag.toUpperCase(),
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
                          tooltip: "বুকমার্ক",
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
                      label: const Text("উচ্চারণ শুনুন"),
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
                      label: const Text("ধীরে (০.৭x)"),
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
              if (makhraj != null) ...[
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
                              makhraj.titleBn,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: p.emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (makhraj.titleEn != null &&
                          makhraj.titleEn!.isNotEmpty) ...[
                        const Gap(2),
                        Text(
                          makhraj.titleEn!,
                          style: TextStyle(fontSize: 11.5, color: p.mutedInk),
                        ),
                      ],
                      const Gap(8),
                      Text(
                        makhraj.guideBn,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          color: p.ink,
                        ),
                      ),
                      if (makhraj.guideEn != null &&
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
              if (widget.item.hintBn != null &&
                  widget.item.hintBn!.isNotEmpty) ...[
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
                          widget.item.hintBn!,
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

              // Self-Record & Compare
              MushafCard(
                backgroundColor: p.recessed.withValues(alpha: 0.45),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          FluentIcons.mic_20_regular,
                          size: 18,
                          color: p.emerald,
                        ),
                        const Gap(8),
                        Text(
                          "নিজের উচ্চারণ রেকর্ড ও তুলনা",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: p.ink,
                          ),
                        ),
                      ],
                    ),
                    const Gap(10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _toggleRecording,
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                _isRecording ? p.danger : p.emerald,
                          ),
                          icon: Icon(
                            _isRecording
                                ? Icons.stop_rounded
                                : Icons.fiber_manual_record_rounded,
                            size: 16,
                          ),
                          label: Text(
                            _isRecording ? "রেকর্ডিং থামান" : "নিজে বলুন",
                          ),
                        ),
                        if (_recordedFilePath != null && !_isRecording)
                          OutlinedButton.icon(
                            onPressed: _playUserRecording,
                            icon: Icon(
                              _isPlayingUserVoice
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 18,
                            ),
                            label: const Text("আমার কণ্ঠ"),
                          ),
                      ],
                    ),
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
                  "হরফের রূপভেদ (আকৃতি)",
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
                        label: "একক",
                        character: forms.isolated ?? arabicText,
                        fontFamily: fontFamily,
                      ),
                      const Gap(8),
                      _FormTile(
                        label: "শুরুতে",
                        character: forms.initial ?? "-",
                        fontFamily: fontFamily,
                      ),
                      const Gap(8),
                      _FormTile(
                        label: "মাঝে",
                        character: forms.medial ?? "-",
                        fontFamily: fontFamily,
                      ),
                      const Gap(8),
                      _FormTile(
                        label: "শেষে",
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
                        ? "উস্তাদ সম্পাদনা (শব্দ, মাখরাজ ও অডিও)"
                        : "উস্তাদ নোট / কাস্টম সংস্করণ তৈরি করুন",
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
