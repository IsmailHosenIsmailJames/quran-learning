import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_reciter.dart";

/// Dialog prompting a signed-in Qari/Teacher to confirm or type their full name
/// (plus optional qualification, country, and bio), using stateless
/// [TextFormField] `initialValue` + `onChanged` callbacks to avoid
/// `TextEditingController`-after-dispose exceptions on dialog close.
class TeacherProfileSetupDialog {
  static Future<QaidaReciter?> show(
    BuildContext context, {
    required String email,
    required String initialName,
    String? initialQualification,
    String? initialCountry,
    String? initialBio,
    bool isPostSignInPrompt = true,
  }) async {
    final l10n = context.l10n;
    final p = context.palette;
    final formKey = GlobalKey<FormState>();

    String nameInput = initialName.trim();
    String qualInput = (initialQualification ?? "").trim();
    String countryInput = (initialCountry ?? "").trim();
    String bioInput = (initialBio ?? "").trim();
    bool isSaving = false;
    String? errorMessage;

    final savedReciter = await showDialog<QaidaReciter>(
      context: context,
      barrierDismissible: !isPostSignInPrompt,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Row(
            children: [
              Icon(
                FluentIcons.person_edit_24_filled,
                color: p.emerald,
                size: 22,
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  isPostSignInPrompt
                      ? l10n.completeQariProfileTitle
                      : l10n.editProfileBtn,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (email.trim().isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: p.emeraldSoft.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: p.emerald.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            FluentIcons.mail_20_regular,
                            size: 16,
                            color: p.emerald,
                          ),
                          const Gap(8),
                          Expanded(
                            child: Text(
                              email.trim(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p.emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Gap(10),
                  ],
                  if (isPostSignInPrompt) ...[
                    Text(
                      l10n.completeQariProfileDesc,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: p.mutedInk,
                      ),
                    ),
                    const Gap(12),
                  ],
                  TextFormField(
                    initialValue: nameInput,
                    autofocus: isPostSignInPrompt,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (v) => nameInput = v,
                    validator: (v) {
                      if (v == null || v.trim().length < 2) {
                        return l10n.fullQariNameValidation;
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: l10n.fullQariNameLabel,
                      hintText: l10n.fullQariNameHint,
                    ),
                  ),
                  const Gap(10),
                  TextFormField(
                    initialValue: qualInput,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (v) => qualInput = v,
                    decoration: InputDecoration(
                      labelText: l10n.qualificationLabel,
                    ),
                  ),
                  const Gap(10),
                  TextFormField(
                    initialValue: countryInput,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (v) => countryInput = v,
                    decoration: InputDecoration(
                      labelText: l10n.countryLabel,
                    ),
                  ),
                  const Gap(10),
                  TextFormField(
                    initialValue: bioInput,
                    maxLines: 2,
                    onChanged: (v) => bioInput = v,
                    decoration: InputDecoration(
                      labelText: l10n.bioLabel,
                    ),
                  ),
                  if (errorMessage != null) ...[
                    const Gap(10),
                    Text(
                      errorMessage!,
                      style: TextStyle(
                        fontSize: 12,
                        color: p.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (isPostSignInPrompt && email.trim().isNotEmpty) {
                        await getIt<QaidaProgressHiveDataSource>()
                            .markTeacherNameConfirmed(email);
                      }
                      if (ctx.mounted) {
                        Navigator.of(ctx).pop(null);
                      }
                    },
              child: Text(
                isPostSignInPrompt ? l10n.keepCurrentNameBtn : l10n.cancel,
              ),
            ),
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final cleanName = nameInput.trim();
                      final hiveDs = getIt<QaidaProgressHiveDataSource>();
                      final token =
                          getIt<QaidaHostBridge>().cloudSessionToken?.trim();
                      if (token == null || token.isEmpty) {
                        await hiveDs.setActiveTeacherName(cleanName);
                        if (email.trim().isNotEmpty) {
                          await hiveDs.markTeacherNameConfirmed(email);
                        }
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop(null);
                        }
                        return;
                      }

                      setS(() {
                        isSaving = true;
                        errorMessage = null;
                      });
                      try {
                        final updated =
                            await getIt<QaidaManifestRemoteDataSource>()
                                .updateTeacherProfile(
                          token: token,
                          name: cleanName,
                          nameEn: cleanName,
                          qualification: qualInput.trim(),
                          country: countryInput.trim(),
                          bio: bioInput.trim(),
                        );
                        await hiveDs.setActiveTeacherName(updated.name);
                        if (email.trim().isNotEmpty) {
                          await hiveDs.markTeacherNameConfirmed(email);
                        }
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop(updated);
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          setS(() {
                            isSaving = false;
                            errorMessage =
                                e.toString().replaceFirst("Exception: ", "");
                          });
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      isPostSignInPrompt
                          ? l10n.saveFullNameBtn
                          : l10n.saveBtn,
                    ),
            ),
          ],
        ),
      ),
    );

    if (savedReciter != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.qariProfileSavedMsg)),
      );
    }
    return savedReciter;
  }
}
