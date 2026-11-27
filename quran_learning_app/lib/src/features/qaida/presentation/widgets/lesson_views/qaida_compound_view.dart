import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_adaptive_grid.dart";

/// Unified view for `compound_deconstruction` lessons (Murakkabat & letter heads).
class QaidaCompoundView extends StatefulWidget {
  final LessonViewConfig config;

  const QaidaCompoundView({super.key, required this.config});

  @override
  State<QaidaCompoundView> createState() => _QaidaCompoundViewState();
}

class _QaidaCompoundViewState extends State<QaidaCompoundView> {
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
    final p = context.palette;
    final state = widget.config.state;
    final arabicFont = qaidaArabicFontFamily(state.scriptType);
    final baseItems = widget.config.visibleItems;

    final seen = <String>{};
    for (final item in baseItems) {
      final cat = item.vowelCategory;
      if (cat != null && cat.isNotEmpty) {
        seen.add(cat);
      }
    }

    final filters = LessonFilterStrip.shouldShowCategories(baseItems, seen)
        ? <({String id, String label, Color? accent})>[
            (
              id: "all",
              label:
                  "সকল (${BanglaNumeralHelper.toBanglaDigits(baseItems.length)})",
              accent: p.emerald,
            ),
            for (final cat in seen)
              (
                id: cat,
                label: _categoryLabels[cat] ?? cat,
                accent: p.emerald,
              ),
          ]
        : const <({String id, String label, Color? accent})>[];

    final effectiveCategory =
        filters.any((f) => f.id == _selectedCategory) ? _selectedCategory : "all";
    final items = effectiveCategory == "all"
        ? baseItems
        : baseItems
            .where((i) => i.vowelCategory == effectiveCategory)
            .toList();

    final hasAnyBreakdown = baseItems.any(
      (i) => i.breakdownComponents != null && i.breakdownComponents!.isNotEmpty,
    );

    return CustomScrollView(
      slivers: [
        ...widget.config.topSlivers,
        SliverToBoxAdapter(
          child: LessonFilterStrip(
            leading: hasAnyBreakdown
                ? FilterChip(
                    avatar: Icon(
                      _isDeconstructMode
                          ? FluentIcons.puzzle_piece_20_filled
                          : FluentIcons.puzzle_piece_20_regular,
                      size: 16,
                      color: _isDeconstructMode ? p.emerald : p.mutedInk,
                    ),
                    label: const Text("বিশ্লেষণ"),
                    selected: _isDeconstructMode,
                    onSelected: (v) => setState(() => _isDeconstructMode = v),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  )
                : null,
            filters: filters,
            selectedId: effectiveCategory,
            onSelected: (id) => setState(() => _selectedCategory = id),
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                widget.config.showMissingOnly
                    ? "এই অধ্যায়ে কোনো অডিও বাকি নেই!"
                    : "কোনো আইটেম পাওয়া যায়নি",
                style: TextStyle(color: p.mutedInk),
              ),
            ),
          )
        else
          SliverQaidaAdaptiveRows(
            items: items,
            maxColsResolver: (w) => w > 900 ? 5 : (w > 600 ? 4 : 3),
            spanResolver: (item, availableWidth, maxCols, textScaler) {
              return QaidaAdaptiveLayoutEngine.resolveRequiredSpan(
                availableWidth: availableWidth,
                maxCols: maxCols,
                crossAxisSpacing: 10,
                tileHorizontalPadding: 22,
                arabicText: qaidaArabicText(item, state.scriptType),
                arabicStyle: TextStyle(
                  fontFamily: arabicFont,
                  fontSize: 28,
                  height: 1.35,
                ),
                transliterationText:
                    state.showTransliteration ? item.transliterationBn : null,
                transliterationStyle: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
                breakdownChips: _isDeconstructMode
                    ? (item.breakdownComponents ?? const [])
                    : const [],
                chipStyle: TextStyle(
                  fontFamily: arabicFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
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
              final isActive = state.activePlayingItemId == item.itemId;
              final hasAudio = state.manifest[item.itemId]?.url != null;
              final comps = item.breakdownComponents ?? const [];

              return MushafCard(
                isActive: isActive,
                padding: isFullWidth
                    ? const EdgeInsets.fromLTRB(16, 14, 16, 12)
                    : const EdgeInsets.fromLTRB(10, 12, 10, 10),
                onTap: () => widget.config.isStudioMode
                    ? widget.config.onAdminRecordTap(item)
                    : widget.config.onItemTap(item),
                onLongPress: () => widget.config.onItemLongPress(item),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: _isDeconstructMode ? 96 : 78,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (widget.config.isStudioMode)
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: hasAudio ? p.success : p.danger,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              hasAudio ? Icons.check : Icons.mic_rounded,
                              size: 12,
                              color: p.paper,
                            ),
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: widget.config.isStudioMode ? 12 : 0,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                qaidaArabicText(item, state.scriptType),
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontFamily: arabicFont,
                                  fontSize: isFullWidth ? 32 : 30,
                                  height: 1.35,
                                  color: p.ink,
                                ),
                              ),
                            ),
                            if (_isDeconstructMode && comps.isNotEmpty) ...[
                              const Gap(6),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 4,
                                runSpacing: 4,
                                children: comps.map((c) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.emeraldSoft,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: p.emerald.withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Text(
                                      c,
                                      textDirection: TextDirection.rtl,
                                      style: TextStyle(
                                        fontFamily: arabicFont,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: p.emerald,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                            if (state.showTransliteration &&
                                item.transliterationBn.isNotEmpty) ...[
                              const Gap(5),
                              Text(
                                item.transliterationBn,
                                textDirection: TextDirection.ltr,
                                maxLines: isFullWidth ? 3 : 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isFullWidth ? 12 : 11.5,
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
            },
          ),
      ],
    );
  }
}
