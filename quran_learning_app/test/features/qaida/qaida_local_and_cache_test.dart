import "dart:io";

import "package:flutter_test/flutter_test.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/entities/learning_stats.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/sabak_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/student_profile.dart";

void main() {
  group("Local Data Models & Helpers", () {
    test("BanglaNumeralHelper converts ASCII digits to Bangla numerals", () {
      expect(BanglaNumeralHelper.toBanglaDigits(0), "০");
      expect(BanglaNumeralHelper.toBanglaDigits(14), "১৪");
      expect(BanglaNumeralHelper.toBanglaDigits("09/29"), "০৯/২৯");
    });

    test("tajweedColorForTag maps rules to harmonious Mushaf ink colors", () {
      const p = AppPalette.light;
      expect(tajweedColorForTag("heavy", p), p.tajweedHeavy);
      expect(tajweedColorForTag("qalqalah", p), p.tajweedQalqalah);
      expect(tajweedColorForTag("ghunnah", p), p.tajweedGhunnah);
      expect(tajweedColorForTag("madd", p), p.tajweedMadd);
      expect(tajweedColorForTag("ikhfa", p), p.tajweedIkhfa);
      expect(tajweedColorForTag("none", p), p.ink);
    });

    test("LearningStats tracks daily streaks and resets on missed day", () {
      final day1 = DateTime(2026, 11, 20);
      final day2 = DateTime(2026, 11, 21);
      final day4 = DateTime(2026, 11, 23);

      var stats = const LearningStats().recordPractice(now: day1);
      expect(stats.streakDays, 1);
      expect(stats.todayPracticedCount, 1);

      stats = stats.recordPractice(now: day1, itemsIncrement: 3);
      expect(stats.streakDays, 1);
      expect(stats.todayPracticedCount, 4);

      stats = stats.recordPractice(now: day2, completedQuiz: true);
      expect(stats.streakDays, 2);
      expect(stats.todayPracticedCount, 1);
      expect(stats.totalQuizzesCompleted, 1);

      final normalizedAfterGap = stats.normalizedForDate(day4);
      expect(normalizedAfterGap.streakDays, 0);
      expect(normalizedAfterGap.todayPracticedCount, 0);
    });

    test("StudentProfile and SabakEntry serialize cleanly", () {
      const profile = StudentProfile(
        id: "st_1",
        name: "আব্দুল্লাহ",
        trackId: "noorani",
        currentLessonId: "noorani_l03",
        masteredItemIds: ["noorani_l01::i01"],
        revisionItemIds: ["noorani_l02::i05"],
        createdAt: 1000,
        updatedAt: 2000,
      );
      final roundTrip = StudentProfile.fromJson(profile.toJson());
      expect(roundTrip.name, "আব্দুল্লাহ");
      expect(roundTrip.masteredItemIds, ["noorani_l01::i01"]);
      expect(roundTrip.revisionItemIds, ["noorani_l02::i05"]);

      const sabak = SabakEntry(
        id: "sb_1",
        studentId: "st_1",
        lessonId: "noorani_l03",
        lessonTitleBn: "মাখরাজের অনুশীলন",
        rating: 5,
        notes: "সুন্দর তিলাওয়াত",
        createdAt: 3000,
      );
      final sabakRoundTrip = SabakEntry.fromJson(sabak.toJson());
      expect(sabakRoundTrip.rating, 5);
      expect(sabakRoundTrip.notes, "সুন্দর তিলাওয়াত");
    });
  });

  group("QaidaAudioCacheDataSource Disk Isolation & Priority", () {
    late Directory tempDir;
    late QaidaAudioCacheDataSource cacheDs;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp("qaida_audio_test_");
      cacheDs = QaidaAudioCacheDataSource()..setBasePathForTest(tempDir.path);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test("Local recording takes priority over cached remote file and survives cache clear", () async {
      final srcRemote = File("${tempDir.path}/src_remote.m4a")
        ..writeAsBytesSync([1, 2, 3, 4]);
      final srcLocal = File("${tempDir.path}/src_local.m4a")
        ..writeAsBytesSync([9, 8, 7, 6, 5]);

      await cacheDs.seedCacheFromFile(
        trackId: "nadiatul",
        lessonId: "nadiatul_l01",
        itemId: "item_01",
        version: 2,
        sourceFile: srcRemote,
      );

      final cachedOnly = await cacheDs.resolvePlayableFile(
        trackId: "nadiatul",
        lessonId: "nadiatul_l01",
        itemId: "item_01",
        version: 2,
      );
      expect(cachedOnly, isNotNull);
      expect(cachedOnly!.readAsBytesSync(), [1, 2, 3, 4]);

      // Save local teacher recording
      await cacheDs.saveLocalRecording(
        trackId: "nadiatul",
        lessonId: "nadiatul_l01",
        itemId: "item_01",
        sourceFile: srcLocal,
      );

      final resolved = await cacheDs.resolvePlayableFile(
        trackId: "nadiatul",
        lessonId: "nadiatul_l01",
        itemId: "item_01",
        version: 2,
      );
      expect(resolved, isNotNull);
      expect(resolved!.readAsBytesSync(), [9, 8, 7, 6, 5]);

      final status = await cacheDs.getLessonCacheStatus(
        trackId: "nadiatul",
        lessonId: "nadiatul_l01",
        itemIds: const ["item_01", "item_02"],
        manifest: const {
          "item_01": QaidaAudioEntry(
            storageKey: "k",
            url: "https://example.com/item_01.m4a",
            version: 2,
          ),
        },
      );
      expect(status.cachedCount, 1);
      expect(status.localRecordingCount, 1);

      // Clear remote cache must preserve local teacher recordings
      await cacheDs.clearAllRemoteCache();
      expect(await cacheDs.getTotalRemoteCacheBytes(), 0);
      expect(
        await cacheDs.hasLocalRecording(
          trackId: "nadiatul",
          lessonId: "nadiatul_l01",
          itemId: "item_01",
        ),
        isTrue,
      );
    });
  });

  group("Quiz-Verified Mastery vs Practice Counts", () {
    late Directory hiveDir;
    late QaidaProgressHiveDataSource hiveDs;

    setUp(() async {
      hiveDir = await Directory.systemTemp.createTemp("qaida_mastery_test_");
      Hive.init(hiveDir.path);
      hiveDs = QaidaProgressHiveDataSource();
      await hiveDs.ensureBoxesOpen();
    });

    tearDown(() async {
      await Hive.close();
      if (await hiveDir.exists()) {
        await hiveDir.delete(recursive: true);
      }
    });

    test("Practice taps increment practiceCounts without marking completedItemIds; quiz pass promotes mastered items", () async {
      final counts = await hiveDs.incrementItemPracticeCount("noorani_l01", "i01");
      expect(counts["i01"], 1);
      final beforeQuiz = await hiveDs.getLessonProgress("noorani_l01");
      expect(beforeQuiz?.completedItemIds ?? const [], isEmpty);

      await hiveDs.recordQuizResult(
        lessonId: "noorani_l01",
        score: 80,
        stars: 2,
        masteredItems: const ["i01"],
        weakItems: const ["i02"],
      );

      final afterQuiz = await hiveDs.getLessonProgress("noorani_l01");
      expect(afterQuiz?.completedItemIds, contains("i01"));
      expect(afterQuiz?.weakItemIds, contains("i02"));
      expect(afterQuiz?.completedItemIds, isNot(contains("i02")));
    });
  });
}
