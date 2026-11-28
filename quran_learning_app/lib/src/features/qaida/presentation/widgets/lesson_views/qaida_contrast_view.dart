import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";

/// Side-by-side articulation contrast cards for `similar_sounds_comparison`.
class QaidaContrastView extends StatefulWidget {
  final LessonViewConfig config;

  const QaidaContrastView({super.key, required this.config});

  @override
  State<QaidaContrastView> createState() => _QaidaContrastViewState();
}

class _QaidaContrastViewState extends State<QaidaContrastView> {
  String _selectedCategory = "all";

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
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
              label: l10n.allCount(baseItems.length),
              accent: p.emerald,
            ),
            for (final cat in seen)
              (
                id: cat,
                label: l10n.lessonCategoryLabel(cat),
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

    return CustomScrollView(
      slivers: [
        ...widget.config.topSlivers,
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: MushafCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              backgroundColor: p.tajweedHeavy.withValues(alpha: 0.08),
              accentColor: p.tajweedHeavy,
              child: Row(
                children: [
                  Icon(
                    FluentIcons.warning_20_regular,
                    size: 19,
                    color: p.tajweedHeavy,
                  ),
                  const Gap(10),
                  Expanded(
                    child: Text(
                      l10n.contrastWarning,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: p.tajweedHeavy,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: LessonFilterStrip(
            filters: filters,
            selectedId: effectiveCategory,
            onSelected: (id) => setState(() => _selectedCategory = id),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Gap(12),
            itemBuilder: (context, index) {
              final item = items[index];
              final isActive = state.activePlayingItemId == item.itemId;
              final hasAudio = state.manifest[item.itemId]?.url != null;
              final comps = item.breakdownComponents ?? const [];

              final hint = item.localizedHint(l10n);

              return MushafCard(
                isActive: isActive,
                padding: const EdgeInsets.all(14),
                onTap: () => widget.config.isStudioMode
                    ? widget.config.onAdminRecordTap(item)
                    : widget.config.onItemTap(item),
                onLongPress: () => widget.config.onItemLongPress(item),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: isActive ? p.emerald : p.emeraldSoft,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isActive
                                ? FluentIcons.speaker_2_20_filled
                                : FluentIcons.play_16_filled,
                            size: 17,
                            color: isActive ? p.paper : p.emerald,
                          ),
                        ),
                        const Gap(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (state.showTransliteration)
                                Text(
                                  item.localizedTransliteration(l10n),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: p.ink,
                                  ),
                                ),
                              if (l10n.isBangla &&
                                  state.showTransliteration &&
                                  item.transliterationEn.isNotEmpty)
                                Text(
                                  item.transliterationEn,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: p.mutedInk,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (widget.config.isStudioMode)
                          IconButton(
                            onPressed: () =>
                                widget.config.onAdminRecordTap(item),
                            icon: Icon(
                              hasAudio
                                  ? FluentIcons.mic_sparkle_20_filled
                                  : FluentIcons.mic_20_regular,
                              color: hasAudio ? p.success : p.danger,
                            ),
                          ),
                      ],
                    ),
                    const Gap(12),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: comps.isNotEmpty
                          ? Wrap(
                              alignment: WrapAlignment.spaceEvenly,
                              spacing: 10,
                              runSpacing: 8,
                              children: comps.map((letter) {
                                final heavy = isHeavyArabicLetter(letter);
                                final c = heavy ? p.tajweedHeavy : p.emerald;
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.withValues(alpha: 0.09),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: c.withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        letter,
                                        style: TextStyle(
                                          fontFamily: arabicFont,
                                          fontSize: 34,
                                          height: 1.35,
                                          color: c,
                                        ),
                                      ),
                                      Text(
                                        heavy
                                            ? l10n.heavyLetterBadge
                                            : l10n.lightLetterBadge,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: c,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            )
                          : Center(
                              child: Text(
                                qaidaArabicText(item, state.scriptType),
                                style: TextStyle(
                                  fontFamily: arabicFont,
                                  fontSize: 34,
                                  color: p.emerald,
                                ),
                              ),
                            ),
                    ),
                    if (hint != null && hint.isNotEmpty) ...[
                      const Gap(10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: p.recessed.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          hint,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: p.ink.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
