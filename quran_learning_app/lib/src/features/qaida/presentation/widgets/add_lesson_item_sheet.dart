import "dart:io";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:just_audio/just_audio.dart";
import "package:path_provider/path_provider.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:record/record.dart";

/// 100% local Teacher Vocabulary & Makhraj Item Authoring Sheet.
class AddLessonItemSheet extends StatefulWidget {
  final String trackId;
  final QaidaLesson lesson;
  final QaidaItem? existingItem;
  final VoidCallback? onItemSaved;

  const AddLessonItemSheet({
    super.key,
    required this.trackId,
    required this.lesson,
    this.existingItem,
    this.onItemSaved,
  });

  static Future<void> show({
    required BuildContext context,
    required String trackId,
    required QaidaLesson lesson,
    QaidaItem? existingItem,
    VoidCallback? onItemSaved,
  }) {
    Widget sheet = AddLessonItemSheet(
      trackId: trackId,
      lesson: lesson,
      existingItem: existingItem,
      onItemSaved: onItemSaved,
    );

    try {
      context.read<QaidaLessonCubit>();
    } catch (_) {
      sheet = BlocProvider(
        create: (_) => getIt<QaidaLessonCubit>()..initLesson(lesson),
        child: sheet,
      );
    }

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => sheet,
    );
  }

  @override
  State<AddLessonItemSheet> createState() => _AddLessonItemSheetState();
}

class _AddLessonItemSheetState extends State<AddLessonItemSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _arabicIndopakCtrl;
  late TextEditingController _arabicUthmaniCtrl;
  late TextEditingController _transliterationBnCtrl;
  late TextEditingController _transliterationEnCtrl;
  late TextEditingController _makhrajTitleBnCtrl;
  late TextEditingController _makhrajGuideBnCtrl;
  late TextEditingController _hintBnCtrl;

  String _selectedTajweedTag = "none";
  int _selectedMakhrajPresetId = 0;
  String _selectedZoneKey = "lisan";
  bool _separateUthmani = false;
  String _previewScript = "indopak";
  bool _isSaving = false;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  bool _isRecordingVoice = false;
  String? _recordedAudioPath;
  bool _isPlayingVoice = false;

  final List<MakhrajPreset> _presets = MakhrajPreset.authentic17Presets;

  final List<Map<String, String>> _tajweedOptions = const [
    {"value": "none", "label": "সাধারণ হরফ / শব্দ"},
    {"value": "heavy", "label": "মোটা বা ইস্তিলা হরফ"},
    {"value": "qalqalah", "label": "ক্বলক্বলাহ"},
    {"value": "ghunnah", "label": "গুন্নাহ"},
    {"value": "wajib_ghunnah", "label": "ওয়াজিব গুন্নাহ (نّ, مّ)"},
    {"value": "madd", "label": "মাদের হরফ (টেনে পড়া)"},
    {"value": "ikhfa", "label": "ইখফা"},
    {"value": "idgham", "label": "ইদগাম"},
    {"value": "iqlab", "label": "ইক্বলাব"},
    {"value": "meem_sakin", "label": "মীম সাকিন"},
    {"value": "raa_rule", "label": "র-এর কায়েদা"},
  ];

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;

    _arabicIndopakCtrl = TextEditingController(text: item?.arabicIndopak ?? "");
    _arabicUthmaniCtrl = TextEditingController(text: item?.arabicUthmani ?? "");
    _transliterationBnCtrl =
        TextEditingController(text: item?.transliterationBn ?? "");
    _transliterationEnCtrl =
        TextEditingController(text: item?.transliterationEn ?? "");
    _makhrajTitleBnCtrl =
        TextEditingController(text: item?.makhraj?.titleBn ?? "");
    _makhrajGuideBnCtrl =
        TextEditingController(text: item?.makhraj?.guideBn ?? "");
    _hintBnCtrl = TextEditingController(text: item?.hintBn ?? "");

    _selectedTajweedTag = item?.tajweedTag ?? "none";
    _selectedZoneKey = item?.makhraj?.zoneKey ?? "lisan";

    if (item?.makhraj != null) {
      final match = _presets.indexWhere(
        (p) =>
            p.titleBn == item!.makhraj!.titleBn ||
            p.guideBn == item.makhraj!.guideBn,
      );
      _selectedMakhrajPresetId = match >= 0 ? _presets[match].id : -1;
    }

    if (item != null &&
        item.arabicUthmani != item.arabicIndopak &&
        item.arabicUthmani.isNotEmpty) {
      _separateUthmani = true;
    }

    _player.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingVoice = state.playing &&
              state.processingState != ProcessingState.completed;
        });
      }
    });
  }

  @override
  void dispose() {
    _arabicIndopakCtrl.dispose();
    _arabicUthmaniCtrl.dispose();
    _transliterationBnCtrl.dispose();
    _transliterationEnCtrl.dispose();
    _makhrajTitleBnCtrl.dispose();
    _makhrajGuideBnCtrl.dispose();
    _hintBnCtrl.dispose();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  void _onPresetChanged(int? presetId) {
    if (presetId == null) return;
    setState(() {
      _selectedMakhrajPresetId = presetId;
      if (presetId > 0) {
        final preset = _presets.firstWhere((p) => p.id == presetId);
        _makhrajTitleBnCtrl.text = preset.titleBn;
        _makhrajGuideBnCtrl.text = preset.guideBn;
        _selectedZoneKey = preset.zoneKey;
      } else if (presetId == 0) {
        _makhrajTitleBnCtrl.clear();
        _makhrajGuideBnCtrl.clear();
      }
    });
  }

  Future<void> _toggleVoiceRecording() async {
    if (_isRecordingVoice) {
      final path = await _recorder.stop();
      setState(() {
        _isRecordingVoice = false;
        _recordedAudioPath = path;
      });
    } else {
      if (await _recorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final path =
            "${tempDir.path}/custom_item_${DateTime.now().millisecondsSinceEpoch}.m4a";
        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: path,
        );
        setState(() {
          _isRecordingVoice = true;
          _recordedAudioPath = null;
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("মাইক্রোফোন ব্যবহারের অনুমতি প্রয়োজন")),
        );
      }
    }
  }

  Future<void> _playVoiceRecording() async {
    if (_recordedAudioPath == null) return;
    if (_isPlayingVoice) {
      await _player.stop();
    } else {
      await _player.stop();
      await _player.setFilePath(_recordedAudioPath!);
      await _player.play();
    }
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    final arabicIndopak = _arabicIndopakCtrl.text.trim();
    final arabicUthmani =
        _separateUthmani && _arabicUthmaniCtrl.text.trim().isNotEmpty
            ? _arabicUthmaniCtrl.text.trim()
            : arabicIndopak;
    final transliterationBn = _transliterationBnCtrl.text.trim();
    final transliterationEn = _transliterationEnCtrl.text.trim();
    final hintBn =
        _hintBnCtrl.text.trim().isNotEmpty ? _hintBnCtrl.text.trim() : null;

    MakhrajInfo? makhraj;
    if (_makhrajTitleBnCtrl.text.trim().isNotEmpty &&
        _makhrajGuideBnCtrl.text.trim().isNotEmpty) {
      makhraj = MakhrajInfo(
        zoneKey: _selectedZoneKey,
        titleBn: _makhrajTitleBnCtrl.text.trim(),
        guideBn: _makhrajGuideBnCtrl.text.trim(),
      );
    }

    final String itemId = widget.existingItem?.itemId ??
        "custom_${DateTime.now().millisecondsSinceEpoch}";
    final int displayOrder = widget.existingItem?.displayOrder ??
        (widget.lesson.items.isNotEmpty
            ? widget.lesson.items
                    .map((i) => i.displayOrder)
                    .reduce((a, b) => a > b ? a : b) +
                1
            : 900);

    final item = QaidaItem(
      itemId: itemId,
      arabicIndopak: arabicIndopak,
      arabicUthmani: arabicUthmani,
      transliterationBn: transliterationBn,
      transliterationEn: transliterationEn,
      tajweedTag: _selectedTajweedTag,
      makhraj: makhraj,
      hintBn: hintBn,
      displayOrder: displayOrder,
      isCustom: true,
    );

    setState(() => _isSaving = true);

    try {
      final lessonCubit = context.read<QaidaLessonCubit>();
      await lessonCubit.addOrUpdateCustomItem(item);

      // Save voice recording 100% locally if recorded
      if (_recordedAudioPath != null &&
          File(_recordedAudioPath!).existsSync()) {
        final adminCubit = getIt<QaidaAdminCubit>();
        await adminCubit.saveLocalAudio(
          trackId: widget.trackId,
          lessonId: widget.lesson.lessonId,
          itemId: item.itemId,
          overrideFile: File(_recordedAudioPath!),
        );
      }

      widget.onItemSaved?.call();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingItem != null
                  ? "শব্দ ও মাখরাজ আপডেট হয়েছে"
                  : "নতুন শব্দ স্থানীয়ভাবে যুক্ত হয়েছে",
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("সংরক্ষণ করতে সমস্যা হয়েছে: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteItem() async {
    final p = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("শব্দটি মুছে ফেলতে চান?"),
        content: Text(
          "\"${widget.existingItem?.arabicIndopak}\" (${widget.existingItem?.transliterationBn}) এই পাঠ থেকে মুছে যাবে।",
        ),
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

    if (confirmed == true && mounted) {
      setState(() => _isSaving = true);
      try {
        await context
            .read<QaidaLessonCubit>()
            .removeCustomItem(widget.existingItem!.itemId);
        widget.onItemSaved?.call();
        if (mounted) Navigator.of(context).pop();
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isEdit = widget.existingItem != null;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: BoxDecoration(
        color: p.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const Gap(10),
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
            const Gap(12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: p.emeraldSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isEdit
                          ? FluentIcons.edit_24_filled
                          : FluentIcons.add_circle_24_filled,
                      color: p.emerald,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit
                              ? "শব্দ ও মাখরাজ সম্পাদনা"
                              : "নতুন শব্দ ও মাখরাজ যোগ",
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: p.ink,
                          ),
                        ),
                        Text(
                          "${widget.lesson.titleBn} (পাঠ ${BanglaNumeralHelper.toBanglaDigits(widget.lesson.order.toString().padLeft(2, '0'))})",
                          style: TextStyle(fontSize: 12, color: p.mutedInk),
                        ),
                      ],
                    ),
                  ),
                  if (isEdit && widget.existingItem!.isCustom)
                    IconButton(
                      icon: Icon(
                        FluentIcons.delete_24_regular,
                        color: p.danger,
                      ),
                      onPressed: _isSaving ? null : _deleteItem,
                    ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Divider(height: 16, color: p.border),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                  children: [
                    MushafCard(
                      backgroundColor: p.recessed.withValues(alpha: 0.5),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 16,
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "লাইভ প্রিভিউ",
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: p.emerald,
                                ),
                              ),
                              Row(
                                children: [
                                  ChoiceChip(
                                    label: const Text("ইন্দোপাক"),
                                    selected: _previewScript == "indopak",
                                    onSelected: (_) => setState(
                                      () => _previewScript = "indopak",
                                    ),
                                  ),
                                  const Gap(6),
                                  ChoiceChip(
                                    label: const Text("উসমানী"),
                                    selected: _previewScript == "uthmani",
                                    onSelected: (_) => setState(
                                      () => _previewScript = "uthmani",
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Gap(10),
                          AnimatedBuilder(
                            animation: Listenable.merge(
                              [_arabicIndopakCtrl, _arabicUthmaniCtrl],
                            ),
                            builder: (context, _) {
                              final text = _previewScript == "indopak"
                                  ? (_arabicIndopakCtrl.text.isNotEmpty
                                      ? _arabicIndopakCtrl.text
                                      : "بَ")
                                  : (_arabicUthmaniCtrl.text.isNotEmpty
                                      ? _arabicUthmaniCtrl.text
                                      : (_arabicIndopakCtrl.text.isNotEmpty
                                          ? _arabicIndopakCtrl.text
                                          : "بَ"));
                              final font = _previewScript == "indopak"
                                  ? "IndopakNastaleeq"
                                  : "QPC_Hafs";
                              return Text(
                                text,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontFamily: font,
                                  fontSize: 48,
                                  color: p.emerald,
                                  height:
                                      _previewScript == "indopak" ? 1.5 : 1.25,
                                ),
                              );
                            },
                          ),
                          const Gap(4),
                          AnimatedBuilder(
                            animation: _transliterationBnCtrl,
                            builder: (context, _) => Text(
                              _transliterationBnCtrl.text.isNotEmpty
                                  ? _transliterationBnCtrl.text
                                  : "উচ্চারণ প্রিভিউ",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: p.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Gap(18),
                    TextFormField(
                      controller: _arabicIndopakCtrl,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: "IndopakNastaleeq",
                        fontSize: 26,
                      ),
                      decoration: const InputDecoration(
                        labelText: "আরবি শব্দ / হরফ (ইন্দোপাক) *",
                        hintText: "যেমন: بَ বা كِتَابٌ",
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? "আরবি শব্দ বা হরফ লেখা বাধ্যতামূলক"
                          : null,
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text(
                        "উসমানী স্ক্রিপ্ট আলাদাভাবে যুক্ত করুন",
                        style: TextStyle(fontSize: 13),
                      ),
                      value: _separateUthmani,
                      onChanged: (v) =>
                          setState(() => _separateUthmani = v ?? false),
                    ),
                    if (_separateUthmani) ...[
                      TextFormField(
                        controller: _arabicUthmaniCtrl,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontFamily: "QPC_Hafs",
                          fontSize: 24,
                        ),
                        decoration: const InputDecoration(
                          labelText: "উসমানী স্ক্রিপ্ট",
                        ),
                      ),
                      const Gap(10),
                    ],
                    TextFormField(
                      controller: _transliterationBnCtrl,
                      decoration: const InputDecoration(
                        labelText: "বাংলা উচ্চারণ *",
                        hintText: "যেমন: বা, কিতাবুন",
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? "বাংলা উচ্চারণ লেখা বাধ্যতামূলক"
                          : null,
                    ),
                    const Gap(12),
                    TextFormField(
                      controller: _transliterationEnCtrl,
                      decoration: const InputDecoration(
                        labelText: "ইংরেজি উচ্চারণ (ঐচ্ছিক)",
                        hintText: "যেমন: Ba, Kitabun",
                      ),
                    ),
                    const Gap(12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedTajweedTag,
                      decoration:
                          const InputDecoration(labelText: "তাজবীদ ক্যাটাগরি"),
                      items: _tajweedOptions
                          .map(
                            (opt) => DropdownMenuItem<String>(
                              value: opt["value"],
                              child: Text(opt["label"]!),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedTajweedTag = val);
                        }
                      },
                    ),
                    const Gap(12),
                    TextFormField(
                      controller: _hintBnCtrl,
                      decoration: const InputDecoration(
                        labelText: "শিক্ষার্থীদের জন্য নির্দেশনা (ঐচ্ছিক)",
                      ),
                    ),
                    const Gap(12),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedMakhrajPresetId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "মাখরাজ প্রিসেট (১৭টি)",
                      ),
                      items: [
                        const DropdownMenuItem<int>(
                          value: 0,
                          child: Text("মাখরাজ প্রযোজ্য নয়"),
                        ),
                        if (_selectedMakhrajPresetId == -1)
                          const DropdownMenuItem<int>(
                            value: -1,
                            child: Text("কাস্টম মাখরাজ"),
                          ),
                        ..._presets.map(
                          (preset) => DropdownMenuItem<int>(
                            value: preset.id,
                            child: Text(
                              "${preset.titleBn} · ${preset.letters}",
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: _onPresetChanged,
                    ),
                    if (_selectedMakhrajPresetId != 0) ...[
                      const Gap(10),
                      TextFormField(
                        controller: _makhrajTitleBnCtrl,
                        decoration:
                            const InputDecoration(labelText: "মাখরাজের শিরোনাম *"),
                        validator: (v) => (_selectedMakhrajPresetId != 0 &&
                                (v == null || v.trim().isEmpty))
                            ? "মাখরাজের শিরোনাম প্রয়োজন"
                            : null,
                      ),
                      const Gap(10),
                      TextFormField(
                        controller: _makhrajGuideBnCtrl,
                        maxLines: 3,
                        decoration:
                            const InputDecoration(labelText: "উচ্চারণের বিবরণ *"),
                        validator: (v) => (_selectedMakhrajPresetId != 0 &&
                                (v == null || v.trim().isEmpty))
                            ? "মাখরাজের বিবরণ প্রয়োজন"
                            : null,
                      ),
                    ],
                    const Gap(16),
                    MushafCard(
                      backgroundColor: p.recessed.withValues(alpha: 0.5),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _toggleVoiceRecording,
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    _isRecordingVoice ? p.danger : p.emerald,
                              ),
                              icon: Icon(
                                _isRecordingVoice
                                    ? Icons.stop_rounded
                                    : FluentIcons.mic_20_filled,
                                size: 18,
                              ),
                              label: Text(
                                _isRecordingVoice
                                    ? "রেকর্ডিং থামান"
                                    : "কণ্ঠ রেকর্ড (অফলাইন)",
                              ),
                            ),
                          ),
                          if (_recordedAudioPath != null &&
                              !_isRecordingVoice) ...[
                            const Gap(8),
                            IconButton.filledTonal(
                              onPressed: _playVoiceRecording,
                              icon: Icon(
                                _isPlayingVoice
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Gap(20),
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _saveItem,
                      icon: const Icon(FluentIcons.save_20_filled, size: 18),
                      label: Text(_isSaving ? "সংরক্ষণ হচ্ছে..." : "সংরক্ষণ করুন"),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
