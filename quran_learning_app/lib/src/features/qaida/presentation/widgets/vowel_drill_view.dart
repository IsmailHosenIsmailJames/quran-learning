import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/admin_audio_upload_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/makhraj_detail_sheet.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

class VowelDrillLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const VowelDrillLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<VowelDrillLessonView> createState() => _VowelDrillLessonViewState();
}

class _VowelDrillLessonViewState extends State<VowelDrillLessonView> {
  String _selectedVowel = "all";

  static const Map<String, ({String label, Color color})> _categoryMeta = {
    "fathah": (label: "যবর ( َ )", color: Colors.green),
    "kasrah": (label: "যের ( ِ )", color: Colors.blue),
    "dammah": (label: "পেশ ( ُ )", color: Colors.purple),
    "fathatain": (label: "দুই যবর ( ً )", color: Colors.teal),
    "kasratain": (label: "দুই যের ( ٍ )", color: Colors.indigo),
    "dammatain": (label: "দুই পেশ ( ٌ )", color: Colors.deepOrange),
    "word_practice": (label: "শব্দ অনুশীলন", color: Colors.amber),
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

    final bool hasTrio = baseItems.any((i) => i.vowelCategory == "trio");
    final bool hasWordPractice =
        baseItems.any((i) => i.vowelCategory == "word_practice");
    final bool hasTanween = baseItems.any((i) =>
        i.vowelCategory == "fathatain" ||
        i.vowelCategory == "kasratain" ||
        i.vowelCategory == "dammatain");

    final List<String> nonTrioCategories = [];
    if (!hasTrio) {
      for (final item in baseItems) {
        final cat = item.vowelCategory;
        if (cat != null && cat.isNotEmpty && !nonTrioCategories.contains(cat)) {
          nonTrioCategories.add(cat);
        }
      }
    }

    // Apply active filter
    List<QaidaItem> items = baseItems;
    if (hasTrio) {
      if (_selectedVowel == "word_practice") {
        items = baseItems
            .where((i) => i.vowelCategory == "word_practice")
            .toList();
      } else if (_selectedVowel == "fathah" ||
          _selectedVowel == "kasrah" ||
          _selectedVowel == "dammah") {
        items = baseItems.where((i) => i.vowelCategory == "trio").toList();
      }
    } else if (_selectedVowel != "all") {
      items =
          baseItems.where((i) => i.vowelCategory == _selectedVowel).toList();
    }

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 5 : (width > 600 ? 3 : 2);

    return Column(
      children: [
        // Golden Rule Reminder Banner
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  FluentIcons.timer_20_regular,
                  color: Colors.amber,
                  size: 20,
                ),
                const Gap(8),
                Expanded(
                  child: Text(
                    hasTanween
                        ? "তানবীনের নিয়ম: দুই যবর, দুই যের ও দুই পেশে নূন সাকিনের আওয়াজ স্পষ্ট করে তাড়াতাড়ি পড়ুন।"
                        : "হরকতের স্বর্ণালী নিয়ম: উচ্চারণ তাড়াতাড়ি করুন, কখনো টেনে পড়বেন না।",
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.amber.shade900,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Category Selector Tabs (adaptive for trio vs non-trio lessons)
        if (hasTrio)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: Text("সকল (${baseItems.length})"),
                    selected: _selectedVowel == "all",
                    onSelected: (_) => setState(() => _selectedVowel = "all"),
                    selectedColor: primaryColor.withValues(alpha: 0.2),
                  ),
                  const Gap(8),
                  FilterChip(
                    label: const Text("যবর ( َ )"),
                    selected: _selectedVowel == "fathah",
                    onSelected: (_) =>
                        setState(() => _selectedVowel = "fathah"),
                    selectedColor: Colors.green.withValues(alpha: 0.2),
                  ),
                  const Gap(8),
                  FilterChip(
                    label: const Text("যের ( ِ )"),
                    selected: _selectedVowel == "kasrah",
                    onSelected: (_) =>
                        setState(() => _selectedVowel = "kasrah"),
                    selectedColor: Colors.blue.withValues(alpha: 0.2),
                  ),
                  const Gap(8),
                  FilterChip(
                    label: const Text("পেশ ( ُ )"),
                    selected: _selectedVowel == "dammah",
                    onSelected: (_) =>
                        setState(() => _selectedVowel = "dammah"),
                    selectedColor: Colors.purple.withValues(alpha: 0.2),
                  ),
                  if (hasWordPractice) ...[
                    const Gap(8),
                    FilterChip(
                      label: const Text("শব্দ মশক"),
                      selected: _selectedVowel == "word_practice",
                      onSelected: (_) =>
                          setState(() => _selectedVowel = "word_practice"),
                      selectedColor: Colors.amber.withValues(alpha: 0.2),
                    ),
                  ],
                ],
              ),
            ),
          )
        else if (nonTrioCategories.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: Text("সকল (${baseItems.length})"),
                    selected: _selectedVowel == "all",
                    onSelected: (_) => setState(() => _selectedVowel = "all"),
                    selectedColor: primaryColor.withValues(alpha: 0.2),
                  ),
                  ...nonTrioCategories.map((cat) {
                    final meta = _categoryMeta[cat] ??
                        (label: cat, color: primaryColor);
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        label: Text(meta.label),
                        selected: _selectedVowel == cat,
                        onSelected: (_) => setState(() => _selectedVowel = cat),
                        selectedColor: meta.color.withValues(alpha: 0.2),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

        // Vowel Cards Grid (RTL)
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
                      childAspectRatio: 1.0,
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

                      return _VowelCard(
                        item: item,
                        selectedVowel: _selectedVowel,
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
                        onLongPress: () {
                          MakhrajDetailSheet.show(
                            context: context,
                            item: item,
                            scriptType: widget.state.scriptType,
                            onPlayAudio: () => widget.cubit.playItem(item),
                            lesson: widget.lesson,
                            trackId: widget.lesson.trackId,
                          );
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

class _VowelCard extends StatelessWidget {
  final QaidaItem item;
  final String selectedVowel;
  final String scriptType;
  final bool showTransliteration;
  final bool isActive;
  final bool isCompleted;
  final bool hasAudio;
  final bool isAdminMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onAdminUploadTap;

  const _VowelCard({
    required this.item,
    required this.selectedVowel,
    required this.scriptType,
    required this.showTransliteration,
    required this.isActive,
    required this.isCompleted,
    required this.hasAudio,
    required this.isAdminMode,
    required this.onTap,
    required this.onLongPress,
    required this.onAdminUploadTap,
  });

  String _resolveBanglaLabel() {
    if (item.vowelCategory != "trio") return item.transliterationBn;
    final match = RegExp(r'\(([^)]+)\)').firstMatch(item.transliterationBn);
    if (match == null) return item.transliterationBn;
    final parts = match
        .group(1)!
        .split(RegExp(r'\s*-\s*'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.length < 3) return item.transliterationBn;
    if (selectedVowel == "fathah") return parts[0];
    if (selectedVowel == "kasrah") return parts[1];
    if (selectedVowel == "dammah") return parts[2];
    return item.transliterationBn;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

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
    final isTrio = item.vowelCategory == "trio";

    String displayText = qaidaArabicText(item, scriptType);
    if (isTrio) {
      if (selectedVowel == "fathah" && components.isNotEmpty) {
        displayText = components[0];
      } else if (selectedVowel == "kasrah" && components.length > 1) {
        displayText = components[1];
      } else if (selectedVowel == "dammah" && components.length > 2) {
        displayText = components[2];
      }
    }

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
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
            if (isActive)
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade800,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt, size: 10, color: Colors.white),
                      Text(
                        "ঝটপট",
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ).animate().scale(duration: 200.ms),
              ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          displayText,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: qaidaArabicFontFamily(scriptType),
                            fontSize:
                                isTrio && selectedVowel == "all" ? 28 : 34,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (showTransliteration) ...[
                    const Gap(4),
                    Text(
                      _resolveBanglaLabel(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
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
