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

class MeemSakinLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const MeemSakinLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<MeemSakinLessonView> createState() => _MeemSakinLessonViewState();
}

class _MeemSakinLessonViewState extends State<MeemSakinLessonView> {
  String _selectedCategory = "all";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final arabicFont = qaidaArabicFontFamily(widget.state.scriptType);

    var items = widget.lesson.items;
    if (widget.isStudioMode && widget.showMissingOnly) {
      items = items
          .where((i) => widget.state.manifest[i.itemId]?.url == null)
          .toList();
    }

    if (_selectedCategory == "ikhfa_shafawi") {
      items = items.where((i) => i.vowelCategory == "ikhfa_shafawi").toList();
    } else if (_selectedCategory == "idgham_shafawi") {
      items = items.where((i) => i.vowelCategory == "idgham_shafawi").toList();
    } else if (_selectedCategory == "izhar_shafawi") {
      items = items.where((i) => i.vowelCategory == "izhar_shafawi").toList();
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
                label: Text("সকল নিয়ম (${widget.lesson.items.length})"),
                selected: _selectedCategory == "all",
                onSelected: (_) => setState(() => _selectedCategory = "all"),
              ),
              const Gap(8),
              FilterChip(
                avatar: const Icon(
                  Icons.visibility_off_outlined,
                  size: 16,
                  color: Colors.purple,
                ),
                label: const Text("১. ইখফায়ে শাফাবী (ب)"),
                selected: _selectedCategory == "ikhfa_shafawi",
                onSelected: (_) =>
                    setState(() => _selectedCategory = "ikhfa_shafawi"),
              ),
              const Gap(8),
              FilterChip(
                avatar: const Icon(
                  Icons.merge_type_rounded,
                  size: 16,
                  color: Colors.amber,
                ),
                label: const Text("২. ইদগামে শাফাবী (م)"),
                selected: _selectedCategory == "idgham_shafawi",
                onSelected: (_) =>
                    setState(() => _selectedCategory = "idgham_shafawi"),
              ),
              const Gap(8),
              FilterChip(
                avatar: const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 16,
                  color: Colors.teal,
                ),
                label: const Text("৩. ইযহারে শাফাবী (২৬ হরফ)"),
                selected: _selectedCategory == "izhar_shafawi",
                onSelected: (_) =>
                    setState(() => _selectedCategory = "izhar_shafawi"),
              ),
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

                    Color ruleColor;
                    String ruleTitle;
                    if (item.vowelCategory == "ikhfa_shafawi") {
                      ruleColor = Colors.purple;
                      ruleTitle = "ইখফায়ে শাফাবী (ঠোঁট নরম গুন্নাহ)";
                    } else if (item.vowelCategory == "idgham_shafawi") {
                      ruleColor = Colors.amber.shade800;
                      ruleTitle = "ইদগামে শাফাবী (মীম মিলিয়ে গুন্নাহ)";
                    } else {
                      ruleColor = Colors.teal;
                      ruleTitle = "ইযহারে শাফাবী (ঠোঁট মিলিয়ে স্পষ্ট)";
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
                                                : theme
                                                    .textTheme.titleLarge?.color,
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
