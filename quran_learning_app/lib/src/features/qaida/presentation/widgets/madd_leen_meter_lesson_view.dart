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

class MaddLeenMeterLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const MaddLeenMeterLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<MaddLeenMeterLessonView> createState() =>
      _MaddLeenMeterLessonViewState();
}

class _MaddLeenMeterLessonViewState extends State<MaddLeenMeterLessonView> {
  String _selectedCategory = "all";

  static const Map<String, ({String label, Color color})> _categoryMeta = {
    "madd_letter": (label: "মাদের হরফ ৩টি (১ আলিফ)", color: Colors.purple),
    "khara_harakat": (label: "মাদের হরকত ৩টি (খাড়া)", color: Colors.indigo),
    "leen_letter": (label: "লীনের হরফ ২টি (নরম)", color: Colors.teal),
    "contrast": (label: "উচ্চারণের পার্থক্য", color: Colors.deepOrange),
    "word_practice": (label: "পাঠ অনুশীলনী", color: Colors.amber),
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
    final int columns = width > 900 ? 5 : (width > 600 ? 4 : 3);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.purple.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.waves_rounded,
                  color: Colors.purple,
                  size: 20,
                ),
                const Gap(8),
                Expanded(
                  child: Text(
                    "মাদের হরফে ১ আলিফ টেনে পড়ুন • লীনের হরফে নরম সুরে তাড়াতাড়ি পড়ুন",
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.purple.shade900,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (categories.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: Text("সব (${baseItems.length})"),
                    selected: _selectedCategory == "all",
                    onSelected: (_) =>
                        setState(() => _selectedCategory = "all"),
                    selectedColor: primaryColor.withValues(alpha: 0.2),
                  ),
                  ...categories.map((cat) {
                    final meta = _categoryMeta[cat] ??
                        (label: cat, color: primaryColor);
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        label: Text(meta.label),
                        selected: _selectedCategory == cat,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                        selectedColor: meta.color.withValues(alpha: 0.2),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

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
                      childAspectRatio: 0.92,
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

                      return _MaddLeenCard(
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
                              msg: item.hintBn ?? "অডিও শীঘ্রই যুক্ত হচ্ছে",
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

class _MaddLeenCard extends StatelessWidget {
  final QaidaItem item;
  final String scriptType;
  final bool showTransliteration;
  final bool isActive;
  final bool isCompleted;
  final bool hasAudio;
  final bool isAdminMode;
  final VoidCallback onTap;
  final VoidCallback onAdminUploadTap;

  const _MaddLeenCard({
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

    final isLeen =
        item.tajweedTag == "leen" || item.vowelCategory == "leen_letter";
    final cardBg = isActive
        ? (isLeen ? Colors.teal : Colors.purple)
            .withValues(alpha: isDark ? 0.25 : 0.15)
        : isCompleted
            ? (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.03))
            : theme.cardColor;

    final borderColor = isActive
        ? (isLeen ? Colors.teal : Colors.purple)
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
                    color: (isLeen ? Colors.teal : Colors.purple)
                        .withValues(alpha: 0.25),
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
                    color: isLeen ? Colors.teal : Colors.purple,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isLeen ? Icons.speed : Icons.waves,
                        size: 10,
                        color: Colors.white,
                      ),
                      const Gap(2),
                      Text(
                        isLeen ? "তাড়াতাড়ি" : "১ আলিফ টান",
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                      begin: const Offset(0.9, 0.9),
                      end: const Offset(1.05, 1.05),
                      duration: 400.ms,
                    ),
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
                          qaidaArabicText(item, scriptType),
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: qaidaArabicFontFamily(scriptType),
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: isLeen ? Colors.teal.shade800 : null,
                          ),
                        ),
                      ),
                    ),
                  ),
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
