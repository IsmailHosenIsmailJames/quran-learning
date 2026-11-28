import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";
import "package:quran_learning/src/core/l10n/region_language_detector.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";

/// First-launch language picker dialog.
/// Pre-selects Bangla ("bn") when detected in Bangladesh, otherwise English ("en").
class LanguageSelectionDialog extends StatefulWidget {
  final String? initialLanguageCode;

  const LanguageSelectionDialog({
    super.key,
    this.initialLanguageCode,
  });

  static Future<void> show(
    BuildContext context, {
    String? initialLanguageCode,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => LanguageSelectionDialog(
        initialLanguageCode: initialLanguageCode,
      ),
    );
  }

  @override
  State<LanguageSelectionDialog> createState() =>
      _LanguageSelectionDialogState();
}

class _LanguageSelectionDialogState extends State<LanguageSelectionDialog> {
  late String _selected;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    String? initial = widget.initialLanguageCode;
    if (initial == null) {
      try {
        initial = context.read<AppPreferencesCubit>().state.languageCode;
      } catch (_) {}
    }
    initial ??= RegionLanguageDetector.detectDefaultLanguageCode();
    _selected = initial == "bn" ? "bn" : "en";
  }

  Future<void> _confirm() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    await context
        .read<AppPreferencesCubit>()
        .setLanguage(_selected, markSelected: true);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isBn = _selected == "bn";

    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: p.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: p.border),
        ),
        contentPadding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: p.emeraldSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      FluentIcons.globe_24_filled,
                      color: p.emerald,
                      size: 24,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isBn ? "আপনার ভাষা নির্বাচন করুন" : "Choose Your Language",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          isBn
                              ? "যেকোনো সময় সেটিংস থেকে পরিবর্তন করতে পারবেন"
                              : "You can change this anytime in Settings",
                          style: TextStyle(
                            fontSize: 12,
                            color: p.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Gap(18),
              _LanguageOptionTile(
                title: "English",
                subtitle: "Noorani & Nadiatul Qaida in English",
                badge: "EN",
                isSelected: _selected == "en",
                onTap: () => setState(() => _selected = "en"),
              ),
              const Gap(10),
              _LanguageOptionTile(
                title: "বাংলা",
                subtitle: "সহজ কুরআন শিক্ষা (নূরানী ও নাদিয়াতুল কায়দা)",
                badge: "বাং",
                isSelected: _selected == "bn",
                onTap: () => setState(() => _selected = "bn"),
              ),
              const Gap(18),
              FilledButton(
                onPressed: _submitting ? null : _confirm,
                child: Text(isBn ? "শুরু করুন" : "Continue"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOptionTile({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MushafCard(
      onTap: onTap,
      isActive: isSelected,
      accentColor: p.emerald,
      backgroundColor: isSelected ? p.emeraldSoft : p.recessed.withValues(alpha: 0.45),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? p.emerald : p.paper,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? p.emerald : p.border,
              ),
            ),
            child: Text(
              badge,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: isSelected ? p.paper : p.ink,
              ),
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: p.ink,
                  ),
                ),
                const Gap(2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: p.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isSelected
                ? FluentIcons.checkmark_circle_24_filled
                : FluentIcons.circle_24_regular,
            color: isSelected ? p.emerald : p.mutedInk,
          ),
        ],
      ),
    );
  }
}
