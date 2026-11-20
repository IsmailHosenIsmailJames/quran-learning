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

class WaqfSimulatorLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const WaqfSimulatorLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<WaqfSimulatorLessonView> createState() =>
      _WaqfSimulatorLessonViewState();
}

class _WaqfSimulatorLessonViewState extends State<WaqfSimulatorLessonView> {
  String _selectedCategory = "all";
  bool _isWaqfMode = true; // true = Waqf (stopped), false = Wasl (connected)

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

    if (_selectedCategory == "sukoon_transform") {
      items =
          items.where((i) => i.vowelCategory == "sukoon_transform").toList();
    } else if (_selectedCategory == "taa_to_haa") {
      items = items.where((i) => i.vowelCategory == "taa_to_haa").toList();
    } else if (_selectedCategory == "two_fathah_stretch") {
      items = items
          .where((i) => i.vowelCategory == "two_fathah_stretch")
          .toList();
    } else if (_selectedCategory == "symbol") {
      items = items.where((i) => i.vowelCategory == "symbol").toList();
    }

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 3 : (width > 600 ? 2 : 1);

    return Column(
      children: [
        // Wasl vs Waqf Toggle Bar
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _isWaqfMode = false),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: !_isWaqfMode
                          ? theme.colorScheme.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: !_isWaqfMode
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                              )
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        "ওয়াসল (মিলিয়ে পড়ার রূপ)",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: !_isWaqfMode
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: !_isWaqfMode ? primaryColor : null,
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
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _isWaqfMode
                          ? theme.colorScheme.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: _isWaqfMode
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                              )
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        "ওয়াকফ (থেমে পড়ার রূপ 🛑)",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: _isWaqfMode
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: _isWaqfMode ? Colors.red.shade700 : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              FilterChip(
                label: const Text("সকল"),
                selected: _selectedCategory == "all",
                onSelected: (_) => setState(() => _selectedCategory = "all"),
              ),
              const Gap(8),
              FilterChip(
                label: const Text("সুকুন রূপান্তর"),
                selected: _selectedCategory == "sukoon_transform",
                onSelected: (_) =>
                    setState(() => _selectedCategory = "sukoon_transform"),
              ),
              const Gap(8),
              FilterChip(
                label: const Text("গোল-তা ‘হ্’ সাকিন"),
                selected: _selectedCategory == "taa_to_haa",
                onSelected: (_) =>
                    setState(() => _selectedCategory = "taa_to_haa"),
              ),
              const Gap(8),
              FilterChip(
                label: const Text("দুই যবর ১-আলিফ"),
                selected: _selectedCategory == "two_fathah_stretch",
                onSelected: (_) =>
                    setState(() => _selectedCategory = "two_fathah_stretch"),
              ),
              const Gap(8),
              FilterChip(
                label: const Text("কুরআনী সংকেত"),
                selected: _selectedCategory == "symbol",
                onSelected: (_) => setState(() => _selectedCategory = "symbol"),
              ),
            ],
          ),
        ),

        // Grid of Waqf Items
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    widget.showMissingOnly
                        ? "এই ফিল্টারে কোনো অডিও মিসিং নেই!"
                        : "কোনো আইটেম পাওয়া যায়নি",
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

                    final hasTransform = item.breakdownComponents != null &&
                        item.breakdownComponents!.length >= 2;
                    final displayText = hasTransform
                        ? (_isWaqfMode
                            ? item.breakdownComponents![1]
                            : item.breakdownComponents![0])
                        : (isIndopak
                            ? item.arabicIndopak
                            : item.arabicUthmani);

                    return Card(
                      elevation: isPlaying ? 3 : 0.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isPlaying
                              ? primaryColor
                              : (_isWaqfMode
                                  ? Colors.red.withValues(alpha: 0.3)
                                  : Colors.teal.withValues(alpha: 0.3)),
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
                                  // Top Tag
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _isWaqfMode
                                              ? Colors.red
                                                  .withValues(alpha: 0.12)
                                              : Colors.teal
                                                  .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          _isWaqfMode
                                              ? "ওয়াকফ মোড 🛑"
                                              : "ওয়াসল মোড 🔗",
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                            color: _isWaqfMode
                                                ? Colors.red.shade800
                                                : Colors.teal.shade800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Center Arabic Script
                                  Center(
                                    child: Text(
                                      displayText,
                                      textDirection: TextDirection.rtl,
                                      style: TextStyle(
                                        fontFamily: isIndopak
                                            ? "Noorehuda"
                                            : "UthmanicHafs",
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                        color: isPlaying
                                            ? primaryColor
                                            : (_isWaqfMode
                                                ? Colors.red.shade900
                                                : theme.textTheme.titleLarge
                                                    ?.color),
                                      ),
                                    ),
                                  ),

                                  // Pronunciation and Rule
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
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
