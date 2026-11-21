import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/admin_audio_upload_sheet.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

class RaaRulesLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const RaaRulesLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<RaaRulesLessonView> createState() => _RaaRulesLessonViewState();
}

class _RaaRulesLessonViewState extends State<RaaRulesLessonView> {
  String _selectedCategory = "all";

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

    final bool hasPur = baseItems.any((i) => i.vowelCategory == "pur");
    final bool hasBareeq = baseItems.any((i) => i.vowelCategory == "bareeq");
    final bool hasImalah = baseItems.any((i) => i.vowelCategory == "imalah");
    final bool hasLamAllah = baseItems.any(
      (i) =>
          i.vowelCategory == "lam_allah" ||
          i.vowelCategory == "lam_allah_pur" ||
          i.vowelCategory == "lam_allah_bareeq",
    );

    var items = baseItems;
    if (_selectedCategory == "pur") {
      items = baseItems.where((i) => i.vowelCategory == "pur").toList();
    } else if (_selectedCategory == "bareeq") {
      items = baseItems.where((i) => i.vowelCategory == "bareeq").toList();
    } else if (_selectedCategory == "imalah") {
      items = baseItems.where((i) => i.vowelCategory == "imalah").toList();
    } else if (_selectedCategory == "lam_allah") {
      items = baseItems
          .where(
            (i) =>
                i.vowelCategory == "lam_allah" ||
                i.vowelCategory == "lam_allah_pur" ||
                i.vowelCategory == "lam_allah_bareeq",
          )
          .toList();
    }

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 3 : (width > 600 ? 2 : 1);

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              FilterChip(
                label: Text("সকল নিয়ম (${baseItems.length})"),
                selected: _selectedCategory == "all",
                onSelected: (_) => setState(() => _selectedCategory = "all"),
              ),
              if (hasPur) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.circle,
                    size: 14,
                    color: Colors.deepOrange,
                  ),
                  label: const Text("‘র’ পুর (মোটা - তাফখীম)"),
                  selected: _selectedCategory == "pur",
                  onSelected: (_) => setState(() => _selectedCategory = "pur"),
                ),
              ],
              if (hasBareeq) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.circle,
                    size: 14,
                    color: Colors.blue,
                  ),
                  label: const Text("‘র’ বারিক (চিকন - তারক্বীক্ব)"),
                  selected: _selectedCategory == "bareeq",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "bareeq"),
                ),
              ],
              if (hasImalah) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.circle,
                    size: 14,
                    color: Colors.purple,
                  ),
                  label: const Text("ইমালাহ (مَجْرٰهَا)"),
                  selected: _selectedCategory == "imalah",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "imalah"),
                ),
              ],
              if (hasLamAllah) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.circle,
                    size: 14,
                    color: Colors.teal,
                  ),
                  label: const Text("আল্লাহ শব্দের লাম"),
                  selected: _selectedCategory == "lam_allah",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "lam_allah"),
                ),
              ],
            ],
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
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: columns == 1 ? 2.4 : 1.3,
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

                    final isPur = item.vowelCategory == "pur";
                    final isImalah = item.vowelCategory == "imalah";
                    final isLamAllah = item.vowelCategory == "lam_allah" ||
                        item.vowelCategory == "lam_allah_pur" ||
                        item.vowelCategory == "lam_allah_bareeq";

                    final Color ruleColor;
                    final String ruleTitle;
                    if (isImalah) {
                      ruleColor = Colors.purple;
                      ruleTitle = "ইমালাহ (যবর-যেরের মাঝে উচ্চারণ)";
                    } else if (isLamAllah) {
                      final isLamPur = item.tajweedTag == "lam_allah_pur" ||
                          item.vowelCategory == "lam_allah_pur";
                      ruleColor =
                          isLamPur ? Colors.deepOrange : Colors.teal;
                      ruleTitle = isLamPur
                          ? "আল্লাহর লাম (পুর/মোটা)"
                          : "আল্লাহর লাম (বারিক/চিকন)";
                    } else if (isPur) {
                      ruleColor = Colors.deepOrange;
                      ruleTitle = "‘র’ পুর (মুখ গোল ও মোটা)";
                    } else {
                      ruleColor = Colors.blue;
                      ruleTitle = "‘র’ বারিক (চিকন ও নরম)";
                    }

                    return Card(
                      elevation: isPlaying ? 3 : 0.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isPlaying
                              ? primaryColor
                              : ruleColor.withValues(alpha: 0.35),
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
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ruleColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: ruleColor.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      ruleTitle,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: ruleColor,
                                      ),
                                    ),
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
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            color: isPlaying
                                                ? primaryColor
                                                : ruleColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (widget.state.showTransliteration)
                                        Text(
                                          item.transliterationBn,
                                          style: TextStyle(
                                            fontSize: 12.5,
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
                                            fontSize: 9.5,
                                            color: theme
                                                .textTheme.bodySmall?.color
                                                ?.withValues(alpha: 0.7),
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (widget.isStudioMode)
                              Positioned(
                                top: 6,
                                right: 6,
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
