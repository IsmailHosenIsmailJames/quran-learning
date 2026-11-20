import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:gap/gap.dart";

class QaidaPlaybackBar extends StatelessWidget {
  final bool isSequencePlaying;
  final double speed;
  final int repeatCount;
  final bool isFullyDownloaded;
  final bool isDownloading;
  final double downloadProgress;
  final VoidCallback onToggleAutoPlay;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<int> onRepeatCountChanged;
  final VoidCallback onDownloadTap;
  final VoidCallback onStartQuizTap;

  const QaidaPlaybackBar({
    super.key,
    required this.isSequencePlaying,
    required this.speed,
    required this.repeatCount,
    required this.isFullyDownloaded,
    required this.isDownloading,
    required this.downloadProgress,
    required this.onToggleAutoPlay,
    required this.onSpeedChanged,
    required this.onRepeatCountChanged,
    required this.onDownloadTap,
    required this.onStartQuizTap,
  });

  String _formatRepeatText(int count) {
    if (count == -1) return "∞";
    return "${count}x";
  }

  void _cycleSpeed() {
    if (speed <= 0.65) {
      onSpeedChanged(0.85);
    } else if (speed <= 0.85) {
      onSpeedChanged(1.0);
    } else if (speed <= 1.0) {
      onSpeedChanged(1.25);
    } else {
      onSpeedChanged(0.65);
    }
  }

  void _cycleRepeat() {
    if (repeatCount == 1) {
      onRepeatCountChanged(3);
    } else if (repeatCount == 3) {
      onRepeatCountChanged(5);
    } else if (repeatCount == 5) {
      onRepeatCountChanged(-1); // Infinite
    } else {
      onRepeatCountChanged(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E24) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Auto Play Button
            FilledButton.icon(
              onPressed: onToggleAutoPlay,
              style: FilledButton.styleFrom(
                backgroundColor: isSequencePlaying ? Colors.amber.shade800 : primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: Icon(
                isSequencePlaying
                    ? FluentIcons.pause_20_filled
                    : FluentIcons.play_20_filled,
                size: 18,
              ),
              label: Text(
                isSequencePlaying ? "থামান" : "অটো-প্লে",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
            ),

            const Gap(10),

            // Speed Selector Button
            OutlinedButton(
              onPressed: _cycleSpeed,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                "${speed}x",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: primaryColor,
                ),
              ),
            ),

            const Gap(8),

            // Repeat Loop Selector Button
            OutlinedButton(
              onPressed: _cycleRepeat,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FluentIcons.arrow_repeat_all_20_regular, size: 16, color: primaryColor),
                  const Gap(4),
                  Text(
                    _formatRepeatText(repeatCount),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Download Button
            if (isDownloading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    value: downloadProgress > 0 ? downloadProgress : null,
                    strokeWidth: 2.8,
                    color: primaryColor,
                  ),
                ),
              )
            else
              IconButton(
                onPressed: onDownloadTap,
                icon: Icon(
                  isFullyDownloaded
                      ? FluentIcons.arrow_download_24_filled
                      : FluentIcons.arrow_download_24_regular,
                  color: isFullyDownloaded ? Colors.green : theme.iconTheme.color,
                ),
                tooltip: isFullyDownloaded ? "অফলাইন ডাউনলোড সম্পন্ন" : "সম্পূর্ণ অধ্যায় ডাউনলোড করুন",
              ),

            const Gap(6),

            // Start Quiz Button
            IconButton.filledTonal(
              onPressed: onStartQuizTap,
              style: IconButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.quiz_rounded, size: 20),
              tooltip: "অনুশীলন কুইজ",
            ),
          ],
        ),
      ),
    );
  }
}
