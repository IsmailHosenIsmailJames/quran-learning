import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/add_lesson_item_sheet.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";
import "package:just_audio/just_audio.dart";
import "package:path_provider/path_provider.dart";
import "package:record/record.dart";

class MakhrajDetailSheet extends StatefulWidget {
  final QaidaItem item;
  final String scriptType;
  final VoidCallback onPlayAudio;
  final QaidaLesson? lesson;
  final String? trackId;

  const MakhrajDetailSheet({
    super.key,
    required this.item,
    required this.scriptType,
    required this.onPlayAudio,
    this.lesson,
    this.trackId,
  });

  static Future<void> show({
    required BuildContext context,
    required QaidaItem item,
    required String scriptType,
    required VoidCallback onPlayAudio,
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

  bool _isRecording = false;
  String? _recordedFilePath;
  bool _isPlayingUserVoice = false;

  @override
  void initState() {
    super.initState();
    _userPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingUserVoice = state.playing &&
              state.processingState != ProcessingState.completed;
        });
      }
    });
  }

  @override
  void dispose() {
    _recorder.dispose();
    _userPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      // Stop recording
      final path = await _recorder.stop();
      if (mounted) {
        setState(() {
          _isRecording = false;
          _recordedFilePath = path;
        });
      }
    } else {
      // Start recording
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
      } else {
        Fluttertoast.showToast(msg: "মাইক্রোফোন পারমিশন প্রয়োজন");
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    final arabicText = qaidaArabicText(widget.item, widget.scriptType);
    final fontFamily = qaidaArabicFontFamily(widget.scriptType);

    final makhraj = widget.item.makhraj;
    final forms = widget.item.forms;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Bottom sheet drag handle
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: theme.dividerColor.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const Gap(16),

              // Header Row: Character & Name
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Prominent Arabic Character
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      arabicText,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 44,
                        color: primaryColor,
                        height: widget.scriptType == "indopak" ? 1.6 : 1.3,
                      ),
                    ),
                  ),

                  const Gap(16),

                  // Transliteration & Tajweed Tag
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.item.transliterationBn.isNotEmpty
                              ? widget.item.transliterationBn
                              : widget.item.transliterationEn,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (widget.item.transliterationEn.isNotEmpty) ...[
                          const Gap(2),
                          Text(
                            widget.item.transliterationEn,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.hintColor,
                            ),
                          ),
                        ],
                        if (widget.item.tajweedTag != "none") ...[
                          const Gap(6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.teal.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.item.tajweedTag.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Listen Teacher Button
                  IconButton.filled(
                    onPressed: widget.onPlayAudio,
                    icon: const Icon(FluentIcons.speaker_2_24_filled),
                    tooltip: "ওস্তাদের উচ্চারণ শুনুন",
                  ),
                ],
              ),

              const Gap(20),

              // Makhraj Articulation Details Card
              if (makhraj != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.4)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            FluentIcons.sound_wave_circle_24_regular,
                            size: 20,
                            color: primaryColor,
                          ),
                          const Gap(8),
                          Expanded(
                            child: Text(
                              makhraj.titleBn,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (makhraj.titleEn != null) ...[
                        const Gap(2),
                        Text(
                          makhraj.titleEn!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                      const Gap(10),
                      Text(
                        makhraj.guideBn,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                      if (makhraj.guideEn != null) ...[
                        const Gap(8),
                        Text(
                          makhraj.guideEn!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.4,
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Gap(16),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(FluentIcons.info_24_regular, color: Colors.amber),
                      Gap(12),
                      Expanded(
                        child: Text(
                          "এই শব্দের সাথে এখনো মাখরাজের তথ্য যোগ করা হয়নি।",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(16),
              ],

              // Edit Custom Vocabulary & Makhraj Button (if lesson context provided)
              if (widget.lesson != null) ...[
                FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    AddLessonItemSheet.show(
                      context: context,
                      trackId: widget.trackId ?? widget.lesson!.trackId,
                      lesson: widget.lesson!,
                      existingItem: widget.item,
                    );
                  },
                  icon: const Icon(FluentIcons.mic_sparkle_20_filled,
                      color: Colors.teal, size: 20),
                  label: Text(
                    widget.item.isCustom
                        ? "এই শব্দ, মাখরাজ ও ওস্তাদের অডিও সম্পাদনা"
                        : "এই শব্দের মাখরাজ পরিবর্তন বা নতুন অডিও রেকর্ড করুন",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const Gap(16),
              ],

              // Self-Record & Compare Section (নিজের কণ্ঠ রেকর্ড ও তুলনা)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(FluentIcons.mic_24_regular,
                            size: 18, color: primaryColor),
                        const Gap(8),
                        Text(
                          "নিজের উচ্চারণ রেকর্ড ও তুলনা",
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Gap(12),
                    Row(
                      children: [
                        // Record/Stop Button
                        FilledButton.icon(
                          onPressed: _toggleRecording,
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                _isRecording ? Colors.red : primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: Icon(
                            _isRecording
                                ? Icons.stop_rounded
                                : Icons.fiber_manual_record_rounded,
                            size: 16,
                          ),
                          label: Text(_isRecording ? "রেকর্ডিং থামান" : "রেকর্ড করুন"),
                        ),
                        const Gap(10),

                        // Play My Voice Button
                        if (_recordedFilePath != null && !_isRecording) ...[
                          OutlinedButton.icon(
                            onPressed: _playUserRecording,
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: Icon(
                              _isPlayingUserVoice
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 18,
                            ),
                            label: const Text("আমার উচ্চারণ"),
                          ),
                          const Gap(8),
                          // Compare Teacher Button
                          IconButton.filledTonal(
                            onPressed: widget.onPlayAudio,
                            icon: const Icon(FluentIcons.speaker_2_16_filled),
                            tooltip: "ওস্তাদের সাথে মেলান",
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const Gap(20),

              // Letter Shapes (Forms) Breakdown
              if (forms != null &&
                  (forms.initial != null ||
                      forms.medial != null ||
                      forms.finalForm != null)) ...[
                Text(
                  "হরফের রূপভেদ (Letter Forms)",
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Gap(10),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    children: [
                      _buildFormCard(
                        context: context,
                        label: "একক",
                        character: forms.isolated ?? arabicText,
                        fontFamily: fontFamily,
                      ),
                      const Gap(8),
                      _buildFormCard(
                        context: context,
                        label: "শুরুতে",
                        character: forms.initial ?? "-",
                        fontFamily: fontFamily,
                      ),
                      const Gap(8),
                      _buildFormCard(
                        context: context,
                        label: "মাঝে",
                        character: forms.medial ?? "-",
                        fontFamily: fontFamily,
                      ),
                      const Gap(8),
                      _buildFormCard(
                        context: context,
                        label: "শেষে",
                        character: forms.finalForm ?? "-",
                        fontFamily: fontFamily,
                      ),
                    ],
                  ),
                ),
                const Gap(16),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard({
    required BuildContext context,
    required String label,
    required String character,
    required String fontFamily,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.dividerColor.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          children: [
            Text(
              character,
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 28,
              ),
            ),
            const Gap(4),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.hintColor,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
