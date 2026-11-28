import "dart:io";

import "dart:math";

import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:get_it/get_it.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/theme/app_theme.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_teacher_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/google_teacher_auth_service.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/data/services/quiz_sound_effects_service.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/entities/student_profile.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/save_lesson_progress_usecase.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_state.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_home_state.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/app_shell_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/classroom_board_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_quiz_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/letter_tracing_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/makhraj_atlas_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_admin_dashboard_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/teacher_students_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_quiz_generator.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_adaptive_grid.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_compound_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_page_grid_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/makhraj_detail_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/teacher_profile_setup_dialog.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/qaida_playback_bar.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/quiz/qaida_quiz_question_bodies.dart";

class _StubLessonCubit extends Cubit<QaidaLessonState>
    implements QaidaLessonCubit {
  _StubLessonCubit() : super(const QaidaLessonState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubAdminCubit extends Cubit<QaidaAdminState>
    implements QaidaAdminCubit {
  _StubAdminCubit() : super(const QaidaAdminState());

  @override
  Future<void> loadCoverageStats(
    List<QaidaLesson> lessons, {
    String? trackId,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubHomeCubit extends Cubit<QaidaHomeState> implements QaidaHomeCubit {
  _StubHomeCubit() : super(const QaidaHomeState(isLoading: false));

  @override
  Future<void> loadHomeData() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeQaidaRepo implements IQaidaRepository {
  @override
  Future<void> recordQuizResult({
    required String lessonId,
    required int score,
    required int stars,
    List<String>? weakItems,
    List<String>? masteredItems,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

QaidaQuizCubit _createTestQuizCubit() {
  final hiveDs = GetIt.instance<QaidaProgressHiveDataSource>();
  final engine = GetIt.instance<QaidaAudioEngine>();
  return QaidaQuizCubit(
    engine,
    SaveLessonProgressUseCase(_FakeQaidaRepo()),
    hiveDs,
    QuizSoundEffectsService(hiveDs),
  );
}

class _FakeHostBridge implements QaidaHostBridge {
  @override
  String? get currentUserEmail => null;

  @override
  Stream<String?> get currentUserEmailStream => const Stream.empty();

  @override
  String? get currentUserId => "test";

  @override
  String? get cloudSessionToken => null;

  @override
  Future<void> setCloudSessionToken(String? token) async {}

  @override
  Future<String?> getFirebaseIdToken([bool forceRefresh = false]) async => null;

  @override
  bool get isExternalAudioPlaying => false;

  @override
  Future<void> pauseExternalAudio() async {}

  @override
  Future<void> setActiveQariEmail(String? email) async {}
}

class _InMemoryTeacherLocalDs extends QaidaTeacherLocalDataSource {
  final List<StudentProfile> _students = [];

  @override
  Future<void> ensureBoxesOpen() async {}

  @override
  Future<List<StudentProfile>> getStudents() async => List.unmodifiable(_students);

  @override
  Future<StudentProfile> saveStudent(StudentProfile profile) async {
    _students.removeWhere((s) => s.id == profile.id);
    _students.insert(0, profile);
    return profile;
  }
}

class _UiSmokeProgressHiveDs extends QaidaProgressHiveDataSource {
  String? _teacherName;
  final Set<String> _confirmedEmails = {};

  @override
  String? getActiveTeacherNameSync() => _teacherName;

  @override
  Future<void> setActiveTeacherName(String? name) async {
    _teacherName = (name == null || name.trim().isEmpty) ? null : name.trim();
  }

  @override
  bool hasConfirmedTeacherNameSync(String email) =>
      _confirmedEmails.contains(email.trim().toLowerCase());

  @override
  Future<void> markTeacherNameConfirmed(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.isNotEmpty) _confirmedEmails.add(clean);
  }
}

void main() {
  late Directory hiveTempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    hiveTempDir = await Directory.systemTemp.createTemp("qaida_ui_test_");
    Hive.init(hiveTempDir.path);

    final getIt = GetIt.instance;
    if (!getIt.isRegistered<QaidaProgressHiveDataSource>()) {
      final hiveDs = _UiSmokeProgressHiveDs();
      await hiveDs.ensureBoxesOpen();
      final cacheDs = QaidaAudioCacheDataSource()
        ..setBasePathForTest("${hiveTempDir.path}/audio");
      final bridge = _FakeHostBridge();
      final engine = QaidaAudioEngine(bridge, cacheDs);
      final prefs = AppPreferencesCubit(hiveDs, engine);
      final teacherDs = _InMemoryTeacherLocalDs();
      await teacherDs.ensureBoxesOpen();

      getIt.registerSingleton<QaidaProgressHiveDataSource>(hiveDs);
      getIt.registerSingleton<QaidaAudioCacheDataSource>(cacheDs);
      getIt.registerSingleton<QaidaCurriculumLocalDataSource>(
        QaidaCurriculumLocalDataSource(),
      );
      getIt.registerSingleton<QaidaManifestRemoteDataSource>(
        QaidaManifestRemoteDataSource(),
      );
      getIt.registerSingleton<IQaidaRepository>(_FakeQaidaRepo());
      getIt.registerFactory<QaidaHomeCubit>(() => _StubHomeCubit());
      getIt.registerFactory<QaidaAdminCubit>(() => _StubAdminCubit());
      getIt.registerFactory<QaidaQuizCubit>(() => _createTestQuizCubit());
      getIt.registerSingleton<QaidaHostBridge>(bridge);
      getIt.registerSingleton<QaidaAudioEngine>(engine);
      getIt.registerSingleton<AppPreferencesCubit>(prefs);
      getIt.registerSingleton<QaidaTeacherLocalDataSource>(teacherDs);
    }
  });

  tearDownAll(() async {
    AppStrings.setCurrentLanguage("en");
    await Hive.close();
    if (await hiveTempDir.exists()) {
      await hiveTempDir.delete(recursive: true);
    }
  });

  setUp(() {
    // Existing smoke suite verifies legacy Bangla labels via AppStrings.current.
    AppStrings.setCurrentLanguage("bn");
  });

  tearDown(() {
    AppStrings.setCurrentLanguage("en");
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

  testWidgets("MakhrajAtlasScreen displays 17 Makhraj cards, interactive filters, lookup, and 8 Tajweed cards at 360px", (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.reset());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MakhrajAtlasScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text("মাখরাজ ও তাজবীদ নির্দেশিকা"), findsOneWidget);
    expect(find.text("৫টি মূল মাখরাজ অঞ্চল"), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    // Clean pure Arabic pill without mixed Bangla RTL inversion
    expect(find.text("মদ্দের হরফ (ا, و, ى)"), findsNothing);
    expect(find.text("ا"), findsOneWidget);

    // Legend pill updates dynamic diagram card
    await tester.tap(find.text("২ হলক"));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text("হলক — কণ্ঠনালী (৩টি)"), findsOneWidget);

    // Reset back to all, then use zone filter
    await tester.tap(find.text("সব ১৭টি"));
    await tester.pumpAndSettle();
    expect(find.text("৫টি মূল মাখরাজ অঞ্চল"), findsOneWidget);

    // Zone filter updates dynamic diagram card
    final halqFinder = find.text("হলক (কণ্ঠনালী)").first;
    await tester.ensureVisible(halqFinder);
    await tester.pumpAndSettle();
    await tester.tap(halqFinder);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text("হলক — কণ্ঠনালী (৩টি)"), findsOneWidget);

    // Quick Letter Lookup finds specific letter Makhraj (ض -> মাখরাজ ৮)
    final lookupFinder = find.text("হরফ খুঁজুন");
    await tester.ensureVisible(lookupFinder);
    await tester.pumpAndSettle();
    await tester.tap(lookupFinder);
    await tester.pumpAndSettle();
    final daadFinder = find.text("ض").first;
    await tester.ensureVisible(daadFinder);
    await tester.pumpAndSettle();
    await tester.tap(daadFinder);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text("মাখরাজ ৮: জিহ্বার গোড়ার কিনারা"), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
    await tester.pumpAndSettle();
    final tajweedTabFinder = find.text("তাজবীদ সারসংক্ষেপ");
    await tester.ensureVisible(tajweedTabFinder);
    await tester.pumpAndSettle();
    await tester.tap(tajweedTabFinder);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text("৭টি মোটা (ইস্তিলা) হরফ"), findsOneWidget);
    expect(find.text("৫টি ক্বলক্বলাহ হরফ"), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text("ওয়াকফ (থামার) মূল চিহ্নসমূহ"),
      200,
    );
    expect(find.text("ওয়াকফ (থামার) মূল চিহ্নসমূহ"), findsOneWidget);
  });

  testWidgets("LetterTracingScreen renders alphabet items, navigates next, and supports quick jump", (tester) async {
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

    await tester.tap(find.text("২ / ২৯"));
    await tester.pumpAndSettle();
    expect(find.text("হরফ বাছাই করুন"), findsOneWidget);
    await tester.tap(find.text("খ").first);
    await tester.pumpAndSettle();
    expect(find.text("খ (Khaa)"), findsOneWidget);
  });

  testWidgets("AppShellScreen adapts between NavigationRail on desktop and NavigationBar on mobile", (tester) async {
    final prefs = GetIt.instance<AppPreferencesCubit>();

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.reset());

    await tester.pumpWidget(
      BlocProvider<AppPreferencesCubit>.value(
        value: prefs,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AppShellScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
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

  test("QaidaAdaptiveLayoutEngine widens dense Madd items and packs rows within gridUnits", () {
    const double availableWidth = 340.0;
    const int maxCols = 3;
    final gridUnits = QaidaAdaptiveLayoutEngine.gridSpecForMaxCols(maxCols).gridUnits;
    const arabicStyle = TextStyle(fontSize: 28, height: 1.45);
    const translitStyle = TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600);

    final denseSpan = QaidaAdaptiveLayoutEngine.resolveRequiredSpan(
      availableWidth: availableWidth,
      maxCols: maxCols,
      crossAxisSpacing: 10,
      tileHorizontalPadding: 20,
      arabicText: "بَ بَا بِ بِيْ بُ بُوْ",
      arabicStyle: arabicStyle,
      transliterationText: "বা - বা-আ / বি - বি-ই / বু - বু-উ",
      transliterationStyle: translitStyle,
      textScaler: TextScaler.noScaling,
    );

    final shortSpan = QaidaAdaptiveLayoutEngine.resolveRequiredSpan(
      availableWidth: availableWidth,
      maxCols: maxCols,
      crossAxisSpacing: 10,
      tileHorizontalPadding: 20,
      arabicText: "بَا",
      arabicStyle: arabicStyle,
      transliterationText: "বা",
      transliterationStyle: translitStyle,
      textScaler: TextScaler.noScaling,
    );

    expect(denseSpan, equals(gridUnits));
    expect(shortSpan, equals(2));

    final rows = QaidaAdaptiveLayoutEngine.packRows<String>(
      entries: [
        QaidaAdaptiveEntry(item: "dense", span: denseSpan),
        QaidaAdaptiveEntry(item: "s1", span: shortSpan),
        QaidaAdaptiveEntry(item: "s2", span: shortSpan),
        QaidaAdaptiveEntry(item: "s3", span: shortSpan),
      ],
      gridUnits: gridUnits,
    );

    expect(rows.length, equals(2));
    for (final row in rows) {
      final rowSum = row.fold<int>(0, (sum, e) => sum + e.span);
      expect(rowSum, lessThanOrEqualTo(gridUnits));
    }
  });

  testWidgets("QaidaPageGridView renders dense Madd card full-width and short cards compactly at 360px", (tester) async {
    const denseArabic = "بَ بَا بِ بِيْ بُ بُوْ";
    const denseBangla = "বা - বা-আ / বি - বি-ই / বু - বু-উ";
    const shortArabic = "قَالَ";
    const shortBangla = "ক্বা-লা";

    const lesson = QaidaLesson(
      lessonId: "nadiatul_l10",
      trackId: "nadiatul",
      order: 10,
      lessonType: "madd_leen_meter",
      gridColumns: 2,
      titleEn: "Madd",
      titleBn: "মাদের হরফ",
      items: [
        QaidaItem(
          itemId: "i_dense",
          arabicIndopak: denseArabic,
          arabicUthmani: denseArabic,
          transliterationEn: "ba baa bi bii bu buu",
          transliterationBn: denseBangla,
          vowelCategory: "madd_letter",
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "i_short_1",
          arabicIndopak: shortArabic,
          arabicUthmani: shortArabic,
          transliterationEn: "qaala",
          transliterationBn: shortBangla,
          vowelCategory: "word_practice",
          displayOrder: 2,
        ),
        QaidaItem(
          itemId: "i_short_2",
          arabicIndopak: "كَانَ",
          arabicUthmani: "كَانَ",
          transliterationEn: "kaana",
          transliterationBn: "কা-না",
          vowelCategory: "word_practice",
          displayOrder: 3,
        ),
        QaidaItem(
          itemId: "i_short_3",
          arabicIndopak: "فِيْهِ",
          arabicUthmani: "فِيْهِ",
          transliterationEn: "fiihi",
          transliterationBn: "ফী-হি",
          vowelCategory: "word_practice",
          displayOrder: 4,
        ),
      ],
    );

    final state = const QaidaLessonState(
      lesson: lesson,
      isLoading: false,
    );
    final config = LessonViewConfig(
      lesson: lesson,
      state: state,
      cubit: _StubLessonCubit(),
      adminCubit: _StubAdminCubit(),
      isStudioMode: false,
      showMissingOnly: false,
      onItemTap: (_) {},
      onItemLongPress: (_) {},
      onAdminRecordTap: (_) {},
    );

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.reset());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: QaidaPageGridView(config: config),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(denseArabic), findsOneWidget);
    expect(find.text(shortArabic), findsOneWidget);

    final denseCardFinder = find.ancestor(
      of: find.text(denseArabic),
      matching: find.byType(InkWell),
    ).first;
    final shortCardFinder = find.ancestor(
      of: find.text(shortArabic),
      matching: find.byType(InkWell),
    ).first;

    final denseSize = tester.getSize(denseCardFinder);
    final shortSize = tester.getSize(shortCardFinder);
    expect(denseSize.width, greaterThan(shortSize.width * 2));

    final banglaWidget = tester.widget<Text>(find.text(denseBangla));
    expect(banglaWidget.textDirection, TextDirection.ltr);
  });

  testWidgets("QaidaCompoundView hides redundant single-category chip and toggles বিশ্লেষণ at 360px", (tester) async {
    const lesson = QaidaLesson(
      lessonId: "nadiatul_l03",
      trackId: "nadiatul",
      order: 3,
      lessonType: "compound_deconstruction",
      gridColumns: 3,
      titleEn: "Two-letter Murakkab",
      titleBn: "দুই হরফের মুরাক্কাব",
      items: [
        QaidaItem(
          itemId: "m1",
          arabicIndopak: "با",
          arabicUthmani: "با",
          transliterationEn: "Ba-Alif",
          transliterationBn: "বা-আলিফ",
          vowelCategory: "two_letter",
          breakdownComponents: ["ب", "ا"],
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "m2",
          arabicIndopak: "حب",
          arabicUthmani: "حب",
          transliterationEn: "Ha-Ba",
          transliterationBn: "হা-বা",
          vowelCategory: "two_letter",
          breakdownComponents: ["ح", "ب"],
          displayOrder: 2,
        ),
      ],
    );

    final state = const QaidaLessonState(
      lesson: lesson,
      isLoading: false,
    );
    final config = LessonViewConfig(
      lesson: lesson,
      state: state,
      cubit: _StubLessonCubit(),
      adminCubit: _StubAdminCubit(),
      isStudioMode: false,
      showMissingOnly: false,
      onItemTap: (_) {},
      onItemLongPress: (_) {},
      onAdminRecordTap: (_) {},
    );

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.reset());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: QaidaCompoundView(config: config),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text("২ হরফ"), findsNothing);
    expect(find.text("বিশ্লেষণ"), findsOneWidget);
    expect(find.text("ا"), findsOneWidget);

    await tester.tap(find.text("বিশ্লেষণ"));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text("ا"), findsNothing);
  });

  group("QaidaQuizGenerator", () {
    test("pickSmartDistractors matches vowelCategory and confusable groups", () {
      const target = QaidaItem(
        itemId: "m1",
        arabicIndopak: "بَ بَا بِ بِيْ بُ بُوْ",
        arabicUthmani: "بَ بَا بِ بِيْ بُ بُوْ",
        transliterationEn: "ba",
        transliterationBn: "বা-র মাদ",
        vowelCategory: "madd_letter",
        displayOrder: 1,
      );
      const all = [
        target,
        QaidaItem(
          itemId: "m2",
          arabicIndopak: "تَ تَا تِ تِيْ تُ تُوْ",
          arabicUthmani: "تَ تَا تِ تِيْ تُ تُوْ",
          transliterationEn: "ta",
          transliterationBn: "তা-র মাদ",
          vowelCategory: "madd_letter",
          displayOrder: 2,
        ),
        QaidaItem(
          itemId: "m3",
          arabicIndopak: "ثَ ثَا ثِ ثِيْ ثُ ثُوْ",
          arabicUthmani: "ثَ ثَا ثِ ثِيْ ثُ ثُوْ",
          transliterationEn: "tha",
          transliterationBn: "ছা-র মাদ",
          vowelCategory: "madd_letter",
          displayOrder: 3,
        ),
        QaidaItem(
          itemId: "m4",
          arabicIndopak: "جَ جَا جِ جِيْ جُ جُوْ",
          arabicUthmani: "جَ جَا جِ جِيْ جُ جُوْ",
          transliterationEn: "ja",
          transliterationBn: "জা-র মাদ",
          vowelCategory: "madd_letter",
          displayOrder: 4,
        ),
        QaidaItem(
          itemId: "w1",
          arabicIndopak: "قَالَ",
          arabicUthmani: "قَالَ",
          transliterationEn: "qaala",
          transliterationBn: "ক্বা-লা",
          vowelCategory: "word_practice",
          displayOrder: 5,
        ),
      ];

      final distractors = QaidaQuizGenerator.pickSmartDistractors(
        target: target,
        allItems: all,
        count: 3,
        random: Random(7),
      );

      expect(distractors.length, equals(3));
      expect(distractors.every((d) => d.vowelCategory == "madd_letter"), isTrue);
    });

    test("prioritizeTargets places weak items ahead of mastered items", () {
      const items = [
        QaidaItem(
          itemId: "mastered_1",
          arabicIndopak: "ا",
          arabicUthmani: "ا",
          transliterationEn: "Alif",
          transliterationBn: "আলিফ",
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "weak_1",
          arabicIndopak: "ب",
          arabicUthmani: "ب",
          transliterationEn: "Baa",
          transliterationBn: "বা",
          displayOrder: 2,
        ),
        QaidaItem(
          itemId: "new_1",
          arabicIndopak: "ت",
          arabicUthmani: "ت",
          transliterationEn: "Taa",
          transliterationBn: "তা",
          displayOrder: 3,
        ),
      ];

      final picked = QaidaQuizGenerator.prioritizeTargets(
        eligibleItems: items,
        priorWeakIds: {"weak_1"},
        priorMasteredIds: {"mastered_1"},
        maxCount: 2,
        random: Random(1),
      );

      final ids = picked.map((e) => e.itemId).toSet();
      expect(ids, containsAll(["weak_1", "new_1"]));
      expect(ids, isNot(contains("mastered_1")));
    });

    test("generateQuestions produces varied formats in mixed mode", () {
      final items = List.generate(10, (i) {
        final letters = ["ب", "ت", "ث", "ج", "ح", "خ", "د", "ذ", "ر", "ز"];
        final tags = [
          "1_alif",
          "3_alif",
          "4_alif",
          "izhar",
          "idgham",
          "1_alif",
          "3_alif",
          "4_alif",
          "izhar",
          "idgham",
        ];
        return QaidaItem(
          itemId: "mix_$i",
          arabicIndopak: "${letters[i]}ل",
          arabicUthmani: "${letters[i]}ل",
          transliterationEn: "word_$i",
          transliterationBn: "শব্দ-$i",
          tajweedTag: tags[i],
          breakdownComponents: [letters[i], "ل"],
          displayOrder: i + 1,
        );
      });

      final lesson = QaidaLesson(
        lessonId: "mix_test",
        trackId: "nadiatul",
        order: 4,
        titleEn: "Mix",
        titleBn: "মিশ্র",
        items: items,
      );

      final questions = QaidaQuizGenerator.generateQuestions(
        lesson: lesson,
        targetPool: items,
        manifest: const {
          "mix_0": QaidaAudioEntry(storageKey: "k", url: "u", version: 1),
        },
        type: QaidaQuizType.mixed,
        random: Random(42),
      );

      final formats = questions.map((q) => q.format).toSet();
      expect(questions.length, equals(10));
      expect(
        formats,
        containsAll([
          QaidaQuestionFormat.pickArabic,
          QaidaQuestionFormat.pickMeaningOrRule,
          QaidaQuestionFormat.assembleLetters,
          QaidaQuestionFormat.trueFalse,
          QaidaQuestionFormat.matchPairs,
        ]),
      );
    });
  });

  group("Quiz Adaptive & Interactive Widgets", () {
    testWidgets("QuizAdaptiveArabicOptions renders dense Madd options full-width at 360px", (tester) async {
      final cubit = _createTestQuizCubit();
      addTearDown(cubit.close);

      const denseOpts = [
        QaidaItem(
          itemId: "d1",
          arabicIndopak: "فَ فَا فِ فِيْ فُ فُوْ",
          arabicUthmani: "فَ فَا فِ فِيْ فُ فُوْ",
          transliterationEn: "fa",
          transliterationBn: "ফা",
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "d2",
          arabicIndopak: "دَ دَا دِ دِيْ دُ دُوْ",
          arabicUthmani: "دَ دَا دِ دِيْ دُ دُوْ",
          transliterationEn: "da",
          transliterationBn: "দা",
          displayOrder: 2,
        ),
        QaidaItem(
          itemId: "d3",
          arabicIndopak: "قَالَ",
          arabicUthmani: "قَالَ",
          transliterationEn: "qala",
          transliterationBn: "ক্বালা",
          displayOrder: 3,
        ),
        QaidaItem(
          itemId: "d4",
          arabicIndopak: "ظَ ظَا ظِ ظِيْ ظُ ظُوْ",
          arabicUthmani: "ظَ ظَا ظِ ظِيْ ظُ ظُوْ",
          transliterationEn: "za",
          transliterationBn: "যোয়া",
          displayOrder: 4,
        ),
      ];

      final q = QaidaQuizQuestion(
        targetItem: denseOpts.first,
        prompt: "Test",
        options: denseOpts,
        correctItemId: "d1",
      );

      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        BlocProvider<QaidaQuizCubit>.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: QuizAdaptiveArabicOptions(
                  question: q,
                  state: const QaidaQuizState(),
                  scriptType: "indopak",
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final firstCard = find
          .ancestor(
            of: find.text("فَ فَا فِ فِيْ فُ فُوْ"),
            matching: find.byType(InkWell),
          )
          .first;
      expect(tester.getSize(firstCard).width, greaterThan(280));
    });

    testWidgets("QuizAdaptiveArabicOptions renders short single letters in 2x2 grid at 360px", (tester) async {
      final cubit = _createTestQuizCubit();
      addTearDown(cubit.close);

      const shortOpts = [
        QaidaItem(
          itemId: "s1",
          arabicIndopak: "ا",
          arabicUthmani: "ا",
          transliterationEn: "Alif",
          transliterationBn: "আলিফ",
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "s2",
          arabicIndopak: "ب",
          arabicUthmani: "ب",
          transliterationEn: "Baa",
          transliterationBn: "বা",
          displayOrder: 2,
        ),
        QaidaItem(
          itemId: "s3",
          arabicIndopak: "ت",
          arabicUthmani: "ت",
          transliterationEn: "Taa",
          transliterationBn: "তা",
          displayOrder: 3,
        ),
        QaidaItem(
          itemId: "s4",
          arabicIndopak: "ث",
          arabicUthmani: "ث",
          transliterationEn: "Thaa",
          transliterationBn: "ছা",
          displayOrder: 4,
        ),
      ];

      final q = QaidaQuizQuestion(
        targetItem: shortOpts.first,
        prompt: "Test",
        options: shortOpts,
        correctItemId: "s1",
      );

      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        BlocProvider<QaidaQuizCubit>.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: QuizAdaptiveArabicOptions(
                  question: q,
                  state: const QaidaQuizState(),
                  scriptType: "indopak",
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final alifCard = find
          .ancestor(
            of: find.text("ا"),
            matching: find.byType(InkWell),
          )
          .first;
      expect(tester.getSize(alifCard).width, lessThan(180));
    });

    testWidgets("QuizAssembleLettersBody and QuizMatchPairsBody render and interact cleanly at 360px", (tester) async {
      final cubit = _createTestQuizCubit();
      addTearDown(cubit.close);

      const pairItems = [
        QaidaItem(
          itemId: "p1",
          arabicIndopak: "حب",
          arabicUthmani: "حب",
          transliterationEn: "Ha-Ba",
          transliterationBn: "হা-বা",
          breakdownComponents: ["ح", "ب"],
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "p2",
          arabicIndopak: "با",
          arabicUthmani: "با",
          transliterationEn: "Ba-Alif",
          transliterationBn: "বা-আলিফ",
          breakdownComponents: ["ب", "ا"],
          displayOrder: 2,
        ),
        QaidaItem(
          itemId: "p3",
          arabicIndopak: "جد",
          arabicUthmani: "جد",
          transliterationEn: "Jim-Dal",
          transliterationBn: "জীম-দাল",
          displayOrder: 3,
        ),
        QaidaItem(
          itemId: "p4",
          arabicIndopak: "مع",
          arabicUthmani: "مع",
          transliterationEn: "Mim-Ain",
          transliterationBn: "মীম-আইন",
          displayOrder: 4,
        ),
      ];

      final assembleQ = QaidaQuizQuestion(
        targetItem: pairItems[0],
        format: QaidaQuestionFormat.assembleLetters,
        prompt: "Build",
        options: const [],
        correctItemId: "p1",
        expectedSequence: const ["ح", "ب"],
        assemblyBank: const ["ح", "ب", "ا"],
      );

      final matchQ = QaidaQuizQuestion(
        targetItem: pairItems[0],
        format: QaidaQuestionFormat.matchPairs,
        prompt: "Match",
        options: pairItems,
        correctItemId: "p1",
        matchRightItems: pairItems,
        matchLeftItems: pairItems.reversed.toList(),
      );

      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        BlocProvider<QaidaQuizCubit>.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    QuizAssembleLettersBody(
                      question: assembleQ,
                      state: const QaidaQuizState(assembledIndices: [0, 1]),
                      scriptType: "indopak",
                    ),
                    const SizedBox(height: 16),
                    QuizMatchPairsBody(
                      question: matchQ,
                      state: const QaidaQuizState(matchedPairIds: ["p1"]),
                      scriptType: "indopak",
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text("যাচাই করুন"), findsOneWidget);
      expect(find.text("হা-বা"), findsOneWidget);
    });

    test("QaidaQuizGenerator generates pickAudio, Audio trueFalse, and Audio matchPairs when manifest has 4+ entries", () {
      final items = List.generate(10, (i) {
        final letters = ["ب", "ت", "ث", "ج", "ح", "خ", "د", "ذ", "ر", "ز"];
        return QaidaItem(
          itemId: "aud_$i",
          arabicIndopak: letters[i],
          arabicUthmani: letters[i],
          transliterationEn: "letter_$i",
          transliterationBn: "হরফ-$i",
          displayOrder: i + 1,
        );
      });

      final manifest = {
        for (final item in items)
          item.itemId: QaidaAudioEntry(
            storageKey: item.itemId,
            url: "https://example.com/${item.itemId}.m4a",
            version: 1,
          ),
      };

      final lesson = QaidaLesson(
        lessonId: "aud_test",
        trackId: "noorani",
        order: 1,
        titleEn: "Letters",
        titleBn: "একক হরফ",
        items: items,
      );

      final questions = QaidaQuizGenerator.generateQuestions(
        lesson: lesson,
        targetPool: items,
        manifest: manifest,
        type: QaidaQuizType.mixed,
        random: Random(12),
      );

      expect(
        questions.any((q) => q.format == QaidaQuestionFormat.pickAudio),
        isTrue,
      );
      expect(
        questions.any(
          (q) => q.format == QaidaQuestionFormat.trueFalse && q.isAudioPrompt,
        ),
        isTrue,
      );
      expect(
        questions.any(
          (q) => q.format == QaidaQuestionFormat.matchPairs && q.matchUseAudio,
        ),
        isTrue,
      );
    });

    testWidgets("QuizAudioOptionsBody and Audio QuizMatchPairsBody render cleanly at 360px", (tester) async {
      final cubit = _createTestQuizCubit();
      addTearDown(cubit.close);

      const audioItems = [
        QaidaItem(
          itemId: "a1",
          arabicIndopak: "ط",
          arabicUthmani: "ط",
          transliterationEn: "Taa",
          transliterationBn: "ত্বোয়া",
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "a2",
          arabicIndopak: "ت",
          arabicUthmani: "ت",
          transliterationEn: "Taa",
          transliterationBn: "তা",
          displayOrder: 2,
        ),
        QaidaItem(
          itemId: "a3",
          arabicIndopak: "د",
          arabicUthmani: "د",
          transliterationEn: "Dal",
          transliterationBn: "দাল",
          displayOrder: 3,
        ),
        QaidaItem(
          itemId: "a4",
          arabicIndopak: "ض",
          arabicUthmani: "ض",
          transliterationEn: "Daad",
          transliterationBn: "দ্বোয়াদ",
          displayOrder: 4,
        ),
      ];

      final pickAudioQ = QaidaQuizQuestion(
        targetItem: audioItems.first,
        format: QaidaQuestionFormat.pickAudio,
        prompt: "কোন কণ্ঠটি সঠিক?",
        options: audioItems.take(3).toList(),
        correctItemId: "a1",
      );

      final audioMatchQ = QaidaQuizQuestion(
        targetItem: audioItems.first,
        format: QaidaQuestionFormat.matchPairs,
        prompt: "অডিও মেলান",
        options: audioItems,
        correctItemId: "a1",
        matchRightItems: audioItems,
        matchLeftItems: audioItems.reversed.toList(),
        matchUseAudio: true,
      );

      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        BlocProvider<QaidaQuizCubit>.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    QuizAudioOptionsBody(
                      question: pickAudioQ,
                      state: const QaidaQuizState(),
                      scriptType: "indopak",
                    ),
                    const SizedBox(height: 16),
                    QuizMatchPairsBody(
                      question: audioMatchQ,
                      state: const QaidaQuizState(matchedPairIds: ["a1"]),
                      scriptType: "indopak",
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text("নির্বাচন"), findsNWidgets(3));
      expect(find.text("✓ ত্বোয়া"), findsOneWidget);
      expect(find.text("কণ্ঠ ২"), findsWidgets);
    });

    testWidgets("QaidaQuizScreen keeps prompt, options, and bottom Next button properly separated at 390x844", (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      const lesson = QaidaLesson(
        lessonId: "noorani_l01",
        trackId: "noorani",
        order: 1,
        titleBn: "হরফে মুফরাদাত",
        titleEn: "Single Letters",
        items: [
          QaidaItem(itemId: "i1", arabicIndopak: "ا", arabicUthmani: "ا", transliterationBn: "আলিফ", transliterationEn: "Alif", displayOrder: 1),
          QaidaItem(itemId: "i2", arabicIndopak: "ب", arabicUthmani: "ب", transliterationBn: "বা", transliterationEn: "Baa", displayOrder: 2),
          QaidaItem(itemId: "i3", arabicIndopak: "ت", arabicUthmani: "ت", transliterationBn: "তা", transliterationEn: "Taa", displayOrder: 3),
          QaidaItem(itemId: "i4", arabicIndopak: "ث", arabicUthmani: "ث", transliterationBn: "ছা", transliterationEn: "Thaa", displayOrder: 4),
          QaidaItem(itemId: "i5", arabicIndopak: "ج", arabicUthmani: "ج", transliterationBn: "জীম", transliterationEn: "Jeem", displayOrder: 5),
        ],
      );

      final prefs = GetIt.instance<AppPreferencesCubit>();
      await tester.pumpWidget(
        BlocProvider<AppPreferencesCubit>.value(
          value: prefs,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const QaidaQuizScreen(lesson: lesson, manifest: {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final nextBtn = find.text("পরবর্তী প্রশ্ন");
      expect(nextBtn, findsOneWidget);
      // Bottom button must stay near bottom (>= 700px), not expand over the body
      expect(tester.getTopLeft(nextBtn).dy, greaterThan(700));
    });

    testWidgets("TeacherStudentsScreen adds a student without TextEditingController-after-dispose error", (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const TeacherStudentsScreen(),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), "আবদুর রহমান");
      await tester.pump();

      await tester.tap(find.text(AppStrings.current.addToList));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text("আবদুর রহমান"), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets("TeacherStudentsScreen prominently shows Teacher Cloud Studio Sign-In & Studio button at 360px", (tester) async {
      tester.view.physicalSize = const Size(360, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const TeacherStudentsScreen(),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.current.teacherCloudStudioCardTitle), findsOneWidget);
      expect(find.text(AppStrings.current.signInWithGoogleTeacherBtn), findsOneWidget);
      expect(find.text(AppStrings.current.openAudioStudioAndSubmissionsBtn), findsOneWidget);
    });

    testWidgets("QaidaAdminDashboardScreen always shows Sign-In card and Submit Public footer at 360px", (tester) async {
      tester.view.physicalSize = const Size(360, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      const track = QaidaTrack(
        trackId: "noorani",
        titleBn: "নূরানী কায়দা",
        titleEn: "Noorani Qaida",
        descriptionBn: "মূল কায়দা",
        descriptionEn: "Core Qaida",
        totalLessons: 1,
        lessonFileNames: ["lesson_01.json"],
      );
      const lesson = QaidaLesson(
        lessonId: "noorani_l01",
        trackId: "noorani",
        order: 1,
        titleBn: "একক হরফ",
        titleEn: "Single Letters",
        items: [
          QaidaItem(
            itemId: "i1",
            arabicIndopak: "ا",
            arabicUthmani: "ا",
            transliterationBn: "আলিফ",
            transliterationEn: "Alif",
            displayOrder: 1,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const QaidaAdminDashboardScreen(
            tracks: [track],
            allLessons: [lesson],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.current.teacherCloudStudioCardTitle), findsOneWidget);
      expect(find.text(AppStrings.current.signInWithGoogleTeacherBtn), findsOneWidget);
      expect(find.text(AppStrings.current.staffPasscodeSignInBtn), findsOneWidget);
      expect(find.text(AppStrings.current.signInToSubmitPublicBtn), findsOneWidget);
    });

    test("GoogleTeacherAuthService.deriveDisplayName formats Gmail name or email cleanly", () {
      expect(
        GoogleTeacherAuthService.deriveDisplayName(
          googleDisplayName: "Qari Abdur Rahman",
          email: "abdur@gmail.com",
        ),
        "Qari Abdur Rahman",
      );
      expect(
        GoogleTeacherAuthService.deriveDisplayName(
          googleDisplayName: null,
          email: "abdul.karim_99@gmail.com",
        ),
        "Abdul Karim",
      );
      expect(
        GoogleTeacherAuthService.deriveDisplayName(
          googleDisplayName: "   ",
          email: "tariq-hassan@example.com",
        ),
        "Tariq Hassan",
      );
    });

    testWidgets("TeacherProfileSetupDialog pre-fills Gmail name, shows email, validates, and closes cleanly", (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () {
                    TeacherProfileSetupDialog.show(
                      ctx,
                      email: "abdul.karim@gmail.com",
                      initialName: "Abdul Karim",
                    );
                  },
                  child: const Text("Open Profile Prompt"),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text("Open Profile Prompt"));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.current.completeQariProfileTitle), findsOneWidget);
      expect(find.text("abdul.karim@gmail.com"), findsOneWidget);
      expect(find.text("Abdul Karim"), findsOneWidget);

      // Clear name to verify validation message appears
      await tester.enterText(find.byType(TextFormField).first, "A");
      await tester.tap(find.text(AppStrings.current.saveFullNameBtn));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.current.fullQariNameValidation), findsOneWidget);

      // Save full name (offline bridge updates Hive cache and closes cleanly)
      await tester.enterText(
        find.byType(TextFormField).first,
        "ক্বারী আব্দুর রহমান",
      );
      await tester.tap(find.text(AppStrings.current.saveFullNameBtn));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.current.completeQariProfileTitle), findsNothing);
      expect(
        GetIt.instance<QaidaProgressHiveDataSource>().getActiveTeacherNameSync(),
        "ক্বারী আব্দুর রহমান",
      );
    });
  });
}
