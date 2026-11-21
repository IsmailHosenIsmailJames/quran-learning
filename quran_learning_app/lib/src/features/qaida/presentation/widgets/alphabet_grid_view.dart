import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/admin_audio_upload_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/makhraj_detail_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/qaida_item_tile.dart";
import "package:flutter/material.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

class AlphabetGridLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const AlphabetGridLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<AlphabetGridLessonView> createState() => _AlphabetGridLessonViewState();
}

class _AlphabetGridLessonViewState extends State<AlphabetGridLessonView> {
  String _activeFilter = "all"; // 'all', 'heavy', 'qalqalah'

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    final bool hasHeavy = widget.lesson.items
        .any((i) => isHeavyArabicLetter(i.arabicIndopak));
    final bool hasQalqalah = widget.lesson.items
        .any((i) => isQalqalahArabicLetter(i.arabicIndopak));

    // Filter items based on Studio Missing Filter + Pedagogical Filter
    var items = widget.lesson.items;

    if (widget.isStudioMode && widget.showMissingOnly) {
      items = items
          .where((i) => !widget.state.manifest.containsKey(i.itemId))
          .toList();
    }

    if (_activeFilter == "heavy" && hasHeavy) {
      items = items
          .where((i) => isHeavyArabicLetter(i.arabicIndopak))
          .toList();
    } else if (_activeFilter == "qalqalah" && hasQalqalah) {
      items = items
          .where((i) => isQalqalahArabicLetter(i.arabicIndopak))
          .toList();
    }

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900
        ? 7
        : (width > 600 ? 5 : widget.lesson.gridColumns);

    return Column(
      children: [
        // Pedagogical Filter Bar (সকল হরফ / মোটা হরফ / ক্বলক্বলাহ)
        if (hasHeavy || hasQalqalah)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: Text("সকল হরফ (${widget.lesson.items.length})"),
                    selected: _activeFilter == "all",
                    onSelected: (_) => setState(() => _activeFilter = "all"),
                    selectedColor: primaryColor.withValues(alpha: 0.2),
                  ),
                  if (hasHeavy) ...[
                    const Gap(8),
                    FilterChip(
                      label: const Text("মোটা হরফ ৭টি (خُصَّ ضَغْطٍ قِظْ)"),
                      selected: _activeFilter == "heavy",
                      onSelected: (_) =>
                          setState(() => _activeFilter = "heavy"),
                      selectedColor: Colors.deepOrange.withValues(alpha: 0.2),
                    ),
                  ],
                  if (hasQalqalah) ...[
                    const Gap(8),
                    FilterChip(
                      label: const Text("ক্বলক্বলাহ ৫টি (قُطْبُ جَدٍّ)"),
                      selected: _activeFilter == "qalqalah",
                      onSelected: (_) =>
                          setState(() => _activeFilter = "qalqalah"),
                      selectedColor: Colors.teal.withValues(alpha: 0.2),
                    ),
                  ],
                ],
              ),
            ),
          ),

        // Hint bar for long-press Makhraj
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(
                Icons.touch_app_outlined,
                size: 15,
                color: theme.hintColor,
              ),
              const Gap(6),
              Text(
                "উচ্চারণ শুনতে চাপুন • মাখরাজ ও রূপ দেখতে চেপে ধরে রাখুন",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        // Grid of Tiles (RTL)
        Expanded(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.82,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final bool isActive =
                    widget.state.activePlayingItemId == item.itemId;
                final bool isCompleted = widget.state.progress?.completedItemIds
                        .contains(item.itemId) ??
                    false;
                final bool hasAudio =
                    widget.state.manifest[item.itemId]?.url != null;

                return QaidaItemTile(
                  item: item,
                  scriptType: widget.state.scriptType,
                  showTransliteration: widget.state.showTransliteration,
                  showTajweedColors: widget.state.showTajweedColors,
                  isActive: isActive,
                  isCompleted: isCompleted,
                  hasAudio: hasAudio,
                  isAdminMode: widget.isStudioMode,
                  onTap: () => widget.cubit.playItem(item),
                  onLongPress: () {
                    MakhrajDetailSheet.show(
                      context: context,
                      item: item,
                      scriptType: widget.state.scriptType,
                      onPlayAudio: () => widget.cubit.playItem(item),
                      lesson: widget.lesson,
                      trackId: widget.lesson.trackId,
                    );
                  },
                  onAdminUploadTap: () {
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
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
