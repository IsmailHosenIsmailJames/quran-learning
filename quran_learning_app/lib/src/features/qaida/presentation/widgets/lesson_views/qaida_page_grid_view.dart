import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_adaptive_grid.dart";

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

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final state = widget.config.state;
    final lessonType = widget.config.lesson.lessonType;
    final baseItems = widget.config.visibleItems;
    final fontFamily = qaidaArabicFontFamily(state.scriptType);

    final filters = _buildFilters(l10n, lessonType, baseItems, p);
    final items = _applyFilter(lessonType, baseItems);

    return CustomScrollView(
      slivers: [
        ...widget.config.topSlivers,
        SliverToBoxAdapter(
          child: LessonFilterStrip(
            filters: filters,
            selectedId: _selectedFilter,
            onSelected: (id) => setState(() => _selectedFilter = id),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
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
                        ? l10n.studioTapHint
                        : l10n.learnerTapHint,
                    style: TextStyle(fontSize: 11.5, color: p.mutedInk),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                widget.config.showMissingOnly
                    ? l10n.noMissingAudioInLesson
                    : l10n.noItemsFound,
                style: TextStyle(color: p.mutedInk),
              ),
            ),
          )
        else
          SliverQaidaAdaptiveRows<QaidaItem>(
            items: items,
            maxColsResolver: (width) => _resolveMaxColumns(lessonType, width),
            spanResolver: (item, availableWidth, maxCols, textScaler) {
              final arabicText = _resolveItemArabicDisplay(
                item,
                state.scriptType,
                lessonType,
                _selectedFilter,
              );
              final labelText = _resolveItemLocalizedLabel(
                item,
                l10n,
                lessonType,
                _selectedFilter,
              );
              final arabicMeasureSize = lessonType == "alphabet_grid"
                  ? 32.0
                  : (arabicText.contains(" ") ? 26.0 : 28.0);

              return QaidaAdaptiveLayoutEngine.resolveRequiredSpan(
                availableWidth: availableWidth,
                maxCols: maxCols,
                crossAxisSpacing: 10,
                tileHorizontalPadding: 20,
                arabicText: arabicText,
                arabicStyle: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: arabicMeasureSize,
                  height: state.scriptType == "indopak" ? 1.45 : 1.25,
                ),
                transliterationText:
                    state.showTransliteration ? labelText : null,
                transliterationStyle: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
                textScaler: textScaler,
              );
            },
            itemBuilder: (
              context,
              item, {
              required isFullWidth,
              required span,
              required gridUnits,
            }) {
              return _MushafGridTile(
                item: item,
                lessonType: lessonType,
                selectedFilter: _selectedFilter,
                config: widget.config,
                isFullWidth: isFullWidth,
              );
            },
          ),
      ],
    );
  }

  int _resolveMaxColumns(String lessonType, double width) {
    if (lessonType == "alphabet_grid") {
      return width > 900
          ? 7
          : (width > 600 ? 5 : widget.config.lesson.gridColumns);
    }
    return width > 900 ? 5 : (width > 600 ? 4 : 3);
  }

  List<({String id, String label, Color? accent})> _buildFilters(
    AppStrings l10n,
    String lessonType,
    List<QaidaItem> baseItems,
    AppPalette p,
  ) {
    final List<({String id, String label, Color? accent})> filters = [
      (id: "all", label: l10n.allCount(baseItems.length), accent: p.emerald),
    ];

    if (lessonType == "alphabet_grid") {
      if (baseItems.any((i) => isHeavyArabicLetter(i.arabicIndopak))) {
        filters.add(
          (
            id: "heavy",
            label: l10n.heavyLettersFilter,
            accent: p.tajweedHeavy,
          ),
        );
      }
      if (baseItems.any((i) => isQalqalahArabicLetter(i.arabicIndopak))) {
        filters.add(
          (
            id: "qalqalah",
            label: l10n.qalqalahFilter,
            accent: p.tajweedQalqalah,
          ),
        );
      }
      return filters;
    }

    if (lessonType == "vowel_drill" &&
        baseItems.any((i) => i.vowelCategory == "trio")) {
      filters.addAll([
        (
          id: "fathah",
          label: l10n.lessonCategoryLabel("fathah"),
          accent: p.emerald,
        ),
        (
          id: "kasrah",
          label: l10n.lessonCategoryLabel("kasrah"),
          accent: p.tajweedIkhfa,
        ),
        (
          id: "dammah",
          label: l10n.lessonCategoryLabel("dammah"),
          accent: p.tajweedMadd,
        ),
      ]);
      if (baseItems.any((i) => i.vowelCategory == "word_practice")) {
        filters.add(
          (
            id: "word_practice",
            label: l10n.lessonCategoryLabel("word_practice"),
            accent: p.gold,
          ),
        );
      }
      return filters;
    }

    final seen = <String>{};
    for (final item in baseItems) {
      final cat = item.vowelCategory;
      if (cat != null && cat.isNotEmpty) {
        seen.add(cat);
      }
    }
    if (!LessonFilterStrip.shouldShowCategories(baseItems, seen)) {
      return const [];
    }
    for (final cat in seen) {
      filters.add((
        id: cat,
        label: l10n.lessonCategoryLabel(cat),
        accent: tajweedColorForTag(cat, p),
      ));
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
  final bool isFullWidth;

  const _MushafGridTile({
    required this.item,
    required this.lessonType,
    required this.selectedFilter,
    required this.config,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final state = config.state;
    final isActive = state.activePlayingItemId == item.itemId;
    final isCompleted =
        state.progress?.completedItemIds.contains(item.itemId) ?? false;
    final practiceCount = state.practiceCounts[item.itemId] ?? 0;
    final hasAudio = state.manifest[item.itemId]?.url != null;
    final studentMastery = config.studentMasteryFor(item);

    final arabicText = _resolveItemArabicDisplay(
      item,
      state.scriptType,
      lessonType,
      selectedFilter,
    );
    final labelText = _resolveItemLocalizedLabel(
      item,
      l10n,
      lessonType,
      selectedFilter,
    );
    final fontFamily = qaidaArabicFontFamily(state.scriptType);

    final bool isAlphabet = lessonType == "alphabet_grid";
    final bool isHeavyLetter = isAlphabet && isHeavyArabicLetter(item.arabicIndopak);
    final bool isQalqalahLetter =
        isAlphabet && isQalqalahArabicLetter(item.arabicIndopak);
    final bool isDualAlphabetTag =
        state.showTajweedColors &&
        isAlphabet &&
        selectedFilter == "all" &&
        isHeavyLetter &&
        isQalqalahLetter;

    final Color glyphColor;
    if (!state.showTajweedColors) {
      glyphColor = p.ink;
    } else if (isAlphabet && selectedFilter == "heavy") {
      glyphColor = p.tajweedHeavy;
    } else if (isAlphabet && selectedFilter == "qalqalah") {
      glyphColor = p.tajweedQalqalah;
    } else if (isHeavyLetter) {
      glyphColor = p.tajweedHeavy;
    } else if (item.tajweedTag != "none") {
      glyphColor = tajweedColorForTag(item.tajweedTag, p);
    } else {
      glyphColor = p.ink;
    }

    return MushafCard(
      isActive: isActive,
      accentColor: p.emerald,
      backgroundColor: isActive
          ? p.emeraldSoft.withValues(alpha: 0.7)
          : isCompleted
              ? p.emeraldSoft.withValues(alpha: 0.25)
              : p.paper,
      padding: isFullWidth
          ? const EdgeInsets.fromLTRB(16, 16, 16, 12)
          : (isAlphabet
              ? const EdgeInsets.fromLTRB(6, 10, 6, 8)
              : const EdgeInsets.fromLTRB(8, 14, 8, 9)),
      onTap: () => config.isStudioMode
          ? config.onAdminRecordTap(item)
          : config.onItemTap(item),
      onLongPress: () => config.onItemLongPress(item),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: isAlphabet ? 66 : 84,
        ),
        child: Stack(
          alignment: Alignment.center,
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
          if (isDualAlphabetTag)
            Positioned(
              bottom: 1,
              right: 1,
              child: Tooltip(
                message: l10n.dualHeavyQalqalahTooltip,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: p.tajweedQalqalah,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: isAlphabet ? 4 : 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      arabicText,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: isAlphabet ? 34 : 30,
                        height: isAlphabet
                            ? (state.scriptType == "indopak" ? 1.35 : 1.2)
                            : (state.scriptType == "indopak" ? 1.45 : 1.25),
                        color: glyphColor,
                      ),
                    ),
                  ),
                  if (state.showTransliteration && labelText.isNotEmpty) ...[
                    const Gap(5),
                    Text(
                      labelText,
                      textDirection: TextDirection.ltr,
                      maxLines: isFullWidth ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isFullWidth ? 12.5 : 11.5,
                        fontWeight: FontWeight.w600,
                        color: p.mutedInk,
                        height: 1.3,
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

String _resolveItemArabicDisplay(
  QaidaItem item,
  String scriptType,
  String lessonType,
  String selectedFilter,
) {
  if (lessonType == "vowel_drill" && item.vowelCategory == "trio") {
    final comps = item.breakdownComponents ?? const [];
    if (selectedFilter == "fathah" && comps.isNotEmpty) return comps[0];
    if (selectedFilter == "kasrah" && comps.length > 1) return comps[1];
    if (selectedFilter == "dammah" && comps.length > 2) return comps[2];
  }
  return qaidaArabicText(item, scriptType);
}

String _resolveItemLocalizedLabel(
  QaidaItem item,
  AppStrings l10n,
  String lessonType,
  String selectedFilter,
) {
  final raw = item.localizedTransliteration(l10n);
  if (lessonType == "vowel_drill" && item.vowelCategory == "trio") {
    final match = RegExp(r"\(([^)]+)\)").firstMatch(raw);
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
  return raw;
}
