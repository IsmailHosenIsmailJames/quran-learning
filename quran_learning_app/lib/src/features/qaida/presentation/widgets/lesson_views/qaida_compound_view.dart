import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";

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
    final filters = <({String id, String label, Color? accent})>[
      (
        id: "all",
        label: "সকল (${BanglaNumeralHelper.toBanglaDigits(baseItems.length)})",
        accent: p.emerald,
      ),
    ];
    for (final item in baseItems) {
      final cat = item.vowelCategory;
      if (cat != null && cat.isNotEmpty && seen.add(cat)) {
        filters.add((
          id: cat,
          label: _categoryLabels[cat] ?? cat,
          accent: p.emerald,
        ));
      }
    }

    final items = _selectedCategory == "all"
        ? baseItems
        : baseItems.where((i) => i.vowelCategory == _selectedCategory).toList();

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 5 : (width > 600 ? 4 : 2);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: MushafCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            backgroundColor: p.recessed.withValues(alpha: 0.65),
            child: Row(
              children: [
                Icon(
                  FluentIcons.puzzle_piece_20_regular,
                  size: 19,
                  color: p.emerald,
                ),
                const Gap(10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "মুরাক্কাব বিশ্লেষণ",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: p.ink,
                        ),
                      ),
                      Text(
                        _isDeconstructMode
                            ? "যুক্ত হরফের পৃথক মাথা নিচে দেখানো হচ্ছে"
                            : "সংযুক্ত পূর্ণাঙ্গ রূপ প্রদর্শিত হচ্ছে",
                        style: TextStyle(fontSize: 11, color: p.mutedInk),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _isDeconstructMode,
                  activeTrackColor: p.emerald,
                  onChanged: (v) => setState(() => _isDeconstructMode = v),
                ),
              ],
            ),
          ),
        ),
        LessonFilterStrip(
          filters: filters,
          selectedId: _selectedCategory,
          onSelected: (id) => setState(() => _selectedCategory = id),
        ),
        Expanded(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: _isDeconstructMode ? 0.88 : 1.06,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isActive = state.activePlayingItemId == item.itemId;
                final hasAudio = state.manifest[item.itemId]?.url != null;
                final comps = item.breakdownComponents ?? const [];

                return MushafCard(
                  isActive: isActive,
                  padding: const EdgeInsets.all(10),
                  onTap: () => widget.config.isStudioMode
                      ? widget.config.onAdminRecordTap(item)
                      : widget.config.onItemTap(item),
                  onLongPress: () => widget.config.onItemLongPress(item),
                  child: Stack(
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
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  qaidaArabicText(item, state.scriptType),
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily: arabicFont,
                                    fontSize: 34,
                                    height: 1.35,
                                    color: p.ink,
                                  ),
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
                            if (state.showTransliteration) ...[
                              const Gap(4),
                              Text(
                                item.transliterationBn,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: p.mutedInk,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
