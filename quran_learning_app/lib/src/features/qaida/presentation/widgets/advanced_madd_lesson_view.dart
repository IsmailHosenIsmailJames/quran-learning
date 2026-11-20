import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/admin_audio_upload_sheet.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

class AdvancedMaddLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const AdvancedMaddLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<AdvancedMaddLessonView> createState() => _AdvancedMaddLessonViewState();
}

class _AdvancedMaddLessonViewState extends State<AdvancedMaddLessonView> {
  String _selectedCategory = "all";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final isIndopak = widget.state.scriptType == "indopak";

    var items = widget.lesson.items;
    if (widget.isStudioMode && widget.showMissingOnly) {
      items = items
          .where((i) => widget.state.manifest[i.itemId]?.url == null)
          .toList();
    }

    if (_selectedCategory == "1_alif") {
      items = items.where((i) => i.vowelCategory == "1_alif").toList();
    } else if (_selectedCategory == "3_alif") {
      items = items.where((i) => i.vowelCategory == "3_alif").toList();
    } else if (_selectedCategory == "4_alif") {
      items = items.where((i) => i.vowelCategory == "4_alif").toList();
    }

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 3 : (width > 600 ? 2 : 1);

    return Column(
      children: [
        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              FilterChip(
                label: const Text("সকল মাদ"),
                selected: _selectedCategory == "all",
                onSelected: (_) => setState(() => _selectedCategory = "all"),
              ),
              const Gap(8),
              FilterChip(
                avatar: const CircleAvatar(
                  radius: 7,
                  backgroundColor: Colors.teal,
                  child: Text(
                    "১",
                    style: TextStyle(fontSize: 8, color: Colors.white),
                  ),
                ),
                label: const Text("১ আলিফ (বদল/এওয়াজ)"),
                selected: _selectedCategory == "1_alif",
                onSelected: (_) => setState(() => _selectedCategory = "1_alif"),
              ),
              const Gap(8),
              FilterChip(
                avatar: const CircleAvatar(
                  radius: 7,
                  backgroundColor: Colors.indigo,
                  child: Text(
                    "৩",
                    style: TextStyle(fontSize: 8, color: Colors.white),
                  ),
                ),
                label: const Text("৩ আলিফ (মুনফাসিল/আরেযী)"),
                selected: _selectedCategory == "3_alif",
                onSelected: (_) => setState(() => _selectedCategory = "3_alif"),
              ),
              const Gap(8),
              FilterChip(
                avatar: const CircleAvatar(
                  radius: 7,
                  backgroundColor: Colors.deepOrange,
                  child: Text(
                    "৪",
                    style: TextStyle(fontSize: 8, color: Colors.white),
                  ),
                ),
                label: const Text("৪ আলিফ (মুত্তাসিল/লাযিম)"),
                selected: _selectedCategory == "4_alif",
                onSelected: (_) => setState(() => _selectedCategory = "4_alif"),
              ),
            ],
          ),
        ),

        // Grid/List of Madd Items
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    widget.showMissingOnly
                        ? "এই ফিল্টারে কোনো অডিও মিসিং নেই!"
                        : "কোনো মাদ আইটেম পাওয়া যায়নি",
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
                    final isPlaying = widget.state.activePlayingItemId == item.itemId &&
                        widget.state.isPlaying;
                    final hasAudio =
                        widget.state.manifest[item.itemId]?.url != null;
                    final isAudioMissing = !hasAudio;

                    final is4Alif = item.vowelCategory == "4_alif";
                    final is3Alif = item.vowelCategory == "3_alif";
                    final alifColor = is4Alif
                        ? Colors.deepOrange
                        : (is3Alif ? Colors.indigo : Colors.teal);

                    return Card(
                      elevation: isPlaying ? 3 : 0.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isPlaying
                              ? primaryColor
                              : alifColor.withValues(alpha: 0.3),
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
                              child: Row(
                                children: [
                                  // Left Duration Gauge
                                  Container(
                                    width: 44,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: alifColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: alifColor.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          is4Alif ? "৪" : (is3Alif ? "৩" : "১"),
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: alifColor,
                                          ),
                                        ),
                                        Text(
                                          "আলিফ",
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w600,
                                            color: alifColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Gap(14),

                                  // Center Info & Arabic
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        // Arabic Script
                                        Text(
                                          isIndopak
                                              ? item.arabicIndopak
                                              : item.arabicUthmani,
                                          textDirection: TextDirection.rtl,
                                          style: TextStyle(
                                            fontFamily: isIndopak
                                                ? "Noorehuda"
                                                : "UthmanicHafs",
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            color: isPlaying
                                                ? primaryColor
                                                : alifColor,
                                          ),
                                        ),
                                        const Gap(2),
                                        Text(
                                          item.transliterationBn,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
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
                                  ),
                                ],
                              ),
                            ),

                            // Studio Recording Icon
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
                                          : Colors.green.withValues(alpha: 0.15),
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
