import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";

/// Returns the registered font family matching [scriptType] from `pubspec.yaml`.
String qaidaArabicFontFamily(String scriptType) =>
    scriptType == "indopak" ? "IndopakNastaleeq" : "QPC_Hafs";

/// Returns the Arabic display string matching [scriptType].
String qaidaArabicText(QaidaItem item, String scriptType) =>
    scriptType == "indopak" ? item.arabicIndopak : item.arabicUthmani;

final RegExp _arabicDiacriticsRegex = RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]');

/// Strips Arabic vowels, tanween, sukun, tashdid, and Quranic marks for base letter matching.
String stripArabicDiacritics(String input) =>
    input.replaceAll(_arabicDiacriticsRegex, "").trim();

const Set<String> heavyArabicLetters = {
  "خ",
  "ص",
  "ض",
  "ط",
  "ظ",
  "غ",
  "ق",
};

const Set<String> qalqalahArabicLetters = {
  "ق",
  "ط",
  "ب",
  "ج",
  "د",
};

/// Returns true if [text] (with or without diacritics) is one of the 7 Isti'la letters.
bool isHeavyArabicLetter(String text) =>
    heavyArabicLetters.contains(stripArabicDiacritics(text));

/// Returns true if [text] (with or without diacritics) is one of the 5 Qalqalah letters.
bool isQalqalahArabicLetter(String text) =>
    qalqalahArabicLetters.contains(stripArabicDiacritics(text));
