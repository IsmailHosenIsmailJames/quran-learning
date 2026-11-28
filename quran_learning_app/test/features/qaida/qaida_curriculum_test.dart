import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart';
import 'package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart';
import 'package:quran_learning/src/features/qaida/presentation/screens/letter_tracing_screen.dart';
import 'package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart';

const Set<String> _validLessonTypes = {
  'alphabet_grid',
  'vowel_drill',
  'similar_sounds_comparison',
  'compound_deconstruction',
  'madd_leen_meter',
  'qalqalah_bounce',
  'tashdid_rhythm',
  'advanced_madd',
  'nun_sakin_rules',
  'meem_sakin_rules',
  'raa_rules',
  'waqf_simulator',
  'surah_recitation',
};

void main() {
  group('Qaida Tracks Index & Curriculum Integrity', () {
    test('tracks_index.json registers 14 Noorani and 18 Nadiatul lessons', () {
      final indexFile = File('assets/qaida/tracks_index.json');
      expect(indexFile.existsSync(), isTrue);

      final List<dynamic> tracks =
          jsonDecode(indexFile.readAsStringSync()) as List<dynamic>;

      final expectedCounts = <String, int>{
        'noorani': 14,
        'nadiatul': 18,
      };

      for (final entry in expectedCounts.entries) {
        final track = tracks.firstWhere(
          (t) => t['trackId'] == entry.key,
          orElse: () => fail('Missing track ${entry.key} in tracks_index.json'),
        ) as Map<String, dynamic>;

        expect(track['totalLessons'], entry.value);
        final fileNames =
            List<String>.from(track['lessonFileNames'] as List<dynamic>);
        expect(fileNames.length, entry.value);

        for (int i = 1; i <= entry.value; i++) {
          final expectedFile = 'lesson_${i.toString().padLeft(2, '0')}.json';
          expect(
            fileNames[i - 1],
            expectedFile,
            reason: '${entry.key} index ${i - 1} must be $expectedFile',
          );
        }
      }
    });

    test(
      'All 32 lesson JSON files deserialize cleanly and pass schema & hygiene checks',
      () {
        final seenLessonIds = <String>{};
        final seenItemIds = <String>{};

        final trackSpecs = <String, int>{
          'noorani': 14,
          'nadiatul': 18,
        };

        for (final spec in trackSpecs.entries) {
          final trackId = spec.key;
          final count = spec.value;

          for (int i = 1; i <= count; i++) {
            final fileName = 'lesson_${i.toString().padLeft(2, '0')}.json';
            final file = File('assets/qaida/$trackId/$fileName');
            expect(
              file.existsSync(),
              isTrue,
              reason: 'Missing $trackId/$fileName',
            );

            final rawText = file.readAsStringSync();

            // Hygiene: forbidden words & non-Arabic Kaf.
            expect(
              rawText.contains('ড্রিল'),
              isFalse,
              reason: '$trackId/$fileName must not contain ড্রিল',
            );
            expect(
              rawText.contains('বউন্স'),
              isFalse,
              reason: '$trackId/$fileName must not contain বউন্স',
            );
            expect(
              rawText.contains('\u06A9'),
              isFalse,
              reason: '$trackId/$fileName must not contain Urdu Kaf (U+06A9)',
            );

            final decoded = jsonDecode(rawText) as Map<String, dynamic>;
            final lesson = QaidaLesson.fromJson(decoded);

            expect(lesson.trackId, trackId);
            expect(lesson.order, i, reason: '$trackId/$fileName order mismatch');
            expect(
              seenLessonIds.add(lesson.lessonId),
              isTrue,
              reason: 'Duplicate lessonId ${lesson.lessonId}',
            );
            expect(
              _validLessonTypes.contains(lesson.lessonType),
              isTrue,
              reason:
                  'Invalid lessonType ${lesson.lessonType} in ${lesson.lessonId}',
            );
            expect(lesson.titleBn.trim(), isNotEmpty);
            expect(lesson.titleEn.trim(), isNotEmpty);
            expect((lesson.subtitleEn ?? '').trim(), isNotEmpty);
            expect((lesson.ruleSummaryEn ?? '').trim(), isNotEmpty);
            final banglaRe = RegExp(r'[\u0980-\u09FF]');
            expect(
              banglaRe.hasMatch(lesson.titleEn),
              isFalse,
              reason: '${lesson.lessonId} titleEn contains Bengali characters',
            );
            expect(
              banglaRe.hasMatch(lesson.subtitleEn ?? ''),
              isFalse,
              reason: '${lesson.lessonId} subtitleEn contains Bengali characters',
            );
            expect(
              banglaRe.hasMatch(lesson.ruleSummaryEn ?? ''),
              isFalse,
              reason: '${lesson.lessonId} ruleSummaryEn contains Bengali characters',
            );
            expect(
              lesson.items,
              isNotEmpty,
              reason: '${lesson.lessonId} has no items',
            );

            for (final item in lesson.items) {
              expect(
                seenItemIds.add('${lesson.lessonId}:${item.itemId}'),
                isTrue,
                reason:
                    'Duplicate itemId ${item.itemId} in ${lesson.lessonId}',
              );
              expect(
                item.arabicIndopak.trim(),
                isNotEmpty,
                reason: '${item.itemId} missing arabicIndopak',
              );
              expect(
                item.arabicUthmani.trim(),
                isNotEmpty,
                reason: '${item.itemId} missing arabicUthmani',
              );
              expect(
                item.transliterationBn.trim(),
                isNotEmpty,
                reason: '${item.itemId} missing transliterationBn',
              );
              expect(
                item.transliterationEn.trim(),
                isNotEmpty,
                reason: '${item.itemId} missing transliterationEn',
              );
              expect(
                banglaRe.hasMatch(item.transliterationEn),
                isFalse,
                reason: '${item.itemId} transliterationEn contains Bengali characters',
              );
              expect(
                (item.hintEn ?? '').trim(),
                isNotEmpty,
                reason: '${lesson.lessonId}/${item.itemId} missing hintEn',
              );
              expect(
                banglaRe.hasMatch(item.hintEn ?? ''),
                isFalse,
                reason: '${lesson.lessonId}/${item.itemId} hintEn contains Bengali characters',
              );
              if (item.makhraj != null) {
                expect(
                  (item.makhraj!.titleEn ?? '').trim(),
                  isNotEmpty,
                  reason: '${lesson.lessonId}/${item.itemId} missing makhraj.titleEn',
                );
                expect(
                  (item.makhraj!.guideEn ?? '').trim(),
                  isNotEmpty,
                  reason: '${lesson.lessonId}/${item.itemId} missing makhraj.guideEn',
                );
                expect(
                  banglaRe.hasMatch(item.makhraj!.titleEn ?? ''),
                  isFalse,
                  reason: '${lesson.lessonId}/${item.itemId} makhraj.titleEn contains Bengali characters',
                );
                expect(
                  banglaRe.hasMatch(item.makhraj!.guideEn ?? ''),
                  isFalse,
                  reason: '${lesson.lessonId}/${item.itemId} makhraj.guideEn contains Bengali characters',
                );
              }

              // Stray small Meem (U+06E2) is only expected on Iqlab items or complete Quranic ayahs.
              final isIqlab = item.itemId.toLowerCase().contains('iqlab') ||
                  item.tajweedTag.toLowerCase().contains('iqlab') ||
                  (item.vowelCategory?.toLowerCase().contains('iqlab') ??
                      false) ||
                  (item.hintBn?.contains('ইক্বলাব') ?? false);
              if (lesson.lessonType != 'surah_recitation' && !isIqlab) {
                expect(
                  item.arabicIndopak.contains('\u06E2'),
                  isFalse,
                  reason:
                      'Stray small Meem (U+06E2) in ${lesson.lessonId}/${item.itemId} arabicIndopak',
                );
                expect(
                  item.arabicUthmani.contains('\u06E2'),
                  isFalse,
                  reason:
                      'Stray small Meem (U+06E2) in ${lesson.lessonId}/${item.itemId} arabicUthmani',
                );
              }
            }
          }
        }
      },
    );

    test('noorani_l13 has 11 Salah Duas and noorani_l14 has 56 Surah ayahs',
        () {
      final l13 = QaidaLesson.fromJson(
        jsonDecode(
          File('assets/qaida/noorani/lesson_13.json').readAsStringSync(),
        ) as Map<String, dynamic>,
      );
      final l14 = QaidaLesson.fromJson(
        jsonDecode(
          File('assets/qaida/noorani/lesson_14.json').readAsStringSync(),
        ) as Map<String, dynamic>,
      );

      expect(l13.lessonId, 'noorani_l13');
      expect(l13.items.length, 11);

      expect(l14.lessonId, 'noorani_l14');
      expect(l14.items.length, 56);
    });
  });

  group('Font Hygiene & Script Helper', () {
    test('No broken font names remain in lib/', () {
      final libDir = Directory('lib');
      expect(libDir.existsSync(), isTrue);

      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.dart')) {
          final content = entity.readAsStringSync();
          expect(
            content.contains('Noorehuda'),
            isFalse,
            reason: 'Unregistered font Noorehuda found in ${entity.path}',
          );
          expect(
            content.contains('UthmanicHafs'),
            isFalse,
            reason: 'Unregistered font UthmanicHafs found in ${entity.path}',
          );
        }
      }
    });

    test('qaidaArabicFontFamily returns registered pubspec fonts', () {
      expect(qaidaArabicFontFamily('indopak'), 'IndopakNastaleeq');
      expect(qaidaArabicFontFamily('uthmani'), 'QPC_Hafs');
      expect(qaidaArabicFontFamily('other'), 'QPC_Hafs');
    });

    test('qaidaArabicText selects script matching scriptType', () {
      final lesson = QaidaLesson.fromJson(
        jsonDecode(
          File('assets/qaida/noorani/lesson_01.json').readAsStringSync(),
        ) as Map<String, dynamic>,
      );
      final item = lesson.items.first;
      expect(qaidaArabicText(item, 'indopak'), item.arabicIndopak);
      expect(qaidaArabicText(item, 'uthmani'), item.arabicUthmani);
    });

    test('stripArabicDiacritics removes harakat and tajweed marks', () {
      expect(stripArabicDiacritics('بَ'), 'ب');
      expect(stripArabicDiacritics('قْ'), 'ق');
      expect(stripArabicDiacritics('مُحَمَّدٌ'), 'محمد');
      expect(stripArabicDiacritics('  رَّ  '), 'ر');
    });

    test('isHeavyArabicLetter identifies all 7 heavy letters', () {
      for (final letter in ['خ', 'ص', 'ض', 'ط', 'ظ', 'غ', 'ق', 'قَ', 'طْ']) {
        expect(isHeavyArabicLetter(letter), isTrue, reason: letter);
      }
      for (final letter in ['ب', 'ت', 'س', 'ج', 'م', 'ن']) {
        expect(isHeavyArabicLetter(letter), isFalse, reason: letter);
      }
    });

    test('isQalqalahArabicLetter identifies all 5 qalqalah letters', () {
      for (final letter in ['ق', 'ط', 'ب', 'ج', 'د', 'بْ', 'قْ']) {
        expect(isQalqalahArabicLetter(letter), isTrue, reason: letter);
      }
      for (final letter in ['ت', 'س', 'ع', 'م', 'ر', 'خ']) {
        expect(isQalqalahArabicLetter(letter), isFalse, reason: letter);
      }
    });
  });

  group('Bangla Pronunciation & Makhraj Consistency', () {
    test('Single letter names and Halq makhraj match Bangla Noorani standard', () {
      for (final path in [
        'assets/qaida/noorani/lesson_01.json',
        'assets/qaida/nadiatul/lesson_01.json',
      ]) {
        final lesson = QaidaLesson.fromJson(
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>,
        );
        final byArabic = {
          for (final item in lesson.items) item.arabicIndopak.trim(): item,
        };

        expect(byArabic['خ']?.transliterationBn, 'খ', reason: path);
        expect(byArabic['ق']?.transliterationBn, 'ক্বফ', reason: path);
        expect(byArabic['ص']?.transliterationBn, 'ছোয়াদ', reason: path);
        expect(byArabic['ض']?.transliterationBn, 'দ্বোয়াদ', reason: path);
        expect(byArabic['ط']?.transliterationBn, 'ত্বোয়া', reason: path);
        expect(byArabic['ظ']?.transliterationBn, 'যোয়া', reason: path);

        expect(
          byArabic['ء']?.makhraj?.titleBn.contains('হলকের শুরু'),
          isTrue,
          reason: '$path ء makhraj',
        );
        expect(
          byArabic['ه']?.makhraj?.titleBn.contains('হলকের শুরু'),
          isTrue,
          reason: '$path ه makhraj',
        );
        expect(
          byArabic['غ']?.makhraj?.titleBn.contains('হলকের শেষ'),
          isTrue,
          reason: '$path غ makhraj',
        );
        expect(
          byArabic['خ']?.makhraj?.titleBn.contains('হলকের শেষ'),
          isTrue,
          reason: '$path خ makhraj',
        );
      }

      final tracingByArabic = {
        for (final item in LetterTracingScreen.defaultAlphabetItems)
          item.arabicIndopak.trim(): item.transliterationBn,
      };
      expect(tracingByArabic['خ'], 'খ');
      expect(tracingByArabic['ق'], 'ক্বফ');
      expect(tracingByArabic['ص'], 'ছোয়াদ');
      expect(tracingByArabic['ض'], 'দ্বোয়াদ');
      expect(tracingByArabic['ظ'], 'যোয়া');
      expect(tracingByArabic['ه'], 'গোল হা');
    });

    test('Zero deprecated or corrupted Bangla transliteration tokens across all 32 JSONs and MakhrajPresets', () {
      const forbiddenTokens = [
        'দ্দদ',
        'ছোয়ি',
        'ছোয়ু',
        'দ্বোয়ি',
        'দ্বোয়ু',
        'যোয়ি',
        'যোয়ু',
        'ছোয়ামাদ',
        'ছোয়াদ্-',
        'উন্ন',
        'ক্বাফ',
      ];

      for (final track in ['noorani', 'nadiatul']) {
        final total = track == 'noorani' ? 14 : 18;
        for (int i = 1; i <= total; i++) {
          final fileName = 'lesson_${i.toString().padLeft(2, '0')}.json';
          final raw = File('assets/qaida/$track/$fileName').readAsStringSync();
          for (final tok in forbiddenTokens) {
            expect(
              raw.contains(tok),
              isFalse,
              reason: '$track/$fileName must not contain "$tok"',
            );
          }
        }
      }

      for (final preset in MakhrajPreset.authentic17Presets) {
        final combined = '${preset.titleBn} ${preset.guideBn}';
        for (final tok in forbiddenTokens) {
          expect(
            combined.contains(tok),
            isFalse,
            reason: 'MakhrajPreset ${preset.id} must not contain "$tok"',
          );
        }
        expect(combined.contains('ছ্বদ'), isFalse);
      }
    });
  });
}
