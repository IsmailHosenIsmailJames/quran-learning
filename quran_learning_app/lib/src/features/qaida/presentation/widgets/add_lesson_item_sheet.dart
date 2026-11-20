import "dart:io";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";
import "package:just_audio/just_audio.dart";
import "package:path_provider/path_provider.dart";
import "package:record/record.dart";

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

    // Ensure QaidaLessonCubit is available in tree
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
  int _selectedMakhrajPresetId = 0; // 0 = None, 1..17 = Authentic Presets
  String _selectedZoneKey = "lisan";
  bool _separateUthmani = false;
  String _previewScript = "indopak";
  bool _isSaving = false;

  // Local voice recording for this item
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  bool _isRecordingVoice = false;
  String? _recordedAudioPath;
  bool _isPlayingVoice = false;

  final List<MakhrajPreset> _presets = MakhrajPreset.authentic17Presets;

  final List<Map<String, String>> _tajweedOptions = [
    {"value": "none", "label": "সাধারণ হরফ / শব্দ (None)"},
    {"value": "heavy", "label": "মোটা বা ইস্তিলা হরফ (খুস্সা দাগতিন কিয)"},
    {"value": "qalqalah", "label": "ক্বলক্বলাহ (ক্বুতবু জাদিন)"},
    {"value": "ghunnah", "label": "গুন্নাহ (নাক দিয়ে উচ্চারণ)"},
    {"value": "wajib_ghunnah", "label": "ওয়াজিব গুন্নাহ (نّ, مّ)"},
    {"value": "madd", "label": "মদ্দের হরফ (টেনে পড়া)"},
    {"value": "ikhfa", "label": "ইখফা (লুকিয়ে গুন্নাহ)"},
    {"value": "idgham", "label": "ইদগাম (মিলিয়ে পড়া)"},
    {"value": "iqlab", "label": "ইকলাব (মীম দ্বারা পরিবর্তন)"},
    {"value": "meem_sakin", "label": "মীম সাকিন"},
    {"value": "raa_rule", "label": "র-এর কায়েদা (পুর/বারিক)"},
  ];

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;

    _arabicIndopakCtrl = TextEditingController(text: item?.arabicIndopak ?? "");
    _arabicUthmaniCtrl = TextEditingController(text: item?.arabicUthmani ?? "");
    _transliterationBnCtrl = TextEditingController(text: item?.transliterationBn ?? "");
    _transliterationEnCtrl = TextEditingController(text: item?.transliterationEn ?? "");
    _makhrajTitleBnCtrl = TextEditingController(text: item?.makhraj?.titleBn ?? "");
    _makhrajGuideBnCtrl = TextEditingController(text: item?.makhraj?.guideBn ?? "");
    _hintBnCtrl = TextEditingController(text: item?.hintBn ?? "");

    _selectedTajweedTag = item?.tajweedTag ?? "none";
    _selectedZoneKey = item?.makhraj?.zoneKey ?? "lisan";

    if (item?.makhraj != null) {
      // Find matching preset if available
      final match = _presets.indexWhere(
        (p) => p.titleBn == item!.makhraj!.titleBn || p.guideBn == item.makhraj!.guideBn,
      );
      if (match >= 0) {
        _selectedMakhrajPresetId = _presets[match].id;
      } else {
        _selectedMakhrajPresetId = -1; // Custom
      }
    }

    if (item != null && item.arabicUthmani != item.arabicIndopak && item.arabicUthmani.isNotEmpty) {
      _separateUthmani = true;
    }

    _player.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingVoice = state.playing && state.processingState != ProcessingState.completed;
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
      Fluttertoast.showToast(msg: "ভয়েস রেকর্ড সম্পন্ন হয়েছে");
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
      } else {
        Fluttertoast.showToast(msg: "মাইক্রোফোন পারমিশন প্রয়োজন");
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
    final arabicUthmani = _separateUthmani && _arabicUthmaniCtrl.text.trim().isNotEmpty
        ? _arabicUthmaniCtrl.text.trim()
        : arabicIndopak;
    final transliterationBn = _transliterationBnCtrl.text.trim();
    final transliterationEn = _transliterationEnCtrl.text.trim();
    final hintBn = _hintBnCtrl.text.trim().isNotEmpty ? _hintBnCtrl.text.trim() : null;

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
            ? widget.lesson.items.map((i) => i.displayOrder).reduce((a, b) => a > b ? a : b) + 1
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

      // If voice audio was recorded directly in this sheet, upload it immediately
      if (_recordedAudioPath != null && File(_recordedAudioPath!).existsSync()) {
        try {
          final adminCubit = getIt<QaidaAdminCubit>();
          await adminCubit.uploadAudio(
            trackId: widget.trackId,
            lessonId: widget.lesson.lessonId,
            itemId: item.itemId,
            overrideFile: File(_recordedAudioPath!),
          );
        } catch (uploadErr) {
          debugPrint("Audio upload following item save warning: $uploadErr");
        }
      }

      Fluttertoast.showToast(
        msg: widget.existingItem != null
            ? "শব্দ ও মাখরাজ সফলভাবে আপডেট হয়েছে!"
            : "নতুন শব্দ ও মাখরাজ সফলভাবে যুক্ত হয়েছে!",
        backgroundColor: Colors.green.shade800,
        textColor: Colors.white,
      );

      widget.onItemSaved?.call();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      Fluttertoast.showToast(
        msg: "সংরক্ষণ করতে সমস্যা হয়েছে: $e",
        backgroundColor: Colors.red.shade800,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteItem() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("শব্দটি মুছে ফেলতে চান?"),
        content: Text(
          "\"${widget.existingItem?.arabicIndopak}\" (${widget.existingItem?.transliterationBn}) আইটেমটি এই পাঠ থেকে স্থায়ীভাবে মুছে যাবে।",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text("বাতিল"),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("মুছে ফেলুন"),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isSaving = true);
      try {
        final lessonCubit = context.read<QaidaLessonCubit>();
        await lessonCubit.removeCustomItem(widget.existingItem!.itemId);
        Fluttertoast.showToast(msg: "শব্দটি মুছে ফেলা হয়েছে");
        widget.onItemSaved?.call();
        if (mounted) Navigator.of(context).pop();
      } catch (e) {
        Fluttertoast.showToast(msg: "মুছতে সমস্যা হয়েছে: $e");
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    final isEdit = widget.existingItem != null;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Handle bar
            const Gap(10),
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
            const Gap(12),

            // Sheet Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isEdit ? FluentIcons.edit_24_filled : FluentIcons.add_circle_24_filled,
                      color: primaryColor,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit ? "শব্দ ও মাখরাজ সম্পাদনা" : "শব্দ ও মাখরাজ যোগ করুন",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          "${widget.lesson.titleBn} (পাঠ ${widget.lesson.order.toString().padLeft(2, '0')})",
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isEdit && widget.existingItem!.isCustom)
                    IconButton(
                      icon: const Icon(FluentIcons.delete_24_regular, color: Colors.red),
                      tooltip: "মুছে ফেলুন",
                      onPressed: _isSaving ? null : _deleteItem,
                    ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 16),

            // Scrollable Form Body
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                  children: [
                    // Live Arabic Preview Card
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            primaryColor.withValues(alpha: isDark ? 0.25 : 0.1),
                            primaryColor.withValues(alpha: isDark ? 0.1 : 0.04),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: primaryColor.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "লাইভ প্রিভিউ (Live Preview)",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              Row(
                                children: [
                                  ChoiceChip(
                                    label: const Text("ইন্দোপাক", style: TextStyle(fontSize: 10.5)),
                                    selected: _previewScript == "indopak",
                                    onSelected: (_) => setState(() => _previewScript = "indopak"),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const Gap(4),
                                  ChoiceChip(
                                    label: const Text("উসমানী", style: TextStyle(fontSize: 10.5)),
                                    selected: _previewScript == "uthmani",
                                    onSelected: (_) => setState(() => _previewScript = "uthmani"),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Gap(10),
                          AnimatedBuilder(
                            animation: Listenable.merge([_arabicIndopakCtrl, _arabicUthmaniCtrl]),
                            builder: (context, _) {
                              final text = _previewScript == "indopak"
                                  ? (_arabicIndopakCtrl.text.isNotEmpty ? _arabicIndopakCtrl.text : "بَ")
                                  : (_arabicUthmaniCtrl.text.isNotEmpty
                                      ? _arabicUthmaniCtrl.text
                                      : (_arabicIndopakCtrl.text.isNotEmpty ? _arabicIndopakCtrl.text : "بَ"));
                              final font = _previewScript == "indopak"
                                  ? "IndopakNastaleeq"
                                  : "QPC_Hafs";
                              return Text(
                                text,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontFamily: font,
                                  fontSize: 50,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                  height: _previewScript == "indopak" ? 1.6 : 1.3,
                                ),
                              );
                            },
                          ),
                          const Gap(4),
                          AnimatedBuilder(
                            animation: _transliterationBnCtrl,
                            builder: (context, _) {
                              return Text(
                                _transliterationBnCtrl.text.isNotEmpty
                                    ? _transliterationBnCtrl.text
                                    : "উচ্চারণ প্রিভিউ",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: theme.textTheme.bodyMedium?.color,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const Gap(20),

                    // Section: Arabic & Transliteration
                    Text(
                      "১. আরবি টেক্সট ও উচ্চারণ",
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const Gap(10),

                    // Arabic Indopak Text Field
                    TextFormField(
                      controller: _arabicIndopakCtrl,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: "IndopakNastaleeq",
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: "আরবি শব্দ / হরফ (ইন্দোপাক স্ক্রিপ্ট) *",
                        hintText: "যেমন: بَ বা كِتَابٌ",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(FluentIcons.text_font_24_regular),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "আরবি শব্দ বা হরফ লেখা বাধ্যতামূলক";
                        }
                        return null;
                      },
                    ),

                    const Gap(8),

                    // Toggle Separate Uthmani Script
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text(
                        "উসমানী স্ক্রিপ্ট আলাদাভাবে দিতে চান?",
                        style: TextStyle(fontSize: 13),
                      ),
                      value: _separateUthmani,
                      onChanged: (val) => setState(() => _separateUthmani = val ?? false),
                    ),

                    if (_separateUthmani) ...[
                      TextFormField(
                        controller: _arabicUthmaniCtrl,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontFamily: "QPC_Hafs",
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          labelText: "উসমানী স্ক্রিপ্ট (Uthmani Hafs)",
                          hintText: "উসমানী ফন্টে রূপ",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(FluentIcons.text_font_24_regular),
                        ),
                      ),
                      const Gap(10),
                    ],

                    const Gap(8),

                    // Bengali Transliteration
                    TextFormField(
                      controller: _transliterationBnCtrl,
                      decoration: InputDecoration(
                        labelText: "বাংলা উচ্চারণ (Bangla Transliteration) *",
                        hintText: "যেমন: বা, কিতাবুন",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(FluentIcons.local_language_24_regular),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "বাংলা উচ্চারণ লেখা বাধ্যতামূলক";
                        }
                        return null;
                      },
                    ),

                    const Gap(12),

                    // English Transliteration
                    TextFormField(
                      controller: _transliterationEnCtrl,
                      decoration: InputDecoration(
                        labelText: "ইংরেজি উচ্চারণ (English Transliteration - ঐচ্ছিক)",
                        hintText: "যেমন: Ba, Kitabun",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(FluentIcons.text_description_24_regular),
                      ),
                    ),

                    const Gap(20),

                    // Section: Tajweed Rule
                    Text(
                      "২. তাজবীদ ও উচ্চারণের নিয়ম",
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const Gap(10),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedTajweedTag,
                      decoration: InputDecoration(
                        labelText: "তাজবীদ ক্যাটাগরি",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(FluentIcons.color_24_regular),
                      ),
                      items: _tajweedOptions.map((opt) {
                        return DropdownMenuItem<String>(
                          value: opt["value"],
                          child: Text(
                            opt["label"]!,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedTajweedTag = val);
                      },
                    ),

                    const Gap(12),

                    // Hint / Special Note
                    TextFormField(
                      controller: _hintBnCtrl,
                      decoration: InputDecoration(
                        labelText: "শিক্ষার্থীদের জন্য বিশেষ পরামর্শ বা ইঙ্গিত (ঐচ্ছিক)",
                        hintText: "যেমন: মোটা করে পড়তে হবে, ঠোঁট গোল করুন",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(FluentIcons.lightbulb_24_regular),
                      ),
                    ),

                    const Gap(20),

                    // Section: Makhraj Configuration
                    Row(
                      children: [
                        Text(
                          "৩. মাখরাজ নির্ধারণ (Makhraj Guide)",
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                          ),
                          child: const Text(
                            "১৭টি মাখরাজ তালিকা",
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(10),

                    // Makhraj Preset Dropdown Selector
                    DropdownButtonFormField<int>(
                      initialValue: _selectedMakhrajPresetId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: "মাখরাজ প্রিসেট নির্বাচন করুন",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(FluentIcons.person_voice_24_regular),
                      ),
                      items: [
                        const DropdownMenuItem<int>(
                          value: 0,
                          child: Text("মাখরাজ প্রয়োজন নেই / প্রযোজ্য নয়"),
                        ),
                        if (_selectedMakhrajPresetId == -1)
                          const DropdownMenuItem<int>(
                            value: -1,
                            child: Text("কাস্টম মাখরাজ (ম্যানুয়াল)"),
                          ),
                        ..._presets.map((preset) {
                          return DropdownMenuItem<int>(
                            value: preset.id,
                            child: Text(
                              "${preset.titleBn} • ${preset.letters}",
                              style: const TextStyle(fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                      ],
                      onChanged: _onPresetChanged,
                    ),

                    if (_selectedMakhrajPresetId != 0) ...[
                      const Gap(12),
                      // Makhraj Title Field
                      TextFormField(
                        controller: _makhrajTitleBnCtrl,
                        decoration: InputDecoration(
                          labelText: "মাখরাজের শিরোনাম *",
                          hintText: "যেমন: মাখরাজ ৫: জিহ্বার গোড়া ও নরম তালু",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) {
                          if (_selectedMakhrajPresetId != 0 && (value == null || value.trim().isEmpty)) {
                            return "মাখরাজের শিরোনাম প্রয়োজন";
                          }
                          return null;
                        },
                      ),
                      const Gap(10),
                      // Makhraj Detailed Guide Field
                      TextFormField(
                        controller: _makhrajGuideBnCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: "উচ্চারণের স্থান ও বিস্তারিত বিবরণ *",
                          hintText: "জিহ্বার কোন অংশ মুখের কোন অংশের সাথে স্পর্শ করবে...",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) {
                          if (_selectedMakhrajPresetId != 0 && (value == null || value.trim().isEmpty)) {
                            return "মাখরাজের বিস্তারিত বিবরণ প্রয়োজন";
                          }
                          return null;
                        },
                      ),
                    ],

                    const Gap(20),

                    // Section: Instant Voice Pronunciation
                    Text(
                      "৪. কারী সাহেবের কণ্ঠ রেকর্ড (Audio Pronunciation)",
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const Gap(6),
                    Text(
                      "নতুন শব্দটির জন্য সরাসরি এখনই আপনার কণ্ঠ রেকর্ড করে নিতে পারেন, অথবা পরে স্টুডিও মোডেও রেকর্ড করতে পারবেন।",
                      style: TextStyle(fontSize: 11.5, color: theme.hintColor),
                    ),
                    const Gap(12),

                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _isRecordingVoice
                            ? Colors.red.withValues(alpha: 0.08)
                            : (_recordedAudioPath != null
                                ? Colors.green.withValues(alpha: 0.08)
                                : theme.cardColor),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _isRecordingVoice
                              ? Colors.red.withValues(alpha: 0.4)
                              : (_recordedAudioPath != null
                                  ? Colors.green.withValues(alpha: 0.4)
                                  : theme.dividerColor.withValues(alpha: 0.2)),
                        ),
                      ),
                      child: Row(
                        children: [
                          FilledButton.icon(
                            onPressed: _toggleVoiceRecording,
                            icon: Icon(
                              _isRecordingVoice ? Icons.stop : Icons.mic,
                              size: 18,
                            ),
                            label: Text(_isRecordingVoice ? "থামান" : "রেকর্ড করুন"),
                            style: FilledButton.styleFrom(
                              backgroundColor: _isRecordingVoice ? Colors.red : primaryColor,
                            ),
                          ),
                          const Gap(12),
                          if (_recordedAudioPath != null && !_isRecordingVoice) ...[
                            IconButton(
                              onPressed: _playVoiceRecording,
                              icon: Icon(
                                _isPlayingVoice ? Icons.pause_circle : Icons.play_circle,
                                color: Colors.green,
                                size: 30,
                              ),
                              tooltip: "রেকর্ড শুনুন",
                            ),
                            const Gap(6),
                            const Expanded(
                              child: Text(
                                "অডিও রেকর্ড প্রস্তুত",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                              onPressed: () => setState(() => _recordedAudioPath = null),
                              tooltip: "মুছে আবার রেকর্ড করুন",
                            ),
                          ] else if (_isRecordingVoice) ...[
                            Expanded(
                              child: const Text(
                                "কণ্ঠ রেকর্ড হচ্ছে...",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                  fontSize: 12.5,
                                ),
                              ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(begin: 0.3, end: 1.0),
                            ),
                          ] else ...[
                            Expanded(
                              child: Text(
                                "কোনো অডিও রেকর্ড করা হয়নি",
                                style: TextStyle(fontSize: 12, color: theme.hintColor),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const Gap(24),

                    // Save / Submit Button
                    FilledButton(
                      onPressed: _isSaving ? null : _saveItem,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isEdit ? "পরিবর্তন সংরক্ষণ করুন" : "পাঠটিতে শব্দ ও মাখরাজ যোগ করুন",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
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
