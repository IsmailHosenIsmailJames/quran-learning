import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/admin_audio_upload_sheet.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

class VowelDrillLessonView extends StatefulWidget {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;

  const VowelDrillLessonView({
    super.key,
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
  });

  @override
  State<VowelDrillLessonView> createState() => _VowelDrillLessonViewState();
}

class _VowelDrillLessonViewState extends State<VowelDrillLessonView> {
  String _selectedVowel = "all"; // 'all', 'fathah', 'kasrah', 'dammah'

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    var items = widget.lesson.items;
    if (widget.isStudioMode && widget.showMissingOnly) {
      items = items
          .where((i) => !widget.state.manifest.containsKey(i.itemId))
          .toList();
    }

    final width = MediaQuery.of(context).size.width;
    final int columns = width > 900 ? 5 : (width > 600 ? 3 : 2);

    return Column(
      children: [
        // Golden Rule Reminder Banner
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  FluentIcons.timer_20_regular,
                  color: Colors.amber,
                  size: 20,
                ),
                const Gap(8),
                Expanded(
                  child: Text(
                    "হরকতের স্বর্ণালী নিয়ম: উচ্চারণ তাড়াতাড়ি করুন, কখনো টেনে পড়বেন না।",
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.amber.shade900,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Vowel Category Selector Tabs
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: Text("৩ হরকত মশক (${items.length})"),
                  selected: _selectedVowel == "all",
                  onSelected: (_) => setState(() => _selectedVowel = "all"),
                  selectedColor: primaryColor.withValues(alpha: 0.2),
                ),
                const Gap(8),
                FilterChip(
                  label: const Text("যবর (Fathah  َ )"),
                  selected: _selectedVowel == "fathah",
                  onSelected: (_) => setState(() => _selectedVowel = "fathah"),
                  selectedColor: Colors.green.withValues(alpha: 0.2),
                ),
                const Gap(8),
                FilterChip(
                  label: const Text("যের (Kasrah  ِ )"),
                  selected: _selectedVowel == "kasrah",
                  onSelected: (_) => setState(() => _selectedVowel = "kasrah"),
                  selectedColor: Colors.blue.withValues(alpha: 0.2),
                ),
                const Gap(8),
                FilterChip(
                  label: const Text("পেশ (Dammah  ُ )"),
                  selected: _selectedVowel == "dammah",
                  onSelected: (_) => setState(() => _selectedVowel = "dammah"),
                  selectedColor: Colors.purple.withValues(alpha: 0.2),
                ),
              ],
            ),
          ),
        ),

        // Vowel Cards Grid (RTL)
        Expanded(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.05,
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

                return _VowelCard(
                  item: item,
                  selectedVowel: _selectedVowel,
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
                        msg: "অডিও শীঘ্রই যুক্ত হচ্ছে",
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

class _VowelCard extends StatelessWidget {
  final QaidaItem item;
  final String selectedVowel;
  final String scriptType;
  final bool showTransliteration;
  final bool isActive;
  final bool isCompleted;
  final bool hasAudio;
  final bool isAdminMode;
  final VoidCallback onTap;
  final VoidCallback onAdminUploadTap;

  const _VowelCard({
    required this.item,
    required this.selectedVowel,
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

    final cardBg = isActive
        ? primaryColor.withValues(alpha: isDark ? 0.25 : 0.15)
        : isCompleted
            ? (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.03))
            : theme.cardColor;

    final borderColor = isActive
        ? primaryColor
        : (isCompleted
            ? primaryColor.withValues(alpha: 0.35)
            : theme.dividerColor.withValues(alpha: isDark ? 0.15 : 0.2));

    // Extract component vowels (fathah, kasrah, dammah)
    final components = item.breakdownComponents ?? [];

    String displayText = item.arabicIndopak;
    if (selectedVowel == "fathah" && components.isNotEmpty) {
      displayText = components[0];
    } else if (selectedVowel == "kasrah" && components.length > 1) {
      displayText = components[1];
    } else if (selectedVowel == "dammah" && components.length > 2) {
      displayText = components[2];
    }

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
                    color: primaryColor.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Studio Mic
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

            // Active Snap Indicator
            if (isActive)
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade800,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt, size: 10, color: Colors.white),
                      Text(
                        "ঝটপট",
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ).animate().scale(duration: 200.ms),
              ),

            // Main Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Arabic Text (Trio or Single)
                  Text(
                    displayText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: scriptType == "indopak"
                          ? "IndopakNastaleeq"
                          : "QPC_Hafs",
                      fontSize: selectedVowel == "all" ? 28 : 34,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),

                  // Transliteration
                  if (showTransliteration) ...[
                    const Gap(4),
                    Text(
                      item.transliterationBn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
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
