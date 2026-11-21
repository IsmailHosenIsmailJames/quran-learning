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

class NunSakinLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const NunSakinLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<NunSakinLessonView> createState() => _NunSakinLessonViewState();
}

class _NunSakinLessonViewState extends State<NunSakinLessonView> {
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

    final bool hasTanween = baseItems.any((i) => i.vowelCategory == "tanween");
    final bool hasIzhar = baseItems.any((i) => i.vowelCategory == "izhar");
    final bool hasIzharMutlaq = baseItems.any(
      (i) =>
          i.vowelCategory == "izhar_mutlaq" ||
          i.tajweedTag == "izhar_mutlaq",
    );
    final bool hasIdgham = baseItems.any((i) => i.vowelCategory == "idgham");
    final bool hasIqlab = baseItems.any((i) => i.vowelCategory == "iqlab");
    final bool hasIkhfa = baseItems.any((i) => i.vowelCategory == "ikhfa");

    var items = baseItems;
    if (_selectedCategory == "tanween") {
      items = baseItems.where((i) => i.vowelCategory == "tanween").toList();
    } else if (_selectedCategory == "izhar") {
      items = baseItems.where((i) => i.vowelCategory == "izhar").toList();
    } else if (_selectedCategory == "izhar_mutlaq") {
      items = baseItems
          .where(
            (i) =>
                i.vowelCategory == "izhar_mutlaq" ||
                i.tajweedTag == "izhar_mutlaq",
          )
          .toList();
    } else if (_selectedCategory == "idgham") {
      items = baseItems.where((i) => i.vowelCategory == "idgham").toList();
    } else if (_selectedCategory == "iqlab") {
      items = baseItems.where((i) => i.vowelCategory == "iqlab").toList();
    } else if (_selectedCategory == "ikhfa") {
      items = baseItems.where((i) => i.vowelCategory == "ikhfa").toList();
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
              if (hasTanween) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.looks_two_outlined,
                    size: 16,
                    color: Colors.blueGrey,
                  ),
                  label: const Text("তানবীন পরিচিতি"),
                  selected: _selectedCategory == "tanween",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "tanween"),
                ),
              ],
              if (hasIzhar) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: Colors.teal,
                  ),
                  label: const Text("১. ইযহার (স্পষ্ট)"),
                  selected: _selectedCategory == "izhar",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "izhar"),
                ),
              ],
              if (hasIdgham) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.merge_type_rounded,
                    size: 16,
                    color: Colors.amber,
                  ),
                  label: const Text("২. ইদগাম (মিলানো)"),
                  selected: _selectedCategory == "idgham",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "idgham"),
                ),
              ],
              if (hasIzharMutlaq) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.rule_rounded,
                    size: 16,
                    color: Colors.deepOrange,
                  ),
                  label: const Text("ইযহারে মুতলাক্ব"),
                  selected: _selectedCategory == "izhar_mutlaq",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "izhar_mutlaq"),
                ),
              ],
              if (hasIqlab) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.change_circle_outlined,
                    size: 16,
                    color: Colors.blue,
                  ),
                  label: const Text("৩. ইক্বলাব (মীম রূপান্তর)"),
                  selected: _selectedCategory == "iqlab",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "iqlab"),
                ),
              ],
              if (hasIkhfa) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(
                    Icons.visibility_off_outlined,
                    size: 16,
                    color: Colors.purple,
                  ),
                  label: const Text("৪. ইখফা (গোপন গুন্নাহ)"),
                  selected: _selectedCategory == "ikhfa",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "ikhfa"),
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

                    Color ruleColor;
                    String ruleTitle;
                    if (item.vowelCategory == "tanween") {
                      ruleColor = Colors.blueGrey;
                      ruleTitle = "তানবীন (দুই হরকত)";
                    } else if (item.vowelCategory == "izhar_mutlaq" ||
                        item.tajweedTag == "izhar_mutlaq") {
                      ruleColor = Colors.deepOrange;
                      ruleTitle = "ইযহারে মুতলাক্ব (ব্যতিক্রম)";
                    } else if (item.vowelCategory == "izhar") {
                      ruleColor = Colors.teal;
                      ruleTitle = "ইযহার (স্পষ্ট)";
                    } else if (item.vowelCategory == "idgham") {
                      ruleColor = Colors.amber.shade800;
                      ruleTitle = item.tajweedTag == "idgham_no_ghunnah"
                          ? "ইদগাম বেলাগুন্নাহ"
                          : "ইদগাম বাগুন্নাহ";
                    } else if (item.vowelCategory == "iqlab") {
                      ruleColor = Colors.indigo;
                      ruleTitle = "ইক্বলাব (মীমে রূপান্তর)";
                    } else {
                      ruleColor = Colors.purple;
                      ruleTitle = "ইখফা (গোপন গুন্নাহ)";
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
                                            fontSize: 30,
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
