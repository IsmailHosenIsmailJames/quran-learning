import "dart:io";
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
  late TextEditingController _makhrajTitleCtrl;
  late TextEditingController _makhrajGuideCtrl;
  late TextEditingController _hintCtrl;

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

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    final l10n = AppStrings.current;

    _arabicIndopakCtrl = TextEditingController(text: item?.arabicIndopak ?? "");
    _arabicUthmaniCtrl = TextEditingController(text: item?.arabicUthmani ?? "");
    _transliterationBnCtrl =
        TextEditingController(text: item?.transliterationBn ?? "");
    _transliterationEnCtrl =
        TextEditingController(text: item?.transliterationEn ?? "");
    _makhrajTitleCtrl = TextEditingController(
      text: item?.makhraj?.localizedTitle(l10n) ?? "",
    );
    _makhrajGuideCtrl = TextEditingController(
      text: item?.makhraj?.localizedGuide(l10n) ?? "",
    );
    _hintCtrl = TextEditingController(
      text: item?.localizedHint(l10n) ?? "",
    );

    _selectedTajweedTag = item?.tajweedTag ?? "none";
    _selectedZoneKey = item?.makhraj?.zoneKey ?? "lisan";

    if (item?.makhraj != null) {
      final match = _presets.indexWhere(
        (p) =>
            p.titleBn == item!.makhraj!.titleBn ||
            p.titleEn == item.makhraj!.titleEn ||
            p.guideBn == item.makhraj!.guideBn ||
            p.guideEn == item.makhraj!.guideEn,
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
    _makhrajTitleCtrl.dispose();
    _makhrajGuideCtrl.dispose();
    _hintCtrl.dispose();
    _recorder.dispose();
    _player.dispose().catchError((_) {});
    super.dispose();
  }

  void _onPresetChanged(int? presetId) {
    if (presetId == null) return;
    final l10n = context.l10n;
    setState(() {
      _selectedMakhrajPresetId = presetId;
      if (presetId > 0) {
        final preset = _presets.firstWhere((p) => p.id == presetId);
        _makhrajTitleCtrl.text = preset.localizedTitle(l10n);
        _makhrajGuideCtrl.text = preset.localizedGuide(l10n);
        _selectedZoneKey = preset.zoneKey;
      } else if (presetId == 0) {
        _makhrajTitleCtrl.clear();
        _makhrajGuideCtrl.clear();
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
          SnackBar(content: Text(context.l10n.micPermissionNeeded)),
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
    final l10n = context.l10n;

    final arabicIndopak = _arabicIndopakCtrl.text.trim();
    final arabicUthmani =
        _separateUthmani && _arabicUthmaniCtrl.text.trim().isNotEmpty
            ? _arabicUthmaniCtrl.text.trim()
            : arabicIndopak;
    final transliterationBn = _transliterationBnCtrl.text.trim();
    final transliterationEn = _transliterationEnCtrl.text.trim();
    final hintInput =
        _hintCtrl.text.trim().isNotEmpty ? _hintCtrl.text.trim() : null;
    final hintBn = l10n.isBangla ? hintInput : widget.existingItem?.hintBn;
    final hintEn = l10n.isBangla ? widget.existingItem?.hintEn : hintInput;

    MakhrajInfo? makhraj;
    final titleText = _makhrajTitleCtrl.text.trim();
    final guideText = _makhrajGuideCtrl.text.trim();
    if (titleText.isNotEmpty && guideText.isNotEmpty) {
      if (_selectedMakhrajPresetId > 0) {
        final preset =
            _presets.firstWhere((p) => p.id == _selectedMakhrajPresetId);
        makhraj = MakhrajInfo(
          zoneKey: _selectedZoneKey,
          titleBn: l10n.isBangla ? titleText : preset.titleBn,
          titleEn: l10n.isBangla ? preset.titleEn : titleText,
          guideBn: l10n.isBangla ? guideText : preset.guideBn,
          guideEn: l10n.isBangla ? preset.guideEn : guideText,
        );
      } else {
        makhraj = MakhrajInfo(
          zoneKey: _selectedZoneKey,
          titleBn: l10n.isBangla
              ? titleText
              : (widget.existingItem?.makhraj?.titleBn ?? ""),
          titleEn: l10n.isBangla
              ? widget.existingItem?.makhraj?.titleEn
              : titleText,
          guideBn: l10n.isBangla
              ? guideText
              : (widget.existingItem?.makhraj?.guideBn ?? ""),
          guideEn: l10n.isBangla
              ? widget.existingItem?.makhraj?.guideEn
              : guideText,
        );
      }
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
      hintEn: hintEn,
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
                  ? l10n.itemUpdated
                  : l10n.itemSavedLocally,
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saveError("$e"))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteItem() async {
    final p = context.palette;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteItemTitle),
        content: Text(
          l10n.deleteItemBody(
            widget.existingItem?.arabicIndopak ?? "",
            widget.existingItem?.localizedTransliteration(l10n) ?? "",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: p.danger),
            child: Text(l10n.deleteBtn),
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
    final l10n = context.l10n;
    final isEdit = widget.existingItem != null;
    final primaryTranslitCtrl =
        l10n.isBangla ? _transliterationBnCtrl : _transliterationEnCtrl;
    final secondaryTranslitCtrl =
        l10n.isBangla ? _transliterationEnCtrl : _transliterationBnCtrl;

    return Material(
      color: p.paper,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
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
                              ? l10n.editWordAndMakhraj
                              : l10n.addWordAndMakhraj,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: p.ink,
                          ),
                        ),
                        Text(
                          "${widget.lesson.localizedTitle(l10n)} (${l10n.lessonOptionLabel(widget.lesson.order, '').split(':').first.trim()})",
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
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Text(
                                  l10n.livePreview,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: p.emerald,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ChoiceChip(
                                      label: Text(l10n.indopakShort),
                                      selected: _previewScript == "indopak",
                                      onSelected: (_) => setState(
                                        () => _previewScript = "indopak",
                                      ),
                                    ),
                                    const Gap(6),
                                    ChoiceChip(
                                      label: Text(l10n.uthmaniShort),
                                      selected: _previewScript == "uthmani",
                                      onSelected: (_) => setState(
                                        () => _previewScript = "uthmani",
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
                            animation: primaryTranslitCtrl,
                            builder: (context, _) => Text(
                              primaryTranslitCtrl.text.isNotEmpty
                                  ? primaryTranslitCtrl.text
                                  : l10n.pronunciationPreview,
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
                      decoration: InputDecoration(
                        labelText: l10n.arabicWordIndoPakRequired,
                        hintText: l10n.arabicWordHint,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.arabicWordValidation
                          : null,
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(
                        l10n.addSeparateUthmani,
                        style: const TextStyle(fontSize: 13),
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
                        decoration: InputDecoration(
                          labelText: l10n.uthmaniScript,
                        ),
                      ),
                      const Gap(10),
                    ],
                    TextFormField(
                      controller: primaryTranslitCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.pronunciationPrimaryRequired,
                        hintText: l10n.pronunciationPrimaryHint,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.pronunciationPrimaryValidation
                          : null,
                    ),
                    const Gap(12),
                    TextFormField(
                      controller: secondaryTranslitCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.pronunciationSecondaryOptional,
                        hintText: l10n.pronunciationSecondaryHint,
                      ),
                    ),
                    const Gap(12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedTajweedTag,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.tajweedCategoryLabel,
                      ),
                      items: l10n.tajweedCategoryOptions
                          .map(
                            (opt) => DropdownMenuItem<String>(
                              value: opt.value,
                              child: Text(
                                opt.label,
                                overflow: TextOverflow.ellipsis,
                              ),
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
                      controller: _hintCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.learnerGuidanceOptional,
                      ),
                    ),
                    const Gap(12),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedMakhrajPresetId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.makhrajPreset17,
                      ),
                      items: [
                        DropdownMenuItem<int>(
                          value: 0,
                          child: Text(l10n.makhrajNotApplicable),
                        ),
                        if (_selectedMakhrajPresetId == -1)
                          DropdownMenuItem<int>(
                            value: -1,
                            child: Text(l10n.customMakhraj),
                          ),
                        ..._presets.map(
                          (preset) => DropdownMenuItem<int>(
                            value: preset.id,
                            child: Text(
                              "${preset.localizedTitle(l10n)} · ${preset.letters}",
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
                        controller: _makhrajTitleCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.makhrajTitleRequired,
                        ),
                        validator: (v) => (_selectedMakhrajPresetId != 0 &&
                                (v == null || v.trim().isEmpty))
                            ? l10n.makhrajTitleValidation
                            : null,
                      ),
                      const Gap(10),
                      TextFormField(
                        controller: _makhrajGuideCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: l10n.makhrajGuideRequired,
                        ),
                        validator: (v) => (_selectedMakhrajPresetId != 0 &&
                                (v == null || v.trim().isEmpty))
                            ? l10n.makhrajGuideValidation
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
                                    ? l10n.stopRecording
                                    : l10n.recordVoiceOffline,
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
                      label:
                          Text(_isSaving ? l10n.savingDots : l10n.saveBtn),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
