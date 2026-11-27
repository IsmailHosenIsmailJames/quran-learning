import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";

/// Editorial Tajweed rule cards handling:
/// - `advanced_madd`
/// - `nun_sakin_rules`
/// - `meem_sakin_rules`
/// - `raa_rules`
/// - `waqf_simulator` (with interactive Wasl ↔ Waqf switcher)
class QaidaTajweedRulesView extends StatefulWidget {
  final LessonViewConfig config;

  const QaidaTajweedRulesView({super.key, required this.config});

  @override
  State<QaidaTajweedRulesView> createState() => _QaidaTajweedRulesViewState();
}

class _QaidaTajweedRulesViewState extends State<QaidaTajweedRulesView> {
  String _selectedCategory = "all";
  bool _isWaqfMode = true;

  static const Map<String, String> _categoryLabels = {
    "1_alif": "১ আলিফ",
    "3_alif": "৩ আলিফ",
    "4_alif": "৪ আলিফ",
    "muqattaat": "হরুফে মুকাত্তাআত",
    "tanween": "তানবীন পরিচিতি",
    "izhar": "১. ইযহার",
    "izhar_mutlaq": "ইযহারে মুতলাক্ব",
    "idgham": "২. ইদগাম",
    "iqlab": "৩. ইক্বলাব",
    "ikhfa": "৪. ইখফা",
    "ikhfa_shafawi": "১. ইখফায়ে শাফাবী",
    "idgham_shafawi": "২. ইদগামে শাফাবী",
    "izhar_shafawi": "৩. ইযহারে শাফাবী",
    "pur": "‘র’ পুর (মোটা)",
    "bareeq": "‘র’ বারিক (চিকন)",
    "imalah": "ইমালাহ",
    "lam_allah": "আল্লাহ শব্দের লাম",
    "lam_allah_pur": "আল্লাহর লাম (মোটা)",
    "lam_allah_bareeq": "আল্লাহর লাম (চিকন)",
    "sukoon_transform": "সুকূন রূপান্তর",
    "taa_to_haa": "গোল-তা ‘হ্’ সাকিন",
    "two_fathah_stretch": "দুই যবর ১-আলিফ",
    "symbol": "কুরআনী সংকেত",
    "rasmul_khat": "রসমুল খত",
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final lessonType = widget.config.lesson.lessonType;
    final baseItems = widget.config.visibleItems;
    final arabicFont = qaidaArabicFontFamily(widget.config.state.scriptType);

    final bool isWaqfLesson = lessonType == "waqf_simulator";
    final bool hasTransforms = isWaqfLesson &&
        baseItems.any(
          (i) =>
              i.breakdownComponents != null &&
              i.breakdownComponents!.length >= 2,
        );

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
                  "সকল নিয়ম (${BanglaNumeralHelper.toBanglaDigits(baseItems.length)})",
              accent: p.emerald,
            ),
            for (final cat in seen)
              (
                id: cat,
                label: _categoryLabels[cat] ?? cat,
                accent: tajweedColorForTag(cat, p),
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

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 3 : (width > 600 ? 2 : 1);

    return CustomScrollView(
      slivers: [
        ...widget.config.topSlivers,
        if (hasTransforms)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: p.recessed,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _isWaqfMode = false),
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: !_isWaqfMode ? p.paper : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              "ওয়াসল (মিলিয়ে পড়া)",
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: !_isWaqfMode
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: !_isWaqfMode ? p.emerald : p.mutedInk,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _isWaqfMode = true),
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _isWaqfMode ? p.paper : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              "ওয়াকফ (থেমে পড়া)",
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: _isWaqfMode
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: _isWaqfMode ? p.tajweedHeavy : p.mutedInk,
                              ),
                            ),
                          ),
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
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                widget.config.showMissingOnly
                    ? "এই ফিল্টারে কোনো অডিও বাকি নেই!"
                    : "কোনো নিয়ম পাওয়া যায়নি",
                style: TextStyle(color: p.mutedInk),
              ),
            ),
          )
        else if (columns == 1)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Gap(10),
              itemBuilder: (context, index) {
                return _RuleCard(
                  item: items[index],
                  arabicFont: arabicFont,
                  isWaqfLesson: isWaqfLesson,
                  isWaqfMode: _isWaqfMode,
                  config: widget.config,
                );
              },
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.32,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return _RuleCard(
                    item: items[index],
                    arabicFont: arabicFont,
                    isWaqfLesson: isWaqfLesson,
                    isWaqfMode: _isWaqfMode,
                    config: widget.config,
                  );
                },
                childCount: items.length,
              ),
            ),
          ),
      ],
    );
  }
}

class _RuleCard extends StatelessWidget {
  final QaidaItem item;
  final String arabicFont;
  final bool isWaqfLesson;
  final bool isWaqfMode;
  final LessonViewConfig config;

  const _RuleCard({
    required this.item,
    required this.arabicFont,
    required this.isWaqfLesson,
    required this.isWaqfMode,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = config.state;
    final isActive = state.activePlayingItemId == item.itemId;
    final hasAudio = state.manifest[item.itemId]?.url != null;

    final meta = _resolveRuleMeta(item, p);

    final bool hasTransform = isWaqfLesson &&
        item.breakdownComponents != null &&
        item.breakdownComponents!.length >= 2;
    final String displayText = hasTransform && isWaqfMode
        ? item.breakdownComponents![1]
        : qaidaArabicText(item, state.scriptType);

    return MushafCard(
      isActive: isActive,
      accentColor: meta.color,
      padding: const EdgeInsets.all(14),
      onTap: () => config.isStudioMode
          ? config.onAdminRecordTap(item)
          : config.onItemTap(item),
      onLongPress: () => config.onItemLongPress(item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Flexible(
                child: TajweedRulePill(label: meta.label, color: meta.color),
              ),
              const Spacer(),
              if (config.isStudioMode)
                Icon(
                  hasAudio
                      ? FluentIcons.checkmark_circle_16_filled
                      : FluentIcons.mic_16_regular,
                  size: 16,
                  color: hasAudio ? p.success : p.danger,
                )
              else if (hasAudio)
                Icon(
                  isActive
                      ? FluentIcons.speaker_2_20_filled
                      : FluentIcons.speaker_2_16_regular,
                  size: 16,
                  color: isActive ? p.emerald : p.mutedInk,
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  displayText,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: arabicFont,
                    fontSize: 32,
                    height: 1.4,
                    color: isActive
                        ? p.emerald
                        : (state.showTajweedColors ? meta.color : p.ink),
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (state.showTransliteration)
                Text(
                  item.transliterationBn,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
              if (item.hintBn != null && item.hintBn!.isNotEmpty) ...[
                const Gap(2),
                Text(
                  item.hintBn!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: p.mutedInk,
                    height: 1.3,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  ({String label, Color color}) _resolveRuleMeta(QaidaItem item, AppPalette p) {
    final cat = item.vowelCategory ?? item.tajweedTag;
    if (isWaqfLesson) {
      if (cat == "symbol") {
        return (label: "ওয়াকফের সংকেত", color: p.tajweedIkhfa);
      }
      if (cat == "rasmul_khat") {
        return (
          label: isWaqfMode ? "রসমুল খত (উচ্চারণ)" : "রসমুল খত (লিখিত)",
          color: p.tajweedHeavy,
        );
      }
      return (
        label: isWaqfMode ? "ওয়াকফ (থেমে পড়া)" : "ওয়াসল (মিলিয়ে পড়া)",
        color: isWaqfMode ? p.tajweedHeavy : p.emerald,
      );
    }

    switch (cat) {
      case "1_alif":
        return (label: "১ আলিফ মাদ", color: p.tajweedQalqalah);
      case "3_alif":
        return (label: "৩ আলিফ মাদ", color: p.tajweedIkhfa);
      case "4_alif":
        return (label: "৪ আলিফ মাদ", color: p.tajweedHeavy);
      case "muqattaat":
        return (label: "হরুফে মুকাত্তাআত", color: p.tajweedMadd);
      case "tanween":
        return (label: "তানবীন", color: p.mutedInk);
      case "izhar":
        return (label: "ইযহার (স্পষ্ট)", color: p.tajweedQalqalah);
      case "izhar_mutlaq":
        return (label: "ইযহারে মুতলাক্ব", color: p.tajweedHeavy);
      case "idgham":
        return (
          label: item.tajweedTag == "idgham_no_ghunnah"
              ? "ইদগাম বেলাগুন্নাহ"
              : "ইদগাম বাগুন্নাহ",
          color: p.tajweedGhunnah,
        );
      case "iqlab":
        return (label: "ইক্বলাব (মীম রূপান্তর)", color: p.tajweedIkhfa);
      case "ikhfa":
        return (label: "ইখফা (গোপন গুন্নাহ)", color: p.tajweedMadd);
      case "ikhfa_shafawi":
        return (label: "ইখফায়ে শাফাবী", color: p.tajweedMadd);
      case "idgham_shafawi":
        return (label: "ইদগামে শাফাবী", color: p.tajweedGhunnah);
      case "izhar_shafawi":
        return (label: "ইযহারে শাফাবী", color: p.tajweedQalqalah);
      case "pur":
        return (label: "‘র’ পুর (মোটা)", color: p.tajweedHeavy);
      case "bareeq":
        return (label: "‘র’ বারিক (চিকন)", color: p.tajweedIkhfa);
      case "imalah":
        return (label: "ইমালাহ", color: p.tajweedMadd);
      case "lam_allah_pur":
        return (label: "আল্লাহর লাম (মোটা)", color: p.tajweedHeavy);
      case "lam_allah_bareeq":
        return (label: "আল্লাহর লাম (চিকন)", color: p.tajweedQalqalah);
      default:
        return (label: "তাজবীদ নিয়ম", color: p.emerald);
    }
  }
}
