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

class QalqalahBounceLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const QalqalahBounceLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<QalqalahBounceLessonView> createState() =>
      _QalqalahBounceLessonViewState();
}

class _QalqalahBounceLessonViewState extends State<QalqalahBounceLessonView> {
  String _selectedCategory = "all";

  static const Map<String, ({String label, IconData icon})> _categoryMeta = {
    "qalqalah": (label: "ক্বলক্বলাহ (৫ হরফ)", icon: Icons.waves_rounded),
    "normal_jazm": (label: "সাধারণ জযম", icon: Icons.anchor_rounded),
    "hamzah_jazm": (label: "হামযাহ ঝটকা", icon: Icons.bolt_rounded),
    "silent_before_jazm": (
      label: "হরকতহীন হরফ বাদ",
      icon: Icons.visibility_off_outlined,
    ),
    "word_practice": (label: "শব্দ ও আয়াত মশক", icon: Icons.menu_book_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final arabicFont = qaidaArabicFontFamily(widget.state.scriptType);

    var baseItems = widget.lesson.items;
    if (widget.isStudioMode && widget.showMissingOnly) {
      baseItems = baseItems
          .where((i) => widget.state.manifest[i.itemId]?.url == null)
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
    final int columns = width > 900 ? 4 : (width > 600 ? 3 : 2);

    return Column(
      children: [
        if (categories.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: Text("সকল জযম (${baseItems.length})"),
                  selected: _selectedCategory == "all",
                  onSelected: (_) => setState(() => _selectedCategory = "all"),
                ),
                ...categories.map((cat) {
                  final meta = _categoryMeta[cat] ??
                      (label: cat, icon: Icons.label_outline_rounded);
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FilterChip(
                      avatar: Icon(meta.icon, size: 16),
                      label: Text(meta.label),
                      selected: _selectedCategory == cat,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    ),
                  );
                }),
              ],
            ),
          ),

        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    widget.showMissingOnly
                        ? "এই ফিল্টারে কোনো অডিও মিসিং নেই!"
                        : "কোনো হরফ পাওয়া যায়নি",
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              : Directionality(
                  textDirection: TextDirection.rtl,
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.88,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isPlaying =
                          widget.state.activePlayingItemId == item.itemId &&
                              widget.state.isPlaying;
                      final hasAudio =
                          widget.state.manifest[item.itemId]?.url != null;
                      final isAudioMissing = !hasAudio;
                      final isQalqalah = item.vowelCategory == "qalqalah";
                      final isHamzah = item.vowelCategory == "hamzah_jazm";
                      final isSilentRule =
                          item.vowelCategory == "silent_before_jazm";
                      final isWordPractice =
                          item.vowelCategory == "word_practice";

                      final String badgeText = isQalqalah
                          ? "ক্বলক্বলাহ"
                          : isHamzah
                              ? "হামযাহ ঝটকা"
                              : isSilentRule
                                  ? "সাকিন নিয়ম"
                                  : isWordPractice
                                      ? "শব্দ মশক"
                                      : "সাধারণ জযম";

                      final Color badgeBg = isQalqalah
                          ? Colors.teal.withValues(alpha: 0.15)
                          : isHamzah
                              ? Colors.amber.withValues(alpha: 0.2)
                              : isSilentRule
                                  ? Colors.deepOrange.withValues(alpha: 0.14)
                                  : theme.colorScheme.surfaceContainerHighest;

                      final Color? badgeFg = isQalqalah
                          ? Colors.teal.shade800
                          : isHamzah
                              ? Colors.amber.shade900
                              : isSilentRule
                                  ? Colors.deepOrange.shade800
                                  : theme.textTheme.bodySmall?.color;

                      return Card(
                        elevation: isPlaying ? 3 : 0.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isPlaying
                                ? primaryColor
                                : (isQalqalah
                                    ? Colors.teal.withValues(alpha: 0.35)
                                    : theme.dividerColor
                                        .withValues(alpha: 0.15)),
                            width: isPlaying ? 2 : 1,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            if (widget.isStudioMode) {
                              _openAdminUploadSheet(context, item);
                            } else {
                              widget.cubit.playItem(item);
                              if (item.hintBn != null) {
                                Fluttertoast.showToast(
                                  msg: item.hintBn!,
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                );
                              }
                            }
                          },
                          child: Stack(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: badgeBg,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            badgeText,
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.bold,
                                              color: badgeFg,
                                            ),
                                          ),
                                        ),
                                        if (isPlaying)
                                          const Icon(
                                            Icons.waves_rounded,
                                            size: 16,
                                            color: Colors.teal,
                                          )
                                              .animate(
                                                  onPlay: (c) => c.repeat())
                                              .scale(
                                                begin: const Offset(1, 1),
                                                end: const Offset(1.3, 1.3),
                                                duration: 400.ms,
                                              ),
                                      ],
                                    ),
                                    Expanded(
                                      child: Center(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            qaidaArabicText(
                                              item,
                                              widget.state.scriptType,
                                            ),
                                            textDirection: TextDirection.rtl,
                                            style: TextStyle(
                                              fontFamily: arabicFont,
                                              fontSize: 34,
                                              height: 1.2,
                                              fontWeight: FontWeight.bold,
                                              color: isPlaying
                                                  ? primaryColor
                                                  : (isQalqalah
                                                      ? Colors.teal.shade700
                                                      : theme.textTheme
                                                          .titleLarge?.color),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Column(
                                      children: [
                                        if (widget.state.showTransliteration)
                                          Text(
                                            item.transliterationBn,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: primaryColor,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        if (item.hintBn != null) ...[
                                          const Gap(2),
                                          Text(
                                            item.hintBn!,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              fontSize: 9,
                                              color: theme
                                                  .textTheme.bodySmall?.color
                                                  ?.withValues(alpha: 0.7),
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.isStudioMode)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: InkWell(
                                    onTap: () =>
                                        _openAdminUploadSheet(context, item),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: isAudioMissing
                                            ? Colors.red.withValues(alpha: 0.15)
                                            : Colors.green
                                                .withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isAudioMissing
                                            ? FluentIcons.mic_sparkle_20_regular
                                            : FluentIcons.checkmark_16_filled,
                                        size: 14,
                                        color: isAudioMissing
                                            ? Colors.red
                                            : Colors.green,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  void _openAdminUploadSheet(BuildContext context, QaidaItem item) {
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
}
