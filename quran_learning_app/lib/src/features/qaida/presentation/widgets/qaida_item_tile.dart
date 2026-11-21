import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

class QaidaItemTile extends StatelessWidget {
  final QaidaItem item;
  final String scriptType;
  final bool showTransliteration;
  final bool showTajweedColors;
  final bool isActive;
  final bool isCompleted;
  final bool hasAudio;
  final bool isAdminMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback? onAdminUploadTap;

  const QaidaItemTile({
    super.key,
    required this.item,
    required this.scriptType,
    required this.showTransliteration,
    required this.showTajweedColors,
    required this.isActive,
    required this.isCompleted,
    required this.hasAudio,
    this.isAdminMode = false,
    required this.onTap,
    required this.onLongPress,
    this.onAdminUploadTap,
  });

  Color _getTajweedColor(BuildContext context) {
    if (!showTajweedColors) return Theme.of(context).colorScheme.onSurface;
    switch (item.tajweedTag.toLowerCase()) {
      case "qalqalah":
        return Colors.teal;
      case "istila":
      case "heavy":
        return Colors.deepOrangeAccent;
      case "ghunnah":
        return Colors.green;
      case "madd":
        return Colors.purpleAccent;
      default:
        return Theme.of(context).colorScheme.onSurface;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    final String arabicText = qaidaArabicText(item, scriptType);
    final String fontFamily = qaidaArabicFontFamily(scriptType);

    // Card background styling
    final cardBg = isActive
        ? primaryColor.withValues(alpha: isDark ? 0.25 : 0.15)
        : isCompleted
            ? (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.03))
            : theme.cardColor;

    final borderColor = isActive
        ? primaryColor
        : isCompleted
            ? primaryColor.withValues(alpha: 0.35)
            : theme.dividerColor.withValues(alpha: isDark ? 0.15 : 0.2);

    return InkWell(
      onTap: () {
        if (isAdminMode && onAdminUploadTap != null) {
          onAdminUploadTap!();
          return;
        }
        if (!hasAudio && !isAdminMode) {
          Fluttertoast.showToast(
            msg: "অডিও শীঘ্রই যুক্ত হচ্ছে (Audio coming soon)",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
        onTap();
      },
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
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
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Completed checkmark indicator (top-right in LTR or top-left in RTL)
            if (isCompleted && !isActive)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: primaryColor,
                  ),
                ),
              ),

            // Sound playing wave icon indicator
            if (isActive)
              Positioned(
                top: 6,
                left: 6,
                child: Icon(
                  FluentIcons.speaker_2_24_filled,
                  size: 16,
                  color: primaryColor,
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(begin: 0.85, end: 1.15, duration: 400.ms),
              ),


            // Admin Status Badge (for Phase 4 Studio)
            if (isAdminMode)
              Positioned(
                top: 6,
                left: 6,
                child: GestureDetector(
                  onTap: onAdminUploadTap,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: hasAudio ? Colors.green : Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      hasAudio ? Icons.check : Icons.mic_rounded,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            // Custom Item Badge Indicator
            if (item.isCustom)
              Positioned(
                bottom: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.4),
                      width: 0.8,
                    ),
                  ),
                  child: const Text(
                    "কাস্টম",
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                ),
              ),

            // Card Content: Arabic Glyphs & Transliteration
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          arabicText,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 38,
                            height: scriptType == "indopak" ? 1.3 : 1.15,
                            color: _getTajweedColor(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (showTransliteration) ...[
                    const Gap(4),
                    Text(
                      item.transliterationBn.isNotEmpty
                          ? item.transliterationBn
                          : item.transliterationEn,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.textTheme.bodyMedium?.color
                            ?.withValues(alpha: 0.75),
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
