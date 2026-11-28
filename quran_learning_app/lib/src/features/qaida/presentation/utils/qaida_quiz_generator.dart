import "dart:math";

import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_state.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";

/// Generates adaptive, pedagogically meaningful quiz questions with smart
/// distractors, weak-item prioritization, and diverse question formats.
class QaidaQuizGenerator {
  const QaidaQuizGenerator._();

  static const List<Set<String>> _confusableGroups = [
    {"ب", "ت", "ث", "ن", "ي"},
    {"ج", "ح", "خ"},
    {"د", "ذ"},
    {"ر", "ز"},
    {"س", "ش"},
    {"ص", "ض"},
    {"ط", "ظ"},
    {"ع", "غ"},
    {"ف", "ق"},
    {"ت", "ط"},
    {"س", "ص", "ث"},
    {"ذ", "ز", "ظ"},
    {"ح", "ه", "ع"},
    {"ق", "ك"},
    {"أ", "ا", "ع", "ء"},
    {"ض", "د", "ظ"},
  ];

  static const List<String> _fallbackAssemblyDistractors = [
    "ا",
    "ب",
    "ت",
    "ج",
    "د",
    "ر",
    "س",
    "ص",
    "ع",
    "ف",
    "ق",
    "ل",
    "م",
    "ن",
    "و",
    "ه",
    "ي",
  ];

  static const Set<String> _knownRuleKeys = {
    "izhar",
    "izhar_mutlaq",
    "idgham",
    "idgham_ghunnah",
    "idgham_no_ghunnah",
    "iqlab",
    "ikhfa",
    "ikhfa_shafawi",
    "idgham_shafawi",
    "izhar_shafawi",
    "qalqalah",
    "heavy",
    "ghunnah",
    "wajib_ghunnah",
    "madd_1",
    "madd_3",
    "madd_4",
    "1_alif",
    "3_alif",
    "4_alif",
    "madd_letter",
    "khara_harakat",
    "leen_letter",
    "pur",
    "bareeq",
    "lam_allah_pur",
    "lam_allah_bareeq",
    "shamsiyyah_rule",
    "fathah",
    "kasrah",
    "dammah",
    "fathatain",
    "kasratain",
    "dammatain",
    "normal_jazm",
    "normal_tashdid",
    "imalah",
    "muqattaat",
    "sukoon_transform",
    "taa_to_haa",
    "two_fathah_stretch",
    "symbol",
    "rasmul_khat",
  };

  static String? ruleLabelForItem(QaidaItem item, {AppStrings? l10n}) {
    final s = l10n ?? AppStrings.current;
    if (item.tajweedTag != "none" &&
        _knownRuleKeys.contains(item.tajweedTag)) {
      return s.tajweedRuleLabel(item.tajweedTag);
    }
    if (item.vowelCategory != null &&
        _knownRuleKeys.contains(item.vowelCategory)) {
      return s.tajweedRuleLabel(item.vowelCategory!);
    }
    return null;
  }

  static String _cleanBaseChar(String arabic) {
    final stripped = stripArabicDiacritics(arabic).replaceAll(" ", "");
    if (stripped.isEmpty) return "";
    return stripped.substring(0, 1);
  }

  static bool _isConfusable(QaidaItem a, QaidaItem b) {
    final baseA = _cleanBaseChar(a.arabicIndopak);
    final baseB = _cleanBaseChar(b.arabicIndopak);
    if (baseA.isEmpty || baseB.isEmpty) return false;
    if (baseA == baseB) return true;
    for (final group in _confusableGroups) {
      if (group.contains(baseA) && group.contains(baseB)) {
        return true;
      }
    }
    return false;
  }

  /// Selects up to [maxCount] target items, prioritizing previously missed
  /// ([priorWeakIds]) items first, then unmastered items, then mastered items.
  static List<QaidaItem> prioritizeTargets({
    required List<QaidaItem> eligibleItems,
    required Set<String> priorWeakIds,
    required Set<String> priorMasteredIds,
    required int maxCount,
    Random? random,
  }) {
    final rng = random ?? Random();
    final weak = <QaidaItem>[];
    final unmastered = <QaidaItem>[];
    final mastered = <QaidaItem>[];

    for (final item in eligibleItems) {
      if (priorWeakIds.contains(item.itemId)) {
        weak.add(item);
      } else if (!priorMasteredIds.contains(item.itemId)) {
        unmastered.add(item);
      } else {
        mastered.add(item);
      }
    }

    weak.shuffle(rng);
    unmastered.shuffle(rng);
    mastered.shuffle(rng);

    final selected = <QaidaItem>[
      ...weak,
      ...unmastered,
      ...mastered,
    ].take(maxCount).toList();
    selected.shuffle(rng);
    return selected;
  }

  /// Picks distractors closely matched by category, length, word count, and
  /// visual/phonetic confusability so students cannot guess by card shape.
  static List<QaidaItem> pickSmartDistractors({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    int count = 3,
    bool uniqueLabelOnly = false,
    String Function(QaidaItem)? labelExtractor,
    Random? random,
  }) {
    final rng = random ?? Random();
    final targetWords = target.arabicIndopak.trim().split(RegExp(r"\s+")).length;
    final targetLen = target.arabicIndopak.length;
    final targetLabel = labelExtractor?.call(target);

    final scored = <({QaidaItem item, int score})>[];
    for (final candidate in allItems) {
      if (candidate.itemId == target.itemId) continue;
      if (candidate.arabicIndopak == target.arabicIndopak) continue;
      if (uniqueLabelOnly && labelExtractor != null) {
        final label = labelExtractor(candidate);
        if (label.isEmpty || label == targetLabel) continue;
      }

      int score = rng.nextInt(15);
      if (target.vowelCategory != null &&
          candidate.vowelCategory == target.vowelCategory) {
        score += 40;
      }
      final candWords =
          candidate.arabicIndopak.trim().split(RegExp(r"\s+")).length;
      if (candWords == targetWords) {
        score += 25;
      }
      if ((candidate.arabicIndopak.length - targetLen).abs() <= 2) {
        score += 15;
      }
      if (_isConfusable(target, candidate)) {
        score += 25;
      }

      scored.add((item: candidate, score: score));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));

    final result = <QaidaItem>[];
    final seenLabels = <String>{if (targetLabel != null) targetLabel};
    final seenArabic = <String>{target.arabicIndopak};

    for (final entry in scored) {
      if (!seenArabic.add(entry.item.arabicIndopak)) continue;
      if (uniqueLabelOnly && labelExtractor != null) {
        final label = labelExtractor(entry.item);
        if (!seenLabels.add(label)) continue;
      }
      result.add(entry.item);
      if (result.length >= count) break;
    }

    return result;
  }

  /// Concise Micro-Ustad explanation displayed after answering.
  static String buildExplanation(QaidaItem item, {AppStrings? l10n}) {
    final s = l10n ?? AppStrings.current;
    final parts = <String>[];
    final translit = item.localizedTransliteration(s);
    if (translit.isNotEmpty) {
      parts.add(s.expPronunciation(translit));
    }
    final rule = ruleLabelForItem(item, l10n: s);
    if (rule != null) {
      parts.add(s.expRule(rule));
    }
    final makhrajTitle = item.makhraj?.localizedTitle(s) ?? "";
    if (makhrajTitle.isNotEmpty) {
      parts.add(s.expMakhraj(makhrajTitle));
    }
    final hint = item.localizedHint(s);
    if (hint != null && hint.trim().isNotEmpty) {
      parts.add(hint.trim());
    }
    return parts.join(" • ");
  }

  static List<QaidaQuizQuestion> generateQuestions({
    required QaidaLesson lesson,
    required List<QaidaItem> targetPool,
    required Map<String, QaidaAudioEntry> manifest,
    required QaidaQuizType type,
    Set<String> priorWeakIds = const {},
    Set<String> priorMasteredIds = const {},
    bool isRetryRound = false,
    AppStrings? l10n,
    Random? random,
  }) {
    final s = l10n ?? AppStrings.current;
    final rng = random ?? Random();
    List<QaidaItem> eligibleItems = List<QaidaItem>.from(targetPool);

    if (type == QaidaQuizType.listening) {
      final withAudio =
          targetPool.where((i) => manifest.containsKey(i.itemId)).toList();
      if (withAudio.isNotEmpty) {
        eligibleItems = withAudio;
      }
    } else if (type == QaidaQuizType.makhraj) {
      eligibleItems = targetPool.where((i) => i.makhraj != null).toList();
    }

    if (eligibleItems.isEmpty) return const [];

    final questionCount = min(10, eligibleItems.length);
    final selectedTargets = prioritizeTargets(
      eligibleItems: eligibleItems,
      priorWeakIds: priorWeakIds,
      priorMasteredIds: priorMasteredIds,
      maxCount: questionCount,
      random: rng,
    );

    if (type == QaidaQuizType.listening) {
      final result = <QaidaQuizQuestion>[];
      bool addedMatchPairs = false;
      for (int i = 0; i < selectedTargets.length; i++) {
        final t = selectedTargets[i];
        if (!isRetryRound &&
            !addedMatchPairs &&
            i == min(3, selectedTargets.length - 1)) {
          final matchQ = _tryBuildMatchPairs(
            seed: t,
            allItems: eligibleItems,
            manifest: manifest,
            preferAudio: true,
            l10n: s,
            rng: rng,
          );
          if (matchQ != null) {
            result.add(matchQ);
            addedMatchPairs = true;
            continue;
          }
        }
        if (i % 4 == 2) {
          final audioOptsQ = _tryBuildPickAudioQuestion(
            target: t,
            allItems: eligibleItems,
            manifest: manifest,
            l10n: s,
            rng: rng,
          );
          if (audioOptsQ != null) {
            result.add(audioOptsQ);
            continue;
          }
        }
        if (i % 4 == 3) {
          final tfQ = _tryBuildTrueFalse(
            target: t,
            allItems: eligibleItems,
            manifest: manifest,
            useRuleClaim: _distinctRuleCount(lesson.items, s) >= 2,
            preferAudio: true,
            l10n: s,
            rng: rng,
          );
          if (tfQ != null) {
            result.add(tfQ);
            continue;
          }
        }
        result.add(
          _buildPickArabicQuestion(
            target: t,
            allItems: lesson.items,
            manifest: manifest,
            isAudioPrompt: true,
            l10n: s,
            rng: rng,
          ),
        );
      }
      return result;
    }

    if (type == QaidaQuizType.makhraj) {
      return selectedTargets
          .map(
            (t) => _buildMakhrajQuestion(
              target: t,
              allItems: lesson.items,
              manifest: manifest,
              l10n: s,
              rng: rng,
            ),
          )
          .toList();
    }

    if (type == QaidaQuizType.visual) {
      final result = <QaidaQuizQuestion>[];
      for (int i = 0; i < selectedTargets.length; i++) {
        final t = selectedTargets[i];
        if (i.isOdd) {
          final meaningQ = _tryBuildPickMeaningOrRule(
            target: t,
            allItems: lesson.items,
            manifest: manifest,
            preferRule: _distinctRuleCount(lesson.items, s) >= 3,
            l10n: s,
            rng: rng,
          );
          if (meaningQ != null) {
            result.add(meaningQ);
            continue;
          }
        }
        result.add(
          _buildPickArabicQuestion(
            target: t,
            allItems: lesson.items,
            manifest: manifest,
            isAudioPrompt: false,
            l10n: s,
            rng: rng,
          ),
        );
      }
      return result;
    }

    // Smart Mix (default)
    final distinctRuleCount = _distinctRuleCount(lesson.items, s);
    final hasAnyAudio = eligibleItems.any((i) => manifest.containsKey(i.itemId));
    final result = <QaidaQuizQuestion>[];
    bool addedMatchPairs = false;

    for (int i = 0; i < selectedTargets.length; i++) {
      final t = selectedTargets[i];

      // Insert 1 Match-Pairs card mid-quiz (Audio Match Pairs when audio exists)
      if (!isRetryRound &&
          !addedMatchPairs &&
          i == min(3, selectedTargets.length - 1)) {
        final matchQ = _tryBuildMatchPairs(
          seed: t,
          allItems: eligibleItems,
          manifest: manifest,
          preferAudio: hasAnyAudio,
          l10n: s,
          rng: rng,
        );
        if (matchQ != null) {
          result.add(matchQ);
          addedMatchPairs = true;
          continue;
        }
      }

      // Priority 1: Tap-to-build Murakkab when item has 2..5 breakdown pieces
      final comps = t.breakdownComponents;
      if (comps != null &&
          comps.length >= 2 &&
          comps.length <= 5 &&
          i % 3 == 2) {
        result.add(
          _buildAssembleQuestion(
            target: t,
            allItems: lesson.items,
            manifest: manifest,
            l10n: s,
            rng: rng,
          ),
        );
        continue;
      }

      // Priority 2: Pick-correct-Qari-voice when target & distractors have audio
      if (hasAnyAudio && (i == 2 || i == 6)) {
        final audioOptsQ = _tryBuildPickAudioQuestion(
          target: t,
          allItems: lesson.items,
          manifest: manifest,
          l10n: s,
          rng: rng,
        );
        if (audioOptsQ != null) {
          result.add(audioOptsQ);
          continue;
        }
      }

      // Priority 3: Reverse / Tajweed rule recognition
      if (i % 4 == 1) {
        final meaningQ = _tryBuildPickMeaningOrRule(
          target: t,
          allItems: lesson.items,
          manifest: manifest,
          preferRule: distinctRuleCount >= 3,
          l10n: s,
          rng: rng,
        );
        if (meaningQ != null) {
          result.add(meaningQ);
          continue;
        }
      }

      // Priority 4: Quick True / False (Audio Spot-the-Mistake if audio exists)
      if (i % 4 == 3) {
        final tfQ = _tryBuildTrueFalse(
          target: t,
          allItems: lesson.items,
          manifest: manifest,
          useRuleClaim: distinctRuleCount >= 2,
          preferAudio: hasAnyAudio,
          l10n: s,
          rng: rng,
        );
        if (tfQ != null) {
          result.add(tfQ);
          continue;
        }
      }

      // Default: Listening (if target has audio) or Visual
      final useAudio =
          hasAnyAudio && manifest[t.itemId]?.url != null && i.isEven;
      result.add(
        _buildPickArabicQuestion(
          target: t,
          allItems: lesson.items,
          manifest: manifest,
          isAudioPrompt: useAudio,
          l10n: s,
          rng: rng,
        ),
      );
    }

    return result;
  }

  static int _distinctRuleCount(List<QaidaItem> items, AppStrings l10n) {
    final labels = <String>{};
    for (final item in items) {
      final label = ruleLabelForItem(item, l10n: l10n);
      if (label != null) labels.add(label);
    }
    return labels.length;
  }

  static QaidaQuizQuestion _buildPickArabicQuestion({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required bool isAudioPrompt,
    required AppStrings l10n,
    required Random rng,
  }) {
    final distractors = pickSmartDistractors(
      target: target,
      allItems: allItems,
      count: 3,
      random: rng,
    );
    final options = [target, ...distractors]..shuffle(rng);

    return QaidaQuizQuestion(
      targetItem: target,
      format: QaidaQuestionFormat.pickArabic,
      prompt: isAudioPrompt
          ? l10n.quizPromptPickArabicAudio
          : l10n.quizPromptPickArabicVisual(target.localizedTransliteration(l10n)),
      audioUrl: manifest[target.itemId]?.url,
      options: options,
      correctItemId: target.itemId,
      isAudioPrompt: isAudioPrompt,
      explanationBn: buildExplanation(target, l10n: l10n),
    );
  }

  static QaidaQuizQuestion _buildMakhrajQuestion({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required AppStrings l10n,
    required Random rng,
  }) {
    final distractors = pickSmartDistractors(
      target: target,
      allItems: allItems.where((i) => i.makhraj != null).toList(),
      count: 3,
      uniqueLabelOnly: true,
      labelExtractor: (i) => i.makhraj?.localizedTitle(l10n) ?? "",
      random: rng,
    );
    final options = [target, ...distractors]..shuffle(rng);

    return QaidaQuizQuestion(
      targetItem: target,
      format: QaidaQuestionFormat.pickMeaningOrRule,
      prompt: l10n.quizPromptMakhraj,
      audioUrl: manifest[target.itemId]?.url,
      options: options,
      optionLabels: options
          .map(
            (o) =>
                o.makhraj?.localizedTitle(l10n) ??
                o.localizedTransliteration(l10n),
          )
          .toList(),
      correctItemId: target.itemId,
      optionsShowMakhraj: true,
      explanationBn: buildExplanation(target, l10n: l10n),
    );
  }

  static QaidaQuizQuestion? _tryBuildPickMeaningOrRule({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required bool preferRule,
    required AppStrings l10n,
    required Random rng,
  }) {
    if (preferRule && ruleLabelForItem(target, l10n: l10n) != null) {
      final distractors = pickSmartDistractors(
        target: target,
        allItems: allItems,
        count: 3,
        uniqueLabelOnly: true,
        labelExtractor: (i) => ruleLabelForItem(i, l10n: l10n) ?? "",
        random: rng,
      );
      if (distractors.length >= 2) {
        final options = [target, ...distractors]..shuffle(rng);
        return QaidaQuizQuestion(
          targetItem: target,
          format: QaidaQuestionFormat.pickMeaningOrRule,
          prompt: l10n.quizPromptTajweedRule,
          audioUrl: manifest[target.itemId]?.url,
          options: options,
          optionLabels: options
              .map(
                (o) =>
                    ruleLabelForItem(o, l10n: l10n) ??
                    o.localizedTransliteration(l10n),
              )
              .toList(),
          correctItemId: target.itemId,
          explanationBn: buildExplanation(target, l10n: l10n),
        );
      }
    }

    if (target.localizedTransliteration(l10n).isEmpty) return null;
    final distractors = pickSmartDistractors(
      target: target,
      allItems: allItems,
      count: 3,
      uniqueLabelOnly: true,
      labelExtractor: (i) => i.localizedTransliteration(l10n).trim(),
      random: rng,
    );
    if (distractors.length < 2) return null;

    final options = [target, ...distractors]..shuffle(rng);
    return QaidaQuizQuestion(
      targetItem: target,
      format: QaidaQuestionFormat.pickMeaningOrRule,
      prompt: l10n.quizPromptPronunciation,
      audioUrl: manifest[target.itemId]?.url,
      options: options,
      optionLabels:
          options.map((o) => o.localizedTransliteration(l10n)).toList(),
      correctItemId: target.itemId,
      explanationBn: buildExplanation(target, l10n: l10n),
    );
  }

  static QaidaQuizQuestion _buildAssembleQuestion({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required AppStrings l10n,
    required Random rng,
  }) {
    final expected = List<String>.from(target.breakdownComponents ?? const []);
    final extraPool = <String>{};

    for (final item in allItems) {
      final comps = item.breakdownComponents;
      if (comps == null) continue;
      for (final c in comps) {
        if (!expected.contains(c)) extraPool.add(c);
      }
    }

    final extras = extraPool.toList()..shuffle(rng);
    for (final fallback in _fallbackAssemblyDistractors) {
      if (extras.length >= 3) break;
      if (!expected.contains(fallback) && !extras.contains(fallback)) {
        extras.add(fallback);
      }
    }

    final bank = <String>[...expected, ...extras.take(expected.length >= 4 ? 1 : 2)]
      ..shuffle(rng);

    return QaidaQuizQuestion(
      targetItem: target,
      format: QaidaQuestionFormat.assembleLetters,
      prompt: l10n.quizPromptAssemble,
      audioUrl: manifest[target.itemId]?.url,
      options: const [],
      correctItemId: target.itemId,
      expectedSequence: expected,
      assemblyBank: bank,
      explanationBn: buildExplanation(target, l10n: l10n),
    );
  }

  static QaidaQuizQuestion? _tryBuildPickAudioQuestion({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required AppStrings l10n,
    required Random rng,
  }) {
    if (!manifest.containsKey(target.itemId)) return null;
    final audioItems =
        allItems.where((i) => manifest.containsKey(i.itemId)).toList();
    final distractors = pickSmartDistractors(
      target: target,
      allItems: audioItems,
      count: 2,
      random: rng,
    );
    if (distractors.length < 2) return null;

    final options = [target, ...distractors]..shuffle(rng);
    return QaidaQuizQuestion(
      targetItem: target,
      format: QaidaQuestionFormat.pickAudio,
      prompt: l10n.quizPromptPickAudio,
      audioUrl: manifest[target.itemId]?.url,
      options: options,
      correctItemId: target.itemId,
      explanationBn: buildExplanation(target, l10n: l10n),
    );
  }

  static QaidaQuizQuestion? _tryBuildTrueFalse({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required bool useRuleClaim,
    bool preferAudio = false,
    required AppStrings l10n,
    required Random rng,
  }) {
    final isTrueClaim = rng.nextBool();

    if (preferAudio && manifest.containsKey(target.itemId)) {
      final audioDistractors = pickSmartDistractors(
        target: target,
        allItems: allItems.where((i) => manifest.containsKey(i.itemId)).toList(),
        count: 1,
        random: rng,
      );
      if (audioDistractors.isNotEmpty) {
        if (isTrueClaim) {
          return QaidaQuizQuestion(
            targetItem: target,
            format: QaidaQuestionFormat.trueFalse,
            prompt: l10n.quizPromptAudioTF,
            audioUrl: manifest[target.itemId]?.url,
            promptAudioItemId: target.itemId,
            promptAudioItem: target,
            options: const [],
            correctItemId: target.itemId,
            isAudioPrompt: true,
            trueFalseClaimText: l10n.quizClaimAudioMatch,
            trueFalseClaimIsTrue: true,
            explanationBn: l10n.quizExplanationAudioTrue(
              target.arabicIndopak,
              buildExplanation(target, l10n: l10n),
            ),
          );
        } else {
          final wrongItem = audioDistractors.first;
          return QaidaQuizQuestion(
            targetItem: target,
            format: QaidaQuestionFormat.trueFalse,
            prompt: l10n.quizPromptAudioTF,
            audioUrl: manifest[wrongItem.itemId]?.url,
            promptAudioItemId: wrongItem.itemId,
            promptAudioItem: wrongItem,
            options: const [],
            correctItemId: target.itemId,
            isAudioPrompt: true,
            trueFalseClaimText: l10n.quizClaimAudioMatch,
            trueFalseClaimIsTrue: false,
            explanationBn: l10n.quizExplanationAudioFalse(
              wrongItem.localizedTransliteration(l10n),
              wrongItem.arabicIndopak,
              buildExplanation(target, l10n: l10n),
            ),
          );
        }
      }
    }

    final targetRule = ruleLabelForItem(target, l10n: l10n);

    if (useRuleClaim && targetRule != null) {
      if (isTrueClaim) {
        return QaidaQuizQuestion(
          targetItem: target,
          format: QaidaQuestionFormat.trueFalse,
          prompt: l10n.quizPromptVerifyClaim,
          audioUrl: manifest[target.itemId]?.url,
          options: const [],
          correctItemId: target.itemId,
          trueFalseClaimText: l10n.quizClaimRuleApplies(targetRule),
          trueFalseClaimIsTrue: true,
          explanationBn: buildExplanation(target, l10n: l10n),
        );
      } else {
        final falseCandidate = pickSmartDistractors(
          target: target,
          allItems: allItems,
          count: 1,
          uniqueLabelOnly: true,
          labelExtractor: (i) => ruleLabelForItem(i, l10n: l10n) ?? "",
          random: rng,
        );
        if (falseCandidate.isNotEmpty) {
          final wrongRule =
              ruleLabelForItem(falseCandidate.first, l10n: l10n)!;
          return QaidaQuizQuestion(
            targetItem: target,
            format: QaidaQuestionFormat.trueFalse,
            prompt: l10n.quizPromptVerifyClaim,
            audioUrl: manifest[target.itemId]?.url,
            options: const [],
            correctItemId: target.itemId,
            trueFalseClaimText: l10n.quizClaimRuleApplies(wrongRule),
            trueFalseClaimIsTrue: false,
            explanationBn: buildExplanation(target, l10n: l10n),
          );
        }
      }
    }

    final targetTranslit = target.localizedTransliteration(l10n);
    if (targetTranslit.isEmpty) return null;
    if (isTrueClaim) {
      return QaidaQuizQuestion(
        targetItem: target,
        format: QaidaQuestionFormat.trueFalse,
        prompt: l10n.quizPromptVerifyPron,
        audioUrl: manifest[target.itemId]?.url,
        options: const [],
        correctItemId: target.itemId,
        trueFalseClaimText: l10n.quizClaimPronIs(targetTranslit),
        trueFalseClaimIsTrue: true,
        explanationBn: buildExplanation(target, l10n: l10n),
      );
    }

    final falseCandidates = pickSmartDistractors(
      target: target,
      allItems: allItems,
      count: 1,
      uniqueLabelOnly: true,
      labelExtractor: (i) => i.localizedTransliteration(l10n).trim(),
      random: rng,
    );
    if (falseCandidates.isEmpty) return null;

    return QaidaQuizQuestion(
      targetItem: target,
      format: QaidaQuestionFormat.trueFalse,
      prompt: l10n.quizPromptVerifyPron,
      audioUrl: manifest[target.itemId]?.url,
      options: const [],
      correctItemId: target.itemId,
      trueFalseClaimText: l10n.quizClaimPronIs(
        falseCandidates.first.localizedTransliteration(l10n),
      ),
      trueFalseClaimIsTrue: false,
      explanationBn: buildExplanation(target, l10n: l10n),
    );
  }

  static QaidaQuizQuestion? _tryBuildMatchPairs({
    required QaidaItem seed,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required bool preferAudio,
    required AppStrings l10n,
    required Random rng,
  }) {
    if (preferAudio) {
      final audioItems =
          allItems.where((i) => manifest.containsKey(i.itemId)).toList();
      if (audioItems.length >= 4) {
        final effectiveSeed =
            manifest.containsKey(seed.itemId) ? seed : audioItems.first;
        final audioDistractors = pickSmartDistractors(
          target: effectiveSeed,
          allItems: audioItems,
          count: 3,
          random: rng,
        );
        if (audioDistractors.length >= 3) {
          final group = [effectiveSeed, ...audioDistractors];
          final right = List<QaidaItem>.from(group)..shuffle(rng);
          final left = List<QaidaItem>.from(group)..shuffle(rng);
          return QaidaQuizQuestion(
            targetItem: effectiveSeed,
            format: QaidaQuestionFormat.matchPairs,
            prompt: l10n.quizPromptMatchAudio,
            options: group,
            correctItemId: effectiveSeed.itemId,
            matchRightItems: right,
            matchLeftItems: left,
            matchUseAudio: true,
            explanationBn: l10n.quizExpMatchAudioDone,
          );
        }
      }
    }

    final distractors = pickSmartDistractors(
      target: seed,
      allItems: allItems,
      count: 3,
      uniqueLabelOnly: true,
      labelExtractor: (i) => i.localizedTransliteration(l10n).trim(),
      random: rng,
    );
    if (seed.localizedTransliteration(l10n).trim().isEmpty ||
        distractors.length < 3) {
      return null;
    }

    final group = [seed, ...distractors];
    final right = List<QaidaItem>.from(group)..shuffle(rng);
    final left = List<QaidaItem>.from(group)..shuffle(rng);

    return QaidaQuizQuestion(
      targetItem: seed,
      format: QaidaQuestionFormat.matchPairs,
      prompt: l10n.quizPromptMatchPairs,
      options: group,
      correctItemId: seed.itemId,
      matchRightItems: right,
      matchLeftItems: left,
      matchUseAudio: false,
      explanationBn: l10n.quizExpMatchPairsDone,
    );
  }
}
