import "package:flutter/material.dart";
import "package:gap/gap.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/check_qaida_admin_usecase.dart";

/// A dedicated bottom sheet allowing Qaris, teachers, and admins to log in,
/// switch active reciter profiles, or toggle between Teacher and Student modes.
class QariAuthSheet extends StatefulWidget {
  const QariAuthSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const QariAuthSheet(),
    );
  }

  @override
  State<QariAuthSheet> createState() => _QariAuthSheetState();
}

class _QariAuthSheetState extends State<QariAuthSheet> {
  final TextEditingController _emailController = TextEditingController();
  final QaidaHostBridge _hostBridge = getIt<QaidaHostBridge>();
  final CheckQaidaAdminUseCase _checkAdminUseCase =
      getIt<CheckQaidaAdminUseCase>();

  bool _isChecking = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    final current = _hostBridge.currentUserEmail;
    if (current != null && current.isNotEmpty) {
      _emailController.text = current;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _activateEmail(String email) async {
    setState(() {
      _isChecking = true;
      _statusMessage = null;
    });

    try {
      await _hostBridge.setActiveQariEmail(email.trim());
      final isAdmin = await _checkAdminUseCase();

      if (mounted) {
        setState(() {
          _isChecking = false;
          _isError = !isAdmin;
          _statusMessage = isAdmin
              ? "ক্বারী হিসেবে সফলভাবে সক্রিয় হয়েছে: $email"
              : "সতর্কতা: এই ইমেইলটি ক্লাউড ডাটাবেজে তালিকাভুক্ত নয়, তবে স্থানীয়ভাবে সক্রিয় করা হয়েছে।";
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isAdmin
                  ? "ক্বারী প্রোফাইল সক্রিয়: $email"
                  : "প্রোফাইল সংরক্ষিত হয়েছে",
            ),
            backgroundColor: isAdmin ? Colors.teal : Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );

        await Future.delayed(const Duration(milliseconds: 600));
        if (mounted) Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isChecking = false;
          _isError = true;
          _statusMessage = "ত্রুটি: $e";
        });
      }
    }
  }

  Future<void> _switchToStudentMode() async {
    setState(() {
      _isChecking = true;
    });
    await _hostBridge.setActiveQariEmail("");
    if (mounted) {
      setState(() {
        _isChecking = false;
        _isError = false;
        _statusMessage = "সাধারণ শিক্ষার্থী মোড সক্রিয় হয়েছে";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("শিক্ষার্থী মোড সক্রিয় হয়েছে"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final currentEmail = _hostBridge.currentUserEmail;
    final isQariActive = currentEmail != null && currentEmail.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: theme.dividerColor.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const Gap(16),

            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isQariActive
                        ? Colors.teal.withValues(alpha: 0.15)
                        : primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isQariActive
                        ? FluentIcons.mic_sparkle_24_filled
                        : FluentIcons.person_accounts_24_regular,
                    color: isQariActive ? Colors.teal : primaryColor,
                    size: 24,
                  ),
                ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ক্বারী ও শিক্ষক প্রোফাইল",
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Qari Content Authoring & Studio Access",
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(FluentIcons.dismiss_20_regular),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const Gap(18),

            // Current Status Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isQariActive
                    ? Colors.teal.withValues(alpha: isDark ? 0.2 : 0.08)
                    : Colors.amber.withValues(alpha: isDark ? 0.2 : 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isQariActive
                      ? Colors.teal.withValues(alpha: 0.4)
                      : Colors.amber.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isQariActive
                        ? FluentIcons.checkmark_circle_24_filled
                        : FluentIcons.info_24_regular,
                    color: isQariActive ? Colors.teal : Colors.amber,
                    size: 24,
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isQariActive
                              ? "ক্বারী / শিক্ষক মোড সক্রিয়"
                              : "শিক্ষার্থী মোড (Student View)",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isQariActive ? Colors.teal : Colors.amber,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          isQariActive
                              ? "বর্তমান ক্বারী: $currentEmail"
                              : "শব্দ যোগ ও অডিও আপলোড করতে নিচের অপশন থেকে ক্বারী হিসেবে লগইন করুন।",
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Gap(20),

            // Quick One-Tap Qari Profiles
            Text(
              "দ্রুত ক্বারী মোড চালু করুন (One-Tap Select)",
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Gap(10),

            _buildQuickProfileTile(
              context: context,
              title: "ইসমাইল হোসেন জেমস (প্রধান ক্বারী / অ্যাডমিন)",
              subtitle: "md.ismailhosenismailjames@gmail.com",
              email: "md.ismailhosenismailjames@gmail.com",
              badge: "Full Admin",
              color: Colors.teal,
              isSelected: currentEmail == "md.ismailhosenismailjames@gmail.com",
            ),
            const Gap(8),

            _buildQuickProfileTile(
              context: context,
              title: "উস্তাদ ক্বারী (নূরানী কারিকুলাম শিক্ষক)",
              subtitle: "default_qari (Cloud Verified)",
              email: "default_qari",
              badge: "Verified Qari",
              color: Colors.blue,
              isSelected: currentEmail == "default_qari",
            ),
            const Gap(8),

            _buildQuickProfileTile(
              context: context,
              title: "সাধারণ ক্বারী / শিক্ষক",
              subtitle: "anonymous_qari",
              email: "anonymous_qari",
              badge: "Teacher",
              color: Colors.indigo,
              isSelected: currentEmail == "anonymous_qari",
            ),
            const Gap(18),

            // Custom Email Sign-In
            Text(
              "অথবা কাস্টম ইমেইল দিয়ে যুক্ত হন",
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Gap(10),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: "আপনার ইমেইল ঠিকানা লিখুন...",
                prefixIcon: const Icon(FluentIcons.mail_20_regular),
                suffixIcon: IconButton(
                  icon: const Icon(FluentIcons.checkmark_circle_20_filled,
                      color: Colors.teal),
                  onPressed: () {
                    final text = _emailController.text.trim();
                    if (text.isNotEmpty) _activateEmail(text);
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              onSubmitted: (val) {
                if (val.trim().isNotEmpty) _activateEmail(val.trim());
              },
            ),
            const Gap(12),

            // Action Buttons
            FilledButton.icon(
              onPressed: _isChecking
                  ? null
                  : () {
                      final text = _emailController.text.trim();
                      if (text.isNotEmpty) {
                        _activateEmail(text);
                      } else {
                        _activateEmail("md.ismailhosenismailjames@gmail.com");
                      }
                    },
              icon: _isChecking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(FluentIcons.person_available_24_regular),
              label: Text(
                _emailController.text.trim().isNotEmpty
                    ? "ক্বারী হিসেবে সক্রিয় করুন"
                    : "প্রধান ক্বারী হিসেবে সরাসরি লগইন করুন",
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            if (isQariActive) ...[
              const Gap(10),
              OutlinedButton.icon(
                onPressed: _isChecking ? null : _switchToStudentMode,
                icon: const Icon(FluentIcons.sign_out_20_regular),
                label: const Text("শিক্ষার্থী মোডে ফিরে যান (লগআউট)"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],

            if (_statusMessage != null) ...[
              const Gap(14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isError
                      ? Colors.red.withValues(alpha: 0.1)
                      : Colors.teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _statusMessage!,
                  style: TextStyle(
                    color: _isError ? Colors.red : Colors.teal,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],

            const Gap(16),
            // Convenience info note
            Text(
              "নোট: ক্বারী মোড চালু থাকলে পাঠ তালিকার যেকোনো পাঠে 'শব্দ ও মাখরাজ যোগ' এবং 'অডিও স্টুডিও' বাটন দেখতে পাবেন এবং সরাসরি মাইক্রোফোনে রেকর্ড করে আপলোড করতে পারবেন।",
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickProfileTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String email,
    required String badge,
    required Color color,
    required bool isSelected,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () => _activateEmail(email),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: isDark ? 0.25 : 0.1)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : theme.dividerColor.withValues(alpha: 0.5),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? FluentIcons.checkmark_circle_20_filled
                  : FluentIcons.circle_20_regular,
              color: isSelected ? color : theme.hintColor,
              size: 20,
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Gap(2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(FluentIcons.chevron_right_16_regular, size: 16),
          ],
        ),
      ),
    );
  }
}
