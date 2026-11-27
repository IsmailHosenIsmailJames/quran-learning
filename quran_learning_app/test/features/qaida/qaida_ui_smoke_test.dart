import "dart:io";

import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:get_it/get_it.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/theme/app_theme.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_teacher_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/classroom_board_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/letter_tracing_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/makhraj_atlas_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/makhraj_detail_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/qaida_playback_bar.dart";

class _FakeHostBridge implements QaidaHostBridge {
  @override
  String? get currentUserEmail => null;

  @override
  Stream<String?> get currentUserEmailStream => const Stream.empty();

  @override
  String? get currentUserId => "test";

  @override
  Future<String?> getFirebaseIdToken([bool forceRefresh = false]) async => null;

  @override
  bool get isExternalAudioPlaying => false;

  @override
  Future<void> pauseExternalAudio() async {}

  @override
  Future<void> setActiveQariEmail(String? email) async {}
}

void main() {
  late Directory hiveTempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    hiveTempDir = await Directory.systemTemp.createTemp("qaida_ui_test_");
    Hive.init(hiveTempDir.path);

    final getIt = GetIt.instance;
    if (!getIt.isRegistered<QaidaProgressHiveDataSource>()) {
      final hiveDs = QaidaProgressHiveDataSource();
      await hiveDs.ensureBoxesOpen();
      final cacheDs = QaidaAudioCacheDataSource()
        ..setBasePathForTest("${hiveTempDir.path}/audio");
      final bridge = _FakeHostBridge();
      final engine = QaidaAudioEngine(bridge, cacheDs);
      final prefs = AppPreferencesCubit(hiveDs, engine);
      final teacherDs = QaidaTeacherLocalDataSource();
      await teacherDs.ensureBoxesOpen();

      getIt.registerSingleton<QaidaProgressHiveDataSource>(hiveDs);
      getIt.registerSingleton<QaidaAudioCacheDataSource>(cacheDs);
      getIt.registerSingleton<QaidaHostBridge>(bridge);
      getIt.registerSingleton<QaidaAudioEngine>(engine);
      getIt.registerSingleton<AppPreferencesCubit>(prefs);
      getIt.registerSingleton<QaidaTeacherLocalDataSource>(teacherDs);
    }
  });

  tearDownAll(() async {
    await Hive.close();
    if (await hiveTempDir.exists()) {
      await hiveTempDir.delete(recursive: true);
    }
  });

  test("Codebase hygiene: zero forbidden words or Firebase/Toast imports remain in lib/", () {
    final libDir = Directory("lib");
    expect(libDir.existsSync(), isTrue);

    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith(".dart")) {
        final content = entity.readAsStringSync();
        expect(
          content.contains("ড্রিল"),
          isFalse,
          reason: "Forbidden word ড্রিল found in ${entity.path}",
        );
        expect(
          content.contains("বউন্স"),
          isFalse,
          reason: "Forbidden word বউন্স found in ${entity.path}",
        );
        expect(
          content.contains("Fluttertoast"),
          isFalse,
          reason: "Fluttertoast found in ${entity.path}",
        );
        expect(
          content.contains("firebase_database"),
          isFalse,
          reason: "firebase_database found in ${entity.path}",
        );
        expect(
          content.contains("firebase_auth"),
          isFalse,
          reason: "firebase_auth found in ${entity.path}",
        );
        if (!entity.path.endsWith("firebase_options.dart")) {
          expect(
            content.contains("firebase_core"),
            isFalse,
            reason: "firebase_core found in ${entity.path}",
          );
        }
        expect(
          content.contains("md.ismailhosenismailjames@gmail.com"),
          isFalse,
          reason: "Hardcoded personal email found in ${entity.path}",
        );
      }
    }
  });

  testWidgets("AppTheme light & dark themes expose AppPalette extension", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: Builder(
          builder: (ctx) {
            final p = ctx.palette;
            return Scaffold(
              backgroundColor: p.canvas,
              body: Text("Mushaf", style: TextStyle(color: p.emerald)),
            );
          },
        ),
      ),
    );
    expect(find.text("Mushaf"), findsOneWidget);
  });

  testWidgets("MakhrajAtlasScreen displays 17 Makhraj cards and switches to Tajweed tab", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MakhrajAtlasScreen(),
      ),
    );

    expect(find.text("মাখরাজ ও তাজবীদ নির্দেশিকা"), findsOneWidget);
    expect(find.text("৫টি মূল মাখরাজ অঞ্চল"), findsOneWidget);

    await tester.tap(find.text("তাজবীদ সারসংক্ষেপ"));
    await tester.pumpAndSettle();

    expect(find.text("৭টি মোটা (ইস্তিলা) হরফ"), findsOneWidget);
    expect(find.text("৫টি ক্বলক্বলাহ হরফ"), findsOneWidget);
  });

  testWidgets("LetterTracingScreen renders alphabet items and navigates next", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LetterTracingScreen(
          items: LetterTracingScreen.defaultAlphabetItems,
        ),
      ),
    );

    expect(find.text("আলিফ (Alif)"), findsOneWidget);
    await tester.tap(find.text("পরবর্তী"));
    await tester.pumpAndSettle();
    expect(find.text("বা (Baa)"), findsOneWidget);
  });

  testWidgets("ClassroomBoardScreen presents lesson items and toggles chalkboard mode", (tester) async {
    const lesson = QaidaLesson(
      lessonId: "noorani_l01",
      trackId: "noorani",
      order: 1,
      titleEn: "Letters",
      titleBn: "একক হরফ",
      items: [
        QaidaItem(
          itemId: "i1",
          arabicIndopak: "ا",
          arabicUthmani: "ا",
          transliterationEn: "Alif",
          transliterationBn: "আলিফ",
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "i2",
          arabicIndopak: "ب",
          arabicUthmani: "ب",
          transliterationEn: "Baa",
          transliterationBn: "বা",
          displayOrder: 2,
        ),
      ],
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: GetIt.instance<AppPreferencesCubit>(),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ClassroomBoardScreen(lesson: lesson, manifest: {}),
        ),
      ),
    );

    expect(find.text("আলিফ  ·  Alif"), findsOneWidget);
    await tester.tap(find.text("পরবর্তী"));
    await tester.pumpAndSettle();
    expect(find.text("বা  ·  Baa"), findsOneWidget);

    await tester.tap(find.byTooltip("ব্ল্যাকবোর্ড মোড"));
    await tester.pumpAndSettle();
    expect(find.byTooltip("কাগজ বোর্ড"), findsOneWidget);
  });

  testWidgets("MakhrajDetailSheet shows side-by-side Qari and Student voice compare controls", (tester) async {
    int playCalls = 0;
    const item = QaidaItem(
      itemId: "i1",
      arabicIndopak: "ق",
      arabicUthmani: "ق",
      transliterationEn: "Qaaf",
      transliterationBn: "ক্বফ",
      displayOrder: 1,
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: GetIt.instance<AppPreferencesCubit>(),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MakhrajDetailSheet(
              item: item,
              scriptType: "indopak",
              onPlayAudio: () => playCalls++,
            ),
          ),
        ),
      ),
    );

    expect(find.text("ক্বারীর কণ্ঠ"), findsOneWidget);
    expect(find.text("নিজে বলুন"), findsOneWidget);

    await tester.tap(find.text("ক্বারীর কণ্ঠ"));
    await tester.pump();
    expect(playCalls, 1);
  });

  testWidgets("QaidaPlaybackBar renders without overflow at 320px width", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          bottomNavigationBar: SizedBox(
            width: 320,
            child: QaidaPlaybackBar(
              isSequencePlaying: false,
              speed: 1.0,
              repeatCount: 1,
              onToggleAutoPlay: () {},
              onSpeedChanged: (_) {},
              onRepeatCountChanged: (_) {},
              onStartQuizTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text("ধারাবাহিক"), findsOneWidget);
    expect(find.text("কুইজ"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
