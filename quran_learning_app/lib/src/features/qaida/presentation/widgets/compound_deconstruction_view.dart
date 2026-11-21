import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/admin_audio_upload_sheet.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

class CompoundDeconstructionLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const CompoundDeconstructionLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<CompoundDeconstructionLessonView> createState() =>
      _CompoundDeconstructionLessonViewState();
}

class _CompoundDeconstructionLessonViewState
    extends State<CompoundDeconstructionLessonView> {
  bool _isDeconstructMode = true;
  String _selectedCategory = "all";

  static const Map<String, String> _categoryLabels = {
    "alif_join": "আলিফ যুক্ত",
    "waw_yaa_join": "ওয়াও ও ইয়া যুক্ত",
    "letter_heads": "হরফের মাথা",
    "two_letter": "২ হরফ",
    "three_letter": "৩ হরফ",
    "multi_letter": "বহু হরফ",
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

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 5 : (width > 600 ? 4 : 2);

    return Column(
      children: [
        // Mode Switcher Banner (ভাঙ্গন মোড বনাম স্বাভাবিক মোড)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(
                  FluentIcons.puzzle_piece_20_regular,
                  size: 20,
                  color: primaryColor,
                ),
                const Gap(10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "হরফ বিশ্লেষণ (Deconstruction)",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        _isDeconstructMode
                            ? "হরফের পৃথক মাথা ও নুকতা ভেঙ্গে দেখানো হচ্ছে"
                            : "সংযুক্ত পূর্ণাঙ্গ রূপ প্রদর্শিত হচ্ছে",
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                FilterChip(
                  label:
                      Text(_isDeconstructMode ? "ভাঙ্গন চালু" : "ভাঙ্গন বন্ধ"),
                  selected: _isDeconstructMode,
                  onSelected: (val) =>
                      setState(() => _isDeconstructMode = val),
                  selectedColor: primaryColor.withValues(alpha: 0.2),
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

        // Grid of Compound Cards (RTL)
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
              : Directionality(
                  textDirection: TextDirection.rtl,
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: _isDeconstructMode ? 0.88 : 1.08,
                    ),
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

                      return _CompoundCard(
                        item: item,
                        isDeconstructMode: _isDeconstructMode,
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
                              msg: "অডিও শীঘ্রই যুক্ত হচ্ছে",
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
        ),
      ],
    );
  }
}

class _CompoundCard extends StatelessWidget {
  final QaidaItem item;
  final bool isDeconstructMode;
  final String scriptType;
  final bool showTransliteration;
  final bool isActive;
  final bool isCompleted;
  final bool hasAudio;
  final bool isAdminMode;
  final VoidCallback onTap;
  final VoidCallback onAdminUploadTap;

  const _CompoundCard({
    required this.item,
    required this.isDeconstructMode,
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
    final arabicText = qaidaArabicText(item, scriptType);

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

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: isActive ? 2.5 : (isCompleted ? 1.5 : 1.0),
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            if (isAdminMode)
              Positioned(
                top: 0,
                left: 0,
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: onAdminUploadTap,
                  icon: Icon(
                    hasAudio
                        ? FluentIcons.mic_sparkle_20_filled
                        : FluentIcons.mic_20_regular,
                    size: 16,
                    color: hasAudio ? Colors.green : Colors.amber.shade800,
                  ),
                  tooltip: hasAudio ? "অডিও এডিট" : "অডিও রেকর্ড",
                ),
              ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        arabicText,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: arabicFont,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                  if (isDeconstructMode &&
                      item.breakdownComponents != null &&
                      item.breakdownComponents!.isNotEmpty) ...[
                    const Gap(6),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: item.breakdownComponents!.map((c) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: primaryColor.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            c,
                            style: TextStyle(
                              fontFamily: arabicFont,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: primaryColor,
                            ),
                          ),
                        );
                      }).toList(),
                    ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.1, end: 0),
                  ],
                  if (showTransliteration) ...[
                    const Gap(4),
                    Text(
                      item.transliterationBn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: theme.hintColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
