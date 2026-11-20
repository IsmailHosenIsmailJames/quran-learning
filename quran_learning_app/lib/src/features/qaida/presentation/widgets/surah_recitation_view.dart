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

class SurahRecitationLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const SurahRecitationLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<SurahRecitationLessonView> createState() =>
      _SurahRecitationLessonViewState();
}

class _SurahRecitationLessonViewState extends State<SurahRecitationLessonView> {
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

    if (_selectedCategory == "salah_dua") {
      items = items.where((i) => i.vowelCategory == "salah_dua").toList();
    } else if (_selectedCategory == "fatihah") {
      items = items.where((i) => i.vowelCategory == "fatihah").toList();
    } else if (_selectedCategory == "ikhlas") {
      items = items.where((i) => i.vowelCategory == "ikhlas").toList();
    } else if (_selectedCategory == "falaq") {
      items = items.where((i) => i.vowelCategory == "falaq").toList();
    } else if (_selectedCategory == "naas") {
      items = items.where((i) => i.vowelCategory == "naas").toList();
    }

    return Column(
      children: [
        // Category Filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              FilterChip(
                label: const Text("সকল আমল"),
                selected: _selectedCategory == "all",
                onSelected: (_) => setState(() => _selectedCategory = "all"),
              ),
              const Gap(8),
              FilterChip(
                label: const Text("সালাতের দু'আ"),
                selected: _selectedCategory == "salah_dua",
                onSelected: (_) =>
                    setState(() => _selectedCategory = "salah_dua"),
              ),
              const Gap(8),
              FilterChip(
                label: const Text("সূরা আল-ফাতিহা"),
                selected: _selectedCategory == "fatihah",
                onSelected: (_) =>
                    setState(() => _selectedCategory = "fatihah"),
              ),
              const Gap(8),
              FilterChip(
                label: const Text("সূরা আল-ইখলাস"),
                selected: _selectedCategory == "ikhlas",
                onSelected: (_) =>
                    setState(() => _selectedCategory = "ikhlas"),
              ),
              const Gap(8),
              FilterChip(
                label: const Text("সূরা আল-ফালাক্ব"),
                selected: _selectedCategory == "falaq",
                onSelected: (_) => setState(() => _selectedCategory = "falaq"),
              ),
              const Gap(8),
              FilterChip(
                label: const Text("সূরা আন-নাস"),
                selected: _selectedCategory == "naas",
                onSelected: (_) => setState(() => _selectedCategory = "naas"),
              ),
            ],
          ),
        ),

        // Single Column Vertical List of Ayahs
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    widget.showMissingOnly
                        ? "এই ফিল্টারে কোনো অডিও মিসিং নেই!"
                        : "কোনো আয়াত পাওয়া যায়নি",
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (context, _) => const Gap(10),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isPlaying = widget.state.activePlayingItemId == item.itemId &&
                        widget.state.isPlaying;
                    final hasAudio =
                        widget.state.manifest[item.itemId]?.url != null;
                    final isAudioMissing = !hasAudio;

                    return Card(
                      elevation: isPlaying ? 3 : 0.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isPlaying
                              ? primaryColor
                              : theme.dividerColor.withValues(alpha: 0.15),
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
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Top Bar: Order & Studio Button
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor:
                                        primaryColor.withValues(alpha: 0.12),
                                    child: Text(
                                      "${index + 1}",
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ),
                                  if (isPlaying)
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.volume_up_rounded,
                                          size: 16,
                                          color: primaryColor,
                                        ),
                                        const Gap(4),
                                        Text(
                                          "তিলাওয়াত চলছে...",
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (widget.isStudioMode)
                                    InkWell(
                                      onTap: () =>
                                          _openAdminUploadSheet(context, item),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isAudioMissing
                                              ? Colors.red
                                                  .withValues(alpha: 0.15)
                                              : Colors.green
                                                  .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              isAudioMissing
                                                  ? FluentIcons
                                                      .mic_sparkle_20_regular
                                                  : FluentIcons
                                                      .checkmark_16_filled,
                                              size: 14,
                                              color: isAudioMissing
                                                  ? Colors.red
                                                  : Colors.green,
                                            ),
                                            const Gap(4),
                                            Text(
                                              isAudioMissing
                                                  ? "ভয়েস নেই"
                                                  : "রেকর্ড সম্পন্ন",
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: isAudioMissing
                                                    ? Colors.red
                                                    : Colors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const Gap(8),

                              // Large Arabic Ayah Script
                              Text(
                                isIndopak
                                    ? item.arabicIndopak
                                    : item.arabicUthmani,
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontFamily: isIndopak
                                      ? "Noorehuda"
                                      : "UthmanicHafs",
                                  fontSize: 26,
                                  height: 1.6,
                                  fontWeight: FontWeight.bold,
                                  color: isPlaying
                                      ? primaryColor
                                      : theme.textTheme.titleLarge?.color,
                                ),
                              ),
                              const Gap(8),

                              // Pronunciation
                              Text(
                                item.transliterationBn,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                  height: 1.3,
                                ),
                              ),

                              // Tajweed Guidance Hint
                              if (item.hintBn != null) ...[
                                const Gap(4),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      FluentIcons.lightbulb_16_regular,
                                      size: 14,
                                      color: Colors.amber.shade800,
                                    ),
                                    const Gap(6),
                                    Expanded(
                                      child: Text(
                                        item.hintBn!,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          fontSize: 11,
                                          color: theme
                                              .textTheme.bodySmall?.color
                                              ?.withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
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
