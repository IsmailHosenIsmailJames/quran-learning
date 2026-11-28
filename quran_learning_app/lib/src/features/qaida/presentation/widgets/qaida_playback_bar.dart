import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";

/// Sculpted, overflow-free bottom audio & quiz dock (strictly 4 controls).
class QaidaPlaybackBar extends StatelessWidget {
  final bool isSequencePlaying;
  final double speed;
  final int repeatCount;
  final VoidCallback onToggleAutoPlay;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<int> onRepeatCountChanged;
  final VoidCallback onStartQuizTap;

  const QaidaPlaybackBar({
    super.key,
    required this.isSequencePlaying,
    required this.speed,
    required this.repeatCount,
    required this.onToggleAutoPlay,
    required this.onSpeedChanged,
    required this.onRepeatCountChanged,
    required this.onStartQuizTap,
  });

  String _formatSpeed(AppStrings l10n, double s) {
    if (s == 0.75) return "${l10n.digits('0.75')}x";
    if (s == 1.0) return "${l10n.digits('1.0')}x";
    if (s == 1.25) return "${l10n.digits('1.25')}x";
    return "${l10n.digits(s)}x";
  }

  String _formatRepeat(AppStrings l10n, int count) {
    if (count == -1) return "∞";
    return "${l10n.digits(count)}x";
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
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: p.paper,
        border: Border(top: BorderSide(color: p.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: ResponsiveCenter(
          maxWidth: 920,
          heightFactor: 1.0,
          child: Row(
            children: [
            Flexible(
              flex: 4,
              child: FilledButton.icon(
                onPressed: onToggleAutoPlay,
                style: FilledButton.styleFrom(
                  backgroundColor: isSequencePlaying ? p.gold : p.emerald,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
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
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    isSequencePlaying ? l10n.pause : l10n.continuousPlay,
                    maxLines: 1,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
            const Gap(8),
            _DockPillButton(
              label: _formatSpeed(l10n, speed),
              tooltip: l10n.changeSpeed,
              onTap: _cycleSpeed,
            ),
            const Gap(6),
            _DockPillButton(
              icon: FluentIcons.arrow_repeat_all_20_regular,
              label: _formatRepeat(l10n, repeatCount),
              tooltip: l10n.repeatTooltip,
              onTap: _cycleRepeat,
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: onStartQuizTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: p.emerald,
                side: BorderSide(color: p.emerald.withValues(alpha: 0.4)),
                backgroundColor: p.emeraldSoft.withValues(alpha: 0.6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(FluentIcons.quiz_new_20_regular, size: 17),
              label: Text(
                l10n.quiz,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ],
          ),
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
