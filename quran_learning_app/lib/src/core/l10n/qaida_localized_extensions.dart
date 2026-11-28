import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/entities/sabak_entry.dart";

/// Localized field accessors for Qaida entities.
///
/// Strict language isolation rule:
/// - In English mode (`!l10n.isBangla`), `*En` getters NEVER fall back to `*Bn`.
/// - In Bangla mode (`l10n.isBangla`), `*Bn` getters prefer Bangla and fall back
///   to `*En` only if the Bangla field is empty.
extension QaidaTrackL10n on QaidaTrack {
  String localizedTitle(AppStrings l10n) => l10n.isBangla
      ? (titleBn.isNotEmpty ? titleBn : titleEn)
      : titleEn;

  String? localizedDescription(AppStrings l10n) => l10n.isBangla
      ? ((descriptionBn != null && descriptionBn!.isNotEmpty)
          ? descriptionBn
          : descriptionEn)
      : descriptionEn;
}

extension QaidaLessonL10n on QaidaLesson {
  String localizedTitle(AppStrings l10n) => l10n.isBangla
      ? (titleBn.isNotEmpty ? titleBn : titleEn)
      : titleEn;

  String? localizedSubtitle(AppStrings l10n) => l10n.isBangla
      ? ((subtitleBn != null && subtitleBn!.isNotEmpty)
          ? subtitleBn
          : subtitleEn)
      : subtitleEn;

  String? localizedRuleSummary(AppStrings l10n) => l10n.isBangla
      ? ((ruleSummaryBn != null && ruleSummaryBn!.isNotEmpty)
          ? ruleSummaryBn
          : ruleSummaryEn)
      : ruleSummaryEn;
}

extension QaidaItemL10n on QaidaItem {
  String localizedTransliteration(AppStrings l10n) => l10n.isBangla
      ? (transliterationBn.isNotEmpty ? transliterationBn : transliterationEn)
      : transliterationEn;

  String? localizedHint(AppStrings l10n) => l10n.isBangla
      ? ((hintBn != null && hintBn!.isNotEmpty) ? hintBn : hintEn)
      : hintEn;
}

extension MakhrajInfoL10n on MakhrajInfo {
  String localizedTitle(AppStrings l10n) => l10n.isBangla
      ? (titleBn.isNotEmpty ? titleBn : (titleEn ?? ""))
      : (titleEn ?? "");

  String localizedGuide(AppStrings l10n) => l10n.isBangla
      ? (guideBn.isNotEmpty ? guideBn : (guideEn ?? ""))
      : (guideEn ?? "");
}

extension MakhrajPresetL10n on MakhrajPreset {
  String localizedTitle(AppStrings l10n) => l10n.isBangla
      ? (titleBn.isNotEmpty ? titleBn : titleEn)
      : titleEn;

  String localizedZoneName(AppStrings l10n) => l10n.isBangla
      ? (zoneNameBn.isNotEmpty ? zoneNameBn : resolvedZoneNameEn)
      : resolvedZoneNameEn;

  String localizedGuide(AppStrings l10n) => l10n.isBangla
      ? (guideBn.isNotEmpty ? guideBn : guideEn)
      : guideEn;
}

extension SabakEntryL10n on SabakEntry {
  String localizedLessonTitle(AppStrings l10n) => l10n.isBangla
      ? (lessonTitleBn.isNotEmpty ? lessonTitleBn : (lessonTitleEn ?? ""))
      : (lessonTitleEn ?? "");
}
