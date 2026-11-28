import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";

/// Authentic Mushaf verse & dua recitation view for `surah_recitation`.
class QaidaRecitationView extends StatefulWidget {
  final LessonViewConfig config;

  const QaidaRecitationView({super.key, required this.config});

  @override
  State<QaidaRecitationView> createState() => _QaidaRecitationViewState();
}

class _QaidaRecitationViewState extends State<QaidaRecitationView> {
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
          child: LessonFilterStrip(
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
                    ? l10n.noMissingAudioInFilter
                    : l10n.noAyahsFound,
                style: TextStyle(color: p.mutedInk),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Gap(12),
              itemBuilder: (context, index) {
                    final item = items[index];
                    final isActive = state.activePlayingItemId == item.itemId;
                    final hasAudio = state.manifest[item.itemId]?.url != null;
                    final catLabel = item.vowelCategory != null
                        ? l10n.lessonCategoryLabel(item.vowelCategory!)
                        : null;
                    final translit = item.localizedTransliteration(l10n);
                    final hint = item.localizedHint(l10n);

                    return MushafCard(
                      isActive: isActive,
                      padding: const EdgeInsets.all(16),
                      onTap: () => widget.config.isStudioMode
                          ? widget.config.onAdminRecordTap(item)
                          : widget.config.onItemTap(item),
                      onLongPress: () => widget.config.onItemLongPress(item),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              AyahMedallion(
                                number: index + 1,
                                size: 32,
                                isCompleted: isActive,
                              ),
                              if (catLabel != null) ...[
                                const Gap(8),
                                TajweedRulePill(
                                  label: catLabel,
                                  color: p.emerald,
                                ),
                              ],
                              const Spacer(),
                              if (widget.config.isStudioMode)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (hasAudio ? p.success : p.danger)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        hasAudio
                                            ? FluentIcons.checkmark_16_filled
                                            : FluentIcons.mic_16_regular,
                                        size: 13,
                                        color: hasAudio ? p.success : p.danger,
                                      ),
                                      const Gap(4),
                                      Text(
                                        hasAudio
                                            ? l10n.audioReady
                                            : l10n.noRecording,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              hasAudio ? p.success : p.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (hasAudio)
                                Icon(
                                  isActive
                                      ? FluentIcons.speaker_2_20_filled
                                      : FluentIcons.speaker_2_16_regular,
                                  size: 18,
                                  color: isActive ? p.emerald : p.mutedInk,
                                ),
                            ],
                          ),
                          const Gap(14),
                          Text(
                            qaidaArabicText(item, state.scriptType),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: arabicFont,
                              fontSize: 27,
                              height: 1.75,
                              color: isActive ? p.emerald : p.ink,
                            ),
                          ),
                          if (state.showTransliteration &&
                              translit.isNotEmpty) ...[
                            const Gap(10),
                            Text(
                              translit,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: p.emerald,
                                height: 1.4,
                              ),
                            ),
                          ],
                          if (hint != null && hint.isNotEmpty) ...[
                            const Gap(6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: p.recessed.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                hint,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  height: 1.35,
                                  color: p.mutedInk,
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
