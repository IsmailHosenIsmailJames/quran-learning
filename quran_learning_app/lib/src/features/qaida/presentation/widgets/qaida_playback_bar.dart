import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";

/// Sculpted Mushaf audio & study control dock at the bottom of a lesson.
class QaidaPlaybackBar extends StatelessWidget {
  final bool isSequencePlaying;
  final double speed;
  final int repeatCount;
  final bool isFullyDownloaded;
  final bool isDownloading;
  final double downloadProgress;
  final bool isTeacherMode;
  final bool isStudioMode;
  final VoidCallback onToggleAutoPlay;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<int> onRepeatCountChanged;
  final VoidCallback onDownloadTap;
  final VoidCallback onStartQuizTap;
  final VoidCallback? onToggleStudioTap;

  const QaidaPlaybackBar({
    super.key,
    required this.isSequencePlaying,
    required this.speed,
    required this.repeatCount,
    required this.isFullyDownloaded,
    required this.isDownloading,
    required this.downloadProgress,
    this.isTeacherMode = false,
    this.isStudioMode = false,
    required this.onToggleAutoPlay,
    required this.onSpeedChanged,
    required this.onRepeatCountChanged,
    required this.onDownloadTap,
    required this.onStartQuizTap,
    this.onToggleStudioTap,
  });

  String _formatSpeed(double s) {
    if (s == 0.75) return "০.৭৫x";
    if (s == 1.0) return "১.০x";
    if (s == 1.25) return "১.২৫x";
    return "${BanglaNumeralHelper.toBanglaDigits(s)}x";
  }

  String _formatRepeat(int count) {
    if (count == -1) return "∞";
    return "${BanglaNumeralHelper.toBanglaDigits(count)}x";
  }

  void _cycleSpeed() {
    if (speed < 0.9) {
      onSpeedChanged(1.0);
    } else if (speed < 1.15) {
      onSpeedChanged(1.25);
    } else {
      onSpeedChanged(0.75);
    }
  }

  void _cycleRepeat() {
    if (repeatCount == 1) {
      onRepeatCountChanged(3);
    } else if (repeatCount == 3) {
      onRepeatCountChanged(5);
    } else if (repeatCount == 5) {
      onRepeatCountChanged(-1);
    } else {
      onRepeatCountChanged(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: p.paper,
        border: Border(top: BorderSide(color: p.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            FilledButton.icon(
              onPressed: onToggleAutoPlay,
              style: FilledButton.styleFrom(
                backgroundColor: isSequencePlaying ? p.gold : p.emerald,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(
                isSequencePlaying
                    ? FluentIcons.pause_20_filled
                    : FluentIcons.play_20_filled,
                size: 17,
              ),
              label: Text(
                isSequencePlaying ? "থামান" : "ধারাবাহিক",
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            const Gap(8),
            _DockPillButton(
              label: _formatSpeed(speed),
              tooltip: "গতি পরিবর্তন",
              onTap: _cycleSpeed,
            ),
            const Gap(6),
            _DockPillButton(
              icon: FluentIcons.arrow_repeat_all_20_regular,
              label: _formatRepeat(repeatCount),
              tooltip: "পুনরাবৃত্তি",
              onTap: _cycleRepeat,
            ),
            const Spacer(),
            if (isDownloading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    value: downloadProgress > 0 ? downloadProgress : null,
                    strokeWidth: 2.5,
                    color: p.emerald,
                  ),
                ),
              )
            else
              IconButton(
                onPressed: onDownloadTap,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isFullyDownloaded
                      ? FluentIcons.checkmark_circle_24_filled
                      : FluentIcons.arrow_download_24_regular,
                  color: isFullyDownloaded ? p.success : p.mutedInk,
                ),
                tooltip: isFullyDownloaded
                    ? "অফলাইন অডিও প্রস্তুত"
                    : "অধ্যায়ের অডিও ডাউনলোড",
              ),
            const Gap(4),
            if (isTeacherMode && onToggleStudioTap != null) ...[
              IconButton(
                onPressed: onToggleStudioTap,
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  backgroundColor: isStudioMode ? p.goldSoft : p.recessed,
                ),
                icon: Icon(
                  isStudioMode
                      ? FluentIcons.mic_sparkle_24_filled
                      : FluentIcons.mic_24_regular,
                  color: isStudioMode ? p.gold : p.ink,
                  size: 20,
                ),
                tooltip: isStudioMode ? "স্টুডিও বন্ধ করুন" : "অডিও রেকর্ড মোড",
              ),
              const Gap(4),
            ],
            OutlinedButton.icon(
              onPressed: onStartQuizTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: p.emerald,
                side: BorderSide(color: p.emerald.withValues(alpha: 0.4)),
                backgroundColor: p.emeraldSoft.withValues(alpha: 0.6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(FluentIcons.quiz_new_20_regular, size: 17),
              label: const Text(
                "কুইজ",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockPillButton extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  const _DockPillButton({
    this.icon,
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: p.recessed,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: p.emerald),
                const Gap(4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
