import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/admin_audio_upload_sheet.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

class SimilarSoundsLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const SimilarSoundsLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<SimilarSoundsLessonView> createState() =>
      _SimilarSoundsLessonViewState();
}

class _SimilarSoundsLessonViewState extends State<SimilarSoundsLessonView> {
  String _selectedCategory = "all";

  static const Map<String, String> _categoryLabels = {
    "sound_contrast": "উচ্চারণের পার্থক্য",
    "makhraj_drill": "মাখরাজ মশক",
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    var baseItems = widget.lesson.items;
    if (widget.isStudioMode && widget.showMissingOnly) {
      baseItems = baseItems
          .where((i) => !widget.state.manifest.containsKey(i.itemId))
          .toList();
    }

    final categories = <String>[];
    for (final item in baseItems) {
      final cat = item.vowelCategory;
      if (cat != null && cat.isNotEmpty && !categories.contains(cat)) {
        categories.add(cat);
      }
    }

    var items = baseItems;
    if (_selectedCategory != "all") {
      items = baseItems
          .where((i) => i.vowelCategory == _selectedCategory)
          .toList();
    }

    return Column(
      children: [
        // Crucial Warning & Guidance Banner
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                const Icon(
                  FluentIcons.warning_20_regular,
                  color: Colors.red,
                  size: 20,
                ),
                const Gap(10),
                Expanded(
                  child: Text(
                    "সতর্কতা: নিকটবর্তী হরফের উচ্চারণ সতর্কতার সাথে পৃথক করুন। ভুল উচ্চারণে কুরআনের অর্থ বিকৃত হতে পারে।",
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.red.shade900,
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (categories.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: Text("সকল (${baseItems.length})"),
                  selected: _selectedCategory == "all",
                  onSelected: (_) => setState(() => _selectedCategory = "all"),
                  selectedColor: primaryColor.withValues(alpha: 0.2),
                ),
                ...categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FilterChip(
                      label: Text(_categoryLabels[cat] ?? cat),
                      selected: _selectedCategory == cat,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                      selectedColor: primaryColor.withValues(alpha: 0.2),
                    ),
                  );
                }),
              ],
            ),
          ),

        // List of Similar Letters Comparison Cards
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    widget.showMissingOnly
                        ? "এই ফিল্টারে কোনো অডিও মিসিং নেই!"
                        : "কোনো আইটেম পাওয়া যায়নি",
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final bool isActive =
                        widget.state.activePlayingItemId == item.itemId;
                    final bool isCompleted = widget
                            .state.progress?.completedItemIds
                            .contains(item.itemId) ??
                        false;
                    final bool hasAudio =
                        widget.state.manifest[item.itemId]?.url != null;

                    void openAdminSheet() {
                      AdminAudioUploadSheet.show(
                        context: context,
                        adminCubit: widget.adminCubit,
                        trackId: widget.lesson.trackId,
                        lessonId: widget.lesson.lessonId,
                        allItems: widget.lesson.items,
                        initialIndex: widget.lesson.items.indexOf(item),
                        manifest: widget.state.manifest,
                        onUploadSuccess: () {
                          Fluttertoast.showToast(
                            msg: "অডিও সফলভাবে সেভ করা হয়েছে!",
                            gravity: ToastGravity.BOTTOM,
                          );
                        },
                      );
                    }

                    return _SimilarLettersCard(
                      item: item,
                      scriptType: widget.state.scriptType,
                      showTransliteration: widget.state.showTransliteration,
                      isActive: isActive,
                      isCompleted: isCompleted,
                      hasAudio: hasAudio,
                      isAdminMode: widget.isStudioMode,
                      onTap: () {
                        if (widget.isStudioMode) {
                          openAdminSheet();
                          return;
                        }
                        if (!hasAudio) {
                          Fluttertoast.showToast(
                            msg: "তুলনামূলক অডিও শীঘ্রই যুক্ত হচ্ছে",
                            gravity: ToastGravity.BOTTOM,
                          );
                        }
                        widget.cubit.playItem(item);
                      },
                      onAdminUploadTap: openAdminSheet,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _SimilarLettersCard extends StatelessWidget {
  final QaidaItem item;
  final String scriptType;
  final bool showTransliteration;
  final bool isActive;
  final bool isCompleted;
  final bool hasAudio;
  final bool isAdminMode;
  final VoidCallback onTap;
  final VoidCallback onAdminUploadTap;

  const _SimilarLettersCard({
    required this.item,
    required this.scriptType,
    required this.showTransliteration,
    required this.isActive,
    required this.isCompleted,
    required this.hasAudio,
    required this.isAdminMode,
    required this.onTap,
    required this.onAdminUploadTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final arabicFont = qaidaArabicFontFamily(scriptType);

    final cardBg = isActive
        ? primaryColor.withValues(alpha: isDark ? 0.25 : 0.15)
        : isCompleted
            ? (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.03))
            : theme.cardColor;

    final borderColor = isActive
        ? primaryColor
        : (isCompleted
            ? primaryColor.withValues(alpha: 0.35)
            : theme.dividerColor.withValues(alpha: isDark ? 0.15 : 0.2));

    final components = item.breakdownComponents ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: borderColor,
              width: isActive ? 2.5 : 1.0,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isActive
                          ? primaryColor
                          : primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isActive
                          ? Icons.volume_up_rounded
                          : Icons.play_arrow_rounded,
                      color: isActive ? Colors.white : primaryColor,
                      size: 20,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showTransliteration)
                          Text(
                            item.transliterationBn,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        if (showTransliteration)
                          Text(
                            item.transliterationEn,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.hintColor,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isAdminMode)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onAdminUploadTap,
                      icon: Icon(
                        hasAudio
                            ? FluentIcons.mic_sparkle_20_filled
                            : FluentIcons.mic_20_regular,
                        color: hasAudio ? Colors.green : Colors.amber.shade800,
                        size: 20,
                      ),
                      tooltip: "অডিও স্টুডিও",
                    ),
                ],
              ),
              const Gap(10),
              Directionality(
                textDirection: TextDirection.rtl,
                child: components.isNotEmpty
                    ? Wrap(
                        alignment: WrapAlignment.spaceEvenly,
                        spacing: 10,
                        runSpacing: 8,
                        children: components.map((letter) {
                          final isHeavy = isHeavyArabicLetter(letter);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isHeavy
                                  ? Colors.deepOrange.withValues(alpha: 0.1)
                                  : primaryColor.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isHeavy
                                    ? Colors.deepOrange.withValues(alpha: 0.3)
                                    : primaryColor.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  letter,
                                  style: TextStyle(
                                    fontFamily: arabicFont,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: isHeavy
                                        ? Colors.deepOrange.shade800
                                        : primaryColor,
                                  ),
                                ),
                                if (isHeavy)
                                  Text(
                                    "মোটা হরফ",
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepOrange.shade800,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      )
                    : Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            qaidaArabicText(item, scriptType),
                            style: TextStyle(
                              fontFamily: arabicFont,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ),
              ),
              if (item.hintBn != null) ...[
                const Gap(10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.hintBn!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      height: 1.35,
                      color: theme.textTheme.bodyMedium?.color
                          ?.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w500,
                    ),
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
