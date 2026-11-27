import "dart:math";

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

  static const Map<String, String> _ruleLabelsBn = {
    "izhar": "ইযহার (স্পষ্ট উচ্চারণ)",
    "izhar_mutlaq": "ইযহারে মুতলাক্ব",
    "idgham": "ইদগাম (মিলিয়ে পড়া)",
    "idgham_ghunnah": "ইদগাম বাগুন্নাহ",
    "idgham_no_ghunnah": "ইদগাম বেলাগুন্নাহ",
    "iqlab": "ইক্বলাব (মীমে রূপান্তর)",
    "ikhfa": "ইখফা (গোপন গুন্নাহ)",
    "ikhfa_shafawi": "ইখফায়ে শাফাবী",
    "idgham_shafawi": "ইদগামে শাফাবী",
    "izhar_shafawi": "ইযহারে শাফাবী",
    "qalqalah": "ক্বলক্বলাহ (প্রতিধ্বনি)",
    "heavy": "মোটা হরফ (ইস্তিলা)",
    "ghunnah": "গুন্নাহ (নাসিকা ধ্বনি)",
    "wajib_ghunnah": "ওয়াজিব গুন্নাহ",
    "madd_1": "১ আলিফ মাদ",
    "madd_3": "৩ আলিফ মাদ",
    "madd_4": "৪ আলিফ মাদ",
    "1_alif": "১ আলিফ মাদ",
    "3_alif": "৩ আলিফ মাদ",
    "4_alif": "৪ আলিফ মাদ",
    "madd_letter": "মাদের হরফ",
    "khara_harakat": "খাড়া হরকত",
    "leen_letter": "লীনের হরফ",
    "pur": "‘র’ পুর (মোটা)",
    "bareeq": "‘র’ বারিক (চিকন)",
    "lam_allah_pur": "আল্লাহ শব্দের লাম (মোটা)",
    "lam_allah_bareeq": "আল্লাহ শব্দের লাম (চিকন)",
    "shamsiyyah_rule": "শামসিয়্যাহ নিয়ম",
    "fathah": "যবর ( َ )",
    "kasrah": "যের ( ِ )",
    "dammah": "পেশ ( ُ )",
    "fathatain": "দুই যবর ( ً )",
    "kasratain": "দুই যের ( ٍ )",
    "dammatain": "দুই পেশ ( ٌ )",
    "normal_jazm": "সাকিন / জযম ( ْ )",
    "normal_tashdid": "তাশদীদ ( ّ )",
    "imalah": "ইমালাহ",
    "muqattaat": "হরুফে মুকাত্তাআত",
    "sukoon_transform": "সুকূন রূপান্তর (ওয়াকফ)",
    "taa_to_haa": "গোল-তা ‘হ্’ সাকিন",
    "two_fathah_stretch": "দুই যবরে ১-আলিফ ওয়াকফ",
    "symbol": "কুরআনী ওয়াকফ সংকেত",
    "rasmul_khat": "রসমুল খত (লিখনরীতি)",
  };

  static String? ruleLabelForItem(QaidaItem item) {
    if (item.tajweedTag != "none" &&
        _ruleLabelsBn.containsKey(item.tajweedTag)) {
      return _ruleLabelsBn[item.tajweedTag];
    }
    if (item.vowelCategory != null &&
        _ruleLabelsBn.containsKey(item.vowelCategory)) {
      return _ruleLabelsBn[item.vowelCategory];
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

  /// Concise Bangla Micro-Ustad explanation displayed after answering.
  static String buildExplanation(QaidaItem item) {
    final parts = <String>[];
    if (item.transliterationBn.isNotEmpty) {
      parts.add("উচ্চারণ: ${item.transliterationBn}");
    }
    final rule = ruleLabelForItem(item);
    if (rule != null) {
      parts.add("নিয়ম: $rule");
    }
    if (item.makhraj != null && item.makhraj!.titleBn.isNotEmpty) {
      parts.add("মাখরাজ: ${item.makhraj!.titleBn}");
    }
    if (item.hintBn != null && item.hintBn!.trim().isNotEmpty) {
      parts.add(item.hintBn!.trim());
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
    Random? random,
  }) {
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
            useRuleClaim: _distinctRuleCount(lesson.items) >= 2,
            preferAudio: true,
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
            preferRule: _distinctRuleCount(lesson.items) >= 3,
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
            rng: rng,
          ),
        );
      }
      return result;
    }

    // Smart Mix (default)
    final distinctRuleCount = _distinctRuleCount(lesson.items);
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
          rng: rng,
        ),
      );
    }

    return result;
  }

  static int _distinctRuleCount(List<QaidaItem> items) {
    final labels = <String>{};
    for (final item in items) {
      final label = ruleLabelForItem(item);
      if (label != null) labels.add(label);
    }
    return labels.length;
  }

  static QaidaQuizQuestion _buildPickArabicQuestion({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required bool isAudioPrompt,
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
          ? "উচ্চারণটি শুনে সঠিক হরফ বা শব্দ নির্বাচন করুন"
          : "নিচের কোনটি '${target.transliterationBn}' উচ্চারণের সঠিক রূপ?",
      audioUrl: manifest[target.itemId]?.url,
      options: options,
      correctItemId: target.itemId,
      isAudioPrompt: isAudioPrompt,
      explanationBn: buildExplanation(target),
    );
  }

  static QaidaQuizQuestion _buildMakhrajQuestion({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required Random rng,
  }) {
    final distractors = pickSmartDistractors(
      target: target,
      allItems: allItems.where((i) => i.makhraj != null).toList(),
      count: 3,
      uniqueLabelOnly: true,
      labelExtractor: (i) => i.makhraj?.titleBn ?? "",
      random: rng,
    );
    final options = [target, ...distractors]..shuffle(rng);

    return QaidaQuizQuestion(
      targetItem: target,
      format: QaidaQuestionFormat.pickMeaningOrRule,
      prompt: "এই হরফটির সঠিক মাখরাজ (উচ্চারণের স্থান) কোনটি?",
      audioUrl: manifest[target.itemId]?.url,
      options: options,
      optionLabels: options
          .map((o) => o.makhraj?.titleBn ?? o.transliterationBn)
          .toList(),
      correctItemId: target.itemId,
      optionsShowMakhraj: true,
      explanationBn: buildExplanation(target),
    );
  }

  static QaidaQuizQuestion? _tryBuildPickMeaningOrRule({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required bool preferRule,
    required Random rng,
  }) {
    if (preferRule && ruleLabelForItem(target) != null) {
      final distractors = pickSmartDistractors(
        target: target,
        allItems: allItems,
        count: 3,
        uniqueLabelOnly: true,
        labelExtractor: (i) => ruleLabelForItem(i) ?? "",
        random: rng,
      );
      if (distractors.length >= 2) {
        final options = [target, ...distractors]..shuffle(rng);
        return QaidaQuizQuestion(
          targetItem: target,
          format: QaidaQuestionFormat.pickMeaningOrRule,
          prompt: "এই অংশটিতে কোন তাজবীদ বা নিয়মটি প্রযোজ্য?",
          audioUrl: manifest[target.itemId]?.url,
          options: options,
          optionLabels:
              options.map((o) => ruleLabelForItem(o) ?? o.transliterationBn).toList(),
          correctItemId: target.itemId,
          explanationBn: buildExplanation(target),
        );
      }
    }

    if (target.transliterationBn.isEmpty) return null;
    final distractors = pickSmartDistractors(
      target: target,
      allItems: allItems,
      count: 3,
      uniqueLabelOnly: true,
      labelExtractor: (i) => i.transliterationBn.trim(),
      random: rng,
    );
    if (distractors.length < 2) return null;

    final options = [target, ...distractors]..shuffle(rng);
    return QaidaQuizQuestion(
      targetItem: target,
      format: QaidaQuestionFormat.pickMeaningOrRule,
      prompt: "এই আরবি অংশটির সঠিক উচ্চারণ কোনটি?",
      audioUrl: manifest[target.itemId]?.url,
      options: options,
      optionLabels: options.map((o) => o.transliterationBn).toList(),
      correctItemId: target.itemId,
      explanationBn: buildExplanation(target),
    );
  }

  static QaidaQuizQuestion _buildAssembleQuestion({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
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
      prompt: "যুক্ত শব্দটি ডান-থেকে-বামে কোন হরফগুলো দিয়ে গঠিত? ক্রমানুসারে ট্যাপ করুন",
      audioUrl: manifest[target.itemId]?.url,
      options: const [],
      correctItemId: target.itemId,
      expectedSequence: expected,
      assemblyBank: bank,
      explanationBn: buildExplanation(target),
    );
  }

  static QaidaQuizQuestion? _tryBuildPickAudioQuestion({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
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
      prompt: "কোন কণ্ঠটি উপরের আরবিটির সঠিক উচ্চারণ? শুনে নির্বাচন করুন",
      audioUrl: manifest[target.itemId]?.url,
      options: options,
      correctItemId: target.itemId,
      explanationBn: buildExplanation(target),
    );
  }

  static QaidaQuizQuestion? _tryBuildTrueFalse({
    required QaidaItem target,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required bool useRuleClaim,
    bool preferAudio = false,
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
            prompt: "কণ্ঠটি শুনে বলুন — এটি কি উপরের আরবিটির সঠিক উচ্চারণ?",
            audioUrl: manifest[target.itemId]?.url,
            promptAudioItemId: target.itemId,
            promptAudioItem: target,
            options: const [],
            correctItemId: target.itemId,
            isAudioPrompt: true,
            trueFalseClaimText: "শোনা কণ্ঠটি কি উপরের আরবির সাথে মিলেছে?",
            trueFalseClaimIsTrue: true,
            explanationBn:
                "সঠিক কণ্ঠই শোনানো হয়েছে (${target.arabicIndopak}) • ${buildExplanation(target)}",
          );
        } else {
          final wrongItem = audioDistractors.first;
          return QaidaQuizQuestion(
            targetItem: target,
            format: QaidaQuestionFormat.trueFalse,
            prompt: "কণ্ঠটি শুনে বলুন — এটি কি উপরের আরবিটির সঠিক উচ্চারণ?",
            audioUrl: manifest[wrongItem.itemId]?.url,
            promptAudioItemId: wrongItem.itemId,
            promptAudioItem: wrongItem,
            options: const [],
            correctItemId: target.itemId,
            isAudioPrompt: true,
            trueFalseClaimText: "শোনা কণ্ঠটি কি উপরের আরবির সাথে মিলেছে?",
            trueFalseClaimIsTrue: false,
            explanationBn:
                "শোনানো হয়েছিল '${wrongItem.transliterationBn}' (${wrongItem.arabicIndopak}) • ${buildExplanation(target)}",
          );
        }
      }
    }

    final targetRule = ruleLabelForItem(target);

    if (useRuleClaim && targetRule != null) {
      if (isTrueClaim) {
        return QaidaQuizQuestion(
          targetItem: target,
          format: QaidaQuestionFormat.trueFalse,
          prompt: "দাবিটি যাচাই করুন — সঠিক নাকি ভুল?",
          audioUrl: manifest[target.itemId]?.url,
          options: const [],
          correctItemId: target.itemId,
          trueFalseClaimText: "এতে '$targetRule' নিয়ম প্রযোজ্য।",
          trueFalseClaimIsTrue: true,
          explanationBn: buildExplanation(target),
        );
      } else {
        final falseCandidate = pickSmartDistractors(
          target: target,
          allItems: allItems,
          count: 1,
          uniqueLabelOnly: true,
          labelExtractor: (i) => ruleLabelForItem(i) ?? "",
          random: rng,
        );
        if (falseCandidate.isNotEmpty) {
          final wrongRule = ruleLabelForItem(falseCandidate.first)!;
          return QaidaQuizQuestion(
            targetItem: target,
            format: QaidaQuestionFormat.trueFalse,
            prompt: "দাবিটি যাচাই করুন — সঠিক নাকি ভুল?",
            audioUrl: manifest[target.itemId]?.url,
            options: const [],
            correctItemId: target.itemId,
            trueFalseClaimText: "এতে '$wrongRule' নিয়ম প্রযোজ্য।",
            trueFalseClaimIsTrue: false,
            explanationBn: buildExplanation(target),
          );
        }
      }
    }

    if (target.transliterationBn.isEmpty) return null;
    if (isTrueClaim) {
      return QaidaQuizQuestion(
        targetItem: target,
        format: QaidaQuestionFormat.trueFalse,
        prompt: "উচ্চারণটি যাচাই করুন — সঠিক নাকি ভুল?",
        audioUrl: manifest[target.itemId]?.url,
        options: const [],
        correctItemId: target.itemId,
        trueFalseClaimText: "এর উচ্চারণ হলো: '${target.transliterationBn}'",
        trueFalseClaimIsTrue: true,
        explanationBn: buildExplanation(target),
      );
    }

    final falseCandidates = pickSmartDistractors(
      target: target,
      allItems: allItems,
      count: 1,
      uniqueLabelOnly: true,
      labelExtractor: (i) => i.transliterationBn.trim(),
      random: rng,
    );
    if (falseCandidates.isEmpty) return null;

    return QaidaQuizQuestion(
      targetItem: target,
      format: QaidaQuestionFormat.trueFalse,
      prompt: "উচ্চারণটি যাচাই করুন — সঠিক নাকি ভুল?",
      audioUrl: manifest[target.itemId]?.url,
      options: const [],
      correctItemId: target.itemId,
      trueFalseClaimText:
          "এর উচ্চারণ হলো: '${falseCandidates.first.transliterationBn}'",
      trueFalseClaimIsTrue: false,
      explanationBn: buildExplanation(target),
    );
  }

  static QaidaQuizQuestion? _tryBuildMatchPairs({
    required QaidaItem seed,
    required List<QaidaItem> allItems,
    required Map<String, QaidaAudioEntry> manifest,
    required bool preferAudio,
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
            prompt: "বামের কণ্ঠগুলো শুনে ডানের সঠিক আরবির সাথে মিলিয়ে নিন",
            options: group,
            correctItemId: effectiveSeed.itemId,
            matchRightItems: right,
            matchLeftItems: left,
            matchUseAudio: true,
            explanationBn: "সবগুলো কণ্ঠ শুনে আরবির সাথে সফলভাবে মেলানো হয়েছে!",
          );
        }
      }
    }

    final distractors = pickSmartDistractors(
      target: seed,
      allItems: allItems,
      count: 3,
      uniqueLabelOnly: true,
      labelExtractor: (i) => i.transliterationBn.trim(),
      random: rng,
    );
    if (seed.transliterationBn.trim().isEmpty || distractors.length < 3) {
      return null;
    }

    final group = [seed, ...distractors];
    final right = List<QaidaItem>.from(group)..shuffle(rng);
    final left = List<QaidaItem>.from(group)..shuffle(rng);

    return QaidaQuizQuestion(
      targetItem: seed,
      format: QaidaQuestionFormat.matchPairs,
      prompt: "ডানের আরবিগুলোর সাথে বামের সঠিক উচ্চারণ মিলিয়ে নিন",
      options: group,
      correctItemId: seed.itemId,
      matchRightItems: right,
      matchLeftItems: left,
      matchUseAudio: false,
      explanationBn: "সবগুলো জোড়া মিলিয়ে রিভিশন সম্পন্ন হয়েছে!",
    );
  }
}
