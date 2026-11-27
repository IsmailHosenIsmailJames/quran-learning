import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";

/// Unified authentic RTL Qaida page grid handling:
/// - `alphabet_grid`
/// - `vowel_drill` (with trio isolation)
/// - `madd_leen_meter`
/// - `qalqalah_bounce`
/// - `tashdid_rhythm`
class QaidaPageGridView extends StatefulWidget {
  final LessonViewConfig config;

  const QaidaPageGridView({super.key, required this.config});

  @override
  State<QaidaPageGridView> createState() => _QaidaPageGridViewState();
}

class _QaidaPageGridViewState extends State<QaidaPageGridView> {
  String _selectedFilter = "all";

  static const Map<String, String> _categoryLabels = {
    "fathah": "যবর ( َ )",
    "kasrah": "যের ( ِ )",
    "dammah": "পেশ ( ُ )",
    "fathatain": "দুই যবর ( ً )",
    "kasratain": "দুই যের ( ٍ )",
    "dammatain": "দুই পেশ ( ٌ )",
    "word_practice": "শব্দ মশক",
    "madd_letter": "মাদের হরফ",
    "khara_harakat": "খাড়া হরকত",
    "leen_letter": "লীনের হরফ",
    "contrast": "উচ্চারণের পার্থক্য",
    "qalqalah": "ক্বলক্বলাহ (৫ হরফ)",
    "normal_jazm": "সাধারণ জযম",
    "hamzah_jazm": "হামযাহ",
    "silent_before_jazm": "সাকিন নিয়ম",
    "wajib_ghunnah": "ওয়াজিব গুন্নাহ",
    "normal_tashdid": "সাধারণ তাশদীদ",
    "shamsiyyah_rule": "শামসিয়্যাহ",
    "lam_allah_pur": "আল্লাহর লাম (মোটা)",
    "lam_allah_bareeq": "আল্লাহর লাম (চিকন)",
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final lessonType = widget.config.lesson.lessonType;
    final baseItems = widget.config.visibleItems;

    final filters = _buildFilters(lessonType, baseItems, p);
    final items = _applyFilter(lessonType, baseItems);

    final width = MediaQuery.of(context).size.width;
    final int columns = _resolveColumns(lessonType, width);
    final double aspectRatio =
        lessonType == "alphabet_grid" ? 0.82 : (columns == 2 ? 1.02 : 0.88);

    return Column(
      children: [
        LessonFilterStrip(
          filters: filters,
          selectedId: _selectedFilter,
          onSelected: (id) => setState(() => _selectedFilter = id),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(
                FluentIcons.hand_draw_20_regular,
                size: 14,
                color: p.mutedInk,
              ),
              const Gap(6),
              Expanded(
                child: Text(
                  widget.config.isStudioMode
                      ? "স্টুডিও মোড: যেকোনো হরফে চাপ দিয়ে কণ্ঠ রেকর্ড করুন"
                      : "শুনতে চাপুন • মাখরাজ, লেখা ও তুলনার জন্য চেপে ধরে রাখুন",
                  style: TextStyle(fontSize: 11.5, color: p.mutedInk),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    widget.config.showMissingOnly
                        ? "এই অধ্যায়ে কোনো অডিও বাকি নেই!"
                        : "কোনো আইটেম পাওয়া যায়নি",
                    style: TextStyle(color: p.mutedInk),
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
                      childAspectRatio: aspectRatio,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _MushafGridTile(
                        item: item,
                        lessonType: lessonType,
                        selectedFilter: _selectedFilter,
                        config: widget.config,
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  int _resolveColumns(String lessonType, double width) {
    if (lessonType == "alphabet_grid") {
      return width > 900 ? 7 : (width > 600 ? 5 : widget.config.lesson.gridColumns);
    }
    if (lessonType == "vowel_drill") {
      return width > 900 ? 5 : (width > 600 ? 3 : 2);
    }
    return width > 900 ? 5 : (width > 600 ? 4 : 3);
  }

  List<({String id, String label, Color? accent})> _buildFilters(
    String lessonType,
    List<QaidaItem> baseItems,
    AppPalette p,
  ) {
    final countBn = BanglaNumeralHelper.toBanglaDigits(baseItems.length);
    final List<({String id, String label, Color? accent})> filters = [
      (id: "all", label: "সকল ($countBn)", accent: p.emerald),
    ];

    if (lessonType == "alphabet_grid") {
      if (baseItems.any((i) => isHeavyArabicLetter(i.arabicIndopak))) {
        filters.add(
          (id: "heavy", label: "মোটা হরফ (৭টি)", accent: p.tajweedHeavy),
        );
      }
      if (baseItems.any((i) => isQalqalahArabicLetter(i.arabicIndopak))) {
        filters.add(
          (id: "qalqalah", label: "ক্বলক্বলাহ (৫টি)", accent: p.tajweedQalqalah),
        );
      }
      return filters;
    }

    if (lessonType == "vowel_drill" &&
        baseItems.any((i) => i.vowelCategory == "trio")) {
      filters.addAll([
        (id: "fathah", label: "যবর ( َ )", accent: p.emerald),
        (id: "kasrah", label: "যের ( ِ )", accent: p.tajweedIkhfa),
        (id: "dammah", label: "পেশ ( ُ )", accent: p.tajweedMadd),
      ]);
      if (baseItems.any((i) => i.vowelCategory == "word_practice")) {
        filters.add(
          (id: "word_practice", label: "শব্দ মশক", accent: p.gold),
        );
      }
      return filters;
    }

    final seen = <String>{};
    for (final item in baseItems) {
      final cat = item.vowelCategory;
      if (cat != null && cat.isNotEmpty && seen.add(cat)) {
        filters.add((
          id: cat,
          label: _categoryLabels[cat] ?? cat,
          accent: tajweedColorForTag(cat, p),
        ));
      }
    }
    return filters;
  }

  List<QaidaItem> _applyFilter(String lessonType, List<QaidaItem> baseItems) {
    if (_selectedFilter == "all") return baseItems;
    if (lessonType == "alphabet_grid") {
      if (_selectedFilter == "heavy") {
        return baseItems
            .where((i) => isHeavyArabicLetter(i.arabicIndopak))
            .toList();
      }
      if (_selectedFilter == "qalqalah") {
        return baseItems
            .where((i) => isQalqalahArabicLetter(i.arabicIndopak))
            .toList();
      }
    }
    if (lessonType == "vowel_drill" &&
        baseItems.any((i) => i.vowelCategory == "trio")) {
      if (_selectedFilter == "word_practice") {
        return baseItems
            .where((i) => i.vowelCategory == "word_practice")
            .toList();
      }
      if (_selectedFilter == "fathah" ||
          _selectedFilter == "kasrah" ||
          _selectedFilter == "dammah") {
        return baseItems.where((i) => i.vowelCategory == "trio").toList();
      }
    }
    return baseItems.where((i) => i.vowelCategory == _selectedFilter).toList();
  }
}

class _MushafGridTile extends StatelessWidget {
  final QaidaItem item;
  final String lessonType;
  final String selectedFilter;
  final LessonViewConfig config;

  const _MushafGridTile({
    required this.item,
    required this.lessonType,
    required this.selectedFilter,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = config.state;
    final isActive = state.activePlayingItemId == item.itemId;
    final isCompleted =
        state.progress?.completedItemIds.contains(item.itemId) ?? false;
    final practiceCount = state.practiceCounts[item.itemId] ?? 0;
    final hasAudio = state.manifest[item.itemId]?.url != null;
    final studentMastery = config.studentMasteryFor(item);

    final arabicText = _resolveArabicDisplay(item, state.scriptType);
    final labelText = _resolveBanglaLabel(item);
    final fontFamily = qaidaArabicFontFamily(state.scriptType);

    final Color glyphColor = state.showTajweedColors && item.tajweedTag != "none"
        ? tajweedColorForTag(item.tajweedTag, p)
        : p.ink;

    return MushafCard(
      isActive: isActive,
      accentColor: p.emerald,
      backgroundColor: isActive
          ? p.emeraldSoft.withValues(alpha: 0.7)
          : isCompleted
              ? p.emeraldSoft.withValues(alpha: 0.25)
              : p.paper,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      onTap: () => config.isStudioMode
          ? config.onAdminRecordTap(item)
          : config.onItemTap(item),
      onLongPress: () => config.onItemLongPress(item),
      child: Stack(
        children: [
          if (config.isStudioMode)
            Positioned(
              top: 0,
              left: 0,
              child: GestureDetector(
                onTap: () => config.onAdminRecordTap(item),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: hasAudio ? p.success : p.danger,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    hasAudio ? Icons.check_rounded : Icons.mic_rounded,
                    size: 13,
                    color: p.paper,
                  ),
                ),
              ),
            )
          else if (studentMastery != null)
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: studentMastery ? p.success : p.warning,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  studentMastery ? Icons.check : Icons.refresh_rounded,
                  size: 11,
                  color: p.paper,
                ),
              ),
            )
          else if (isCompleted && !isActive)
            Positioned(
              top: 0,
              left: 0,
              child: Icon(
                FluentIcons.checkmark_circle_16_filled,
                size: 15,
                color: p.emerald.withValues(alpha: 0.85),
              ),
            )
          else if (practiceCount > 0 && !isActive)
            Positioned(
              top: 2,
              left: 2,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  practiceCount.clamp(1, 3),
                  (_) => Container(
                    width: 4.5,
                    height: 4.5,
                    margin: const EdgeInsets.only(right: 2),
                    decoration: BoxDecoration(
                      color: p.gold.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          if (!config.isStudioMode && hasAudio)
            Positioned(
              top: 1,
              right: 1,
              child: Icon(
                isActive
                    ? FluentIcons.speaker_2_20_filled
                    : FluentIcons.speaker_2_16_regular,
                size: isActive ? 15 : 12,
                color: isActive ? p.emerald : p.mutedInk.withValues(alpha: 0.5),
              ),
            ),
          if (item.isCustom)
            Positioned(
              bottom: 0,
              left: 0,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: p.gold,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      arabicText,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: lessonType == "vowel_drill" &&
                                item.vowelCategory == "trio" &&
                                selectedFilter == "all"
                            ? 28
                            : 38,
                        height: state.scriptType == "indopak" ? 1.4 : 1.2,
                        color: glyphColor,
                      ),
                    ),
                  ),
                ),
              ),
              if (state.showTransliteration) ...[
                const Gap(3),
                Text(
                  labelText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: p.mutedInk,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _resolveArabicDisplay(QaidaItem item, String scriptType) {
    if (lessonType == "vowel_drill" && item.vowelCategory == "trio") {
      final comps = item.breakdownComponents ?? const [];
      if (selectedFilter == "fathah" && comps.isNotEmpty) return comps[0];
      if (selectedFilter == "kasrah" && comps.length > 1) return comps[1];
      if (selectedFilter == "dammah" && comps.length > 2) return comps[2];
    }
    return qaidaArabicText(item, scriptType);
  }

  String _resolveBanglaLabel(QaidaItem item) {
    if (lessonType == "vowel_drill" && item.vowelCategory == "trio") {
      final match = RegExp(r"\(([^)]+)\)").firstMatch(item.transliterationBn);
      if (match != null) {
        final parts = match
            .group(1)!
            .split(RegExp(r"\s*-\s*"))
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
        if (parts.length >= 3) {
          if (selectedFilter == "fathah") return parts[0];
          if (selectedFilter == "kasrah") return parts[1];
          if (selectedFilter == "dammah") return parts[2];
        }
      }
    }
    return item.transliterationBn.isNotEmpty
        ? item.transliterationBn
        : item.transliterationEn;
  }
}
