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

class TashdidLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const TashdidLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<TashdidLessonView> createState() => _TashdidLessonViewState();
}

class _TashdidLessonViewState extends State<TashdidLessonView> {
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

    final bool hasWajib =
        baseItems.any((i) => i.vowelCategory == "wajib_ghunnah");
    final bool hasNormal =
        baseItems.any((i) => i.vowelCategory == "normal_tashdid");
    final bool hasShamsiyyah =
        baseItems.any((i) => i.vowelCategory == "shamsiyyah_rule");
    final bool hasLamAllah = baseItems.any((i) =>
        i.vowelCategory == "lam_allah_pur" ||
        i.vowelCategory == "lam_allah_bareeq");

    var items = baseItems;
    if (_selectedCategory == "wajib_ghunnah") {
      items =
          baseItems.where((i) => i.vowelCategory == "wajib_ghunnah").toList();
    } else if (_selectedCategory == "normal_tashdid") {
      items =
          baseItems.where((i) => i.vowelCategory == "normal_tashdid").toList();
    } else if (_selectedCategory == "shamsiyyah_rule") {
      items = baseItems
          .where((i) => i.vowelCategory == "shamsiyyah_rule")
          .toList();
    } else if (_selectedCategory == "lam_allah") {
      items = baseItems
          .where((i) =>
              i.vowelCategory == "lam_allah_pur" ||
              i.vowelCategory == "lam_allah_bareeq")
          .toList();
    }

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 4 : (width > 600 ? 3 : 2);

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              FilterChip(
                label: Text("সকল তাশদীদ (${baseItems.length})"),
                selected: _selectedCategory == "all",
                onSelected: (_) => setState(() => _selectedCategory = "all"),
              ),
              if (hasWajib) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(Icons.hearing_rounded, size: 16),
                  label: const Text("ওয়াজিব গুন্নাহ (نّ, مّ)"),
                  selected: _selectedCategory == "wajib_ghunnah",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "wajib_ghunnah"),
                ),
              ],
              if (hasNormal) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(Icons.flash_on_rounded, size: 16),
                  label: const Text("সাধারণ তাশদীদ"),
                  selected: _selectedCategory == "normal_tashdid",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "normal_tashdid"),
                ),
              ],
              if (hasShamsiyyah) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(Icons.link_rounded, size: 16),
                  label: const Text("শামসিয়্যাহ / সাকিন বাদ"),
                  selected: _selectedCategory == "shamsiyyah_rule",
                  onSelected: (_) =>
                      setState(() => _selectedCategory = "shamsiyyah_rule"),
                ),
              ],
              if (hasLamAllah) ...[
                const Gap(8),
                FilterChip(
                  avatar: const Icon(Icons.auto_stories_rounded, size: 16),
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
                      final isWajibGhunnah =
                          item.vowelCategory == "wajib_ghunnah";
                      final isLamPur = item.vowelCategory == "lam_allah_pur";
                      final isLamBareeq =
                          item.vowelCategory == "lam_allah_bareeq";
                      final isShamsiyyah =
                          item.vowelCategory == "shamsiyyah_rule";

                      final String badgeText = isWajibGhunnah
                          ? "ওয়াজিব গুন্নাহ (১ আলিফ)"
                          : isLamPur
                              ? "আল্লাহর লাম (মোটা)"
                              : isLamBareeq
                                  ? "আল্লাহর লাম (চিকন)"
                                  : isShamsiyyah
                                      ? "শামসিয়্যাহ / সাকিন বাদ"
                                      : "২-ধাপের তাশদীদ";

                      return Card(
                        elevation: isPlaying ? 3 : 0.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isPlaying
                                ? primaryColor
                                : (isWajibGhunnah
                                    ? Colors.green.withValues(alpha: 0.4)
                                    : (isLamPur
                                        ? Colors.orange.withValues(alpha: 0.4)
                                        : (isShamsiyyah
                                            ? Colors.purple
                                                .withValues(alpha: 0.35)
                                            : theme.dividerColor
                                                .withValues(alpha: 0.15)))),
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
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isWajibGhunnah
                                            ? Colors.green
                                                .withValues(alpha: 0.15)
                                            : isLamPur
                                                ? Colors.orange
                                                    .withValues(alpha: 0.15)
                                                : isLamBareeq
                                                    ? Colors.blue
                                                        .withValues(alpha: 0.15)
                                                    : isShamsiyyah
                                                        ? Colors.purple
                                                            .withValues(
                                                                alpha: 0.12)
                                                        : theme.colorScheme
                                                            .surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        badgeText,
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: isWajibGhunnah
                                              ? Colors.green.shade800
                                              : isLamPur
                                                  ? Colors.orange.shade900
                                                  : isLamBareeq
                                                      ? Colors.blue.shade900
                                                      : isShamsiyyah
                                                          ? Colors
                                                              .purple.shade800
                                                          : theme.textTheme
                                                              .bodySmall?.color,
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
                                              fontSize: 32,
                                              height: 1.2,
                                              fontWeight: FontWeight.bold,
                                              color: isPlaying
                                                  ? primaryColor
                                                  : (isWajibGhunnah
                                                      ? Colors.green.shade800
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
