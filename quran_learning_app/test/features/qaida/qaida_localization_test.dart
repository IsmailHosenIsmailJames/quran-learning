import "dart:io";
import "dart:math";

import "package:cupertino_ui/cupertino_ui.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_localizations/flutter_localizations.dart"
    show GlobalWidgetsLocalizations;
import "package:flutter_test/flutter_test.dart";
import "package:get_it/get_it.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/app_strings_bn.dart";
import "package:quran_learning/src/core/l10n/app_strings_en.dart";
import "package:quran_learning/src/core/l10n/region_language_detector.dart";
import "package:quran_learning/src/core/theme/app_theme.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_audio_cache_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_curriculum_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_teacher_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/data/services/quiz_sound_effects_service.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/learning_stats.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_info.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson_progress.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/entities/sabak_entry.dart";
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
import "package:quran_learning/src/features/qaida/presentation/screens/audio_teacher_selector_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/classroom_board_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/letter_tracing_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/makhraj_atlas_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/practice_hub_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_admin_dashboard_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_quiz_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/settings_and_audio_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/student_detail_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/teacher_students_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_quiz_generator.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/add_lesson_item_sheet.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/language_selection_dialog.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/lesson_view_callbacks.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_compound_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_contrast_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_page_grid_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_recitation_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/lesson_views/qaida_tajweed_rules_view.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/makhraj_detail_sheet.dart";

final RegExp _banglaScriptRegex = RegExp(r"[\u0980-\u09FF]");

class _StubHomeCubit extends Cubit<QaidaHomeState> implements QaidaHomeCubit {
  _StubHomeCubit() : super(const QaidaHomeState(isLoading: false));

  @override
  Future<void> loadHomeData() async {}

  @override
  Future<void> selectTrack(String trackId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubLessonCubit extends Cubit<QaidaLessonState>
    implements QaidaLessonCubit {
  _StubLessonCubit(QaidaLesson lesson)
      : super(QaidaLessonState(lesson: lesson));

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

class _FakeQaidaRepo implements IQaidaRepository {
  @override
  Future<List<QaidaTrack>> getTracks() async => const [
        QaidaTrack(
          trackId: "noorani",
          titleBn: "নূরানী কায়দা",
          titleEn: "Noorani Qaida",
          descriptionBn: "মূল কায়দা",
          descriptionEn: "Core Qaida",
          totalLessons: 14,
          lessonFileNames: ["lesson_01.json"],
        ),
      ];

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

Widget _wrapLocalizedApp({
  required AppPreferencesCubit prefs,
  required Widget home,
}) {
  return BlocProvider<AppPreferencesCubit>.value(
    value: prefs,
    child: BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
      builder: (context, state) {
        return MaterialApp(
          locale: state.locale,
          theme: AppTheme.light(isBangla: state.isBangla),
          localizationsDelegates: const [
            AppStrings.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale("en", "US"),
            Locale("bn", "BD"),
          ],
          home: home,
        );
      },
    ),
  );
}

List<String> _findBanglaTextsInTree(WidgetTester tester) {
  final leaks = <String>[];
  for (final widget in tester.allWidgets) {
    if (widget is Text && widget.data != null) {
      if (_banglaScriptRegex.hasMatch(widget.data!)) {
        leaks.add("Text: ${widget.data}");
      }
    } else if (widget is RichText) {
      final plain = widget.text.toPlainText();
      if (_banglaScriptRegex.hasMatch(plain)) {
        leaks.add("RichText: $plain");
      }
    } else if (widget is Tooltip && widget.message != null) {
      if (_banglaScriptRegex.hasMatch(widget.message!)) {
        leaks.add("Tooltip: ${widget.message}");
      }
    }
  }
  return leaks;
}

Future<void> _pumpAndFlushAsync(
  WidgetTester tester, {
  int rounds = 4,
}) async {
  await tester.pump();
  for (int i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 80));
  }
}

class _InMemoryProgressHiveDs extends QaidaProgressHiveDataSource {
  String _appMode = "learner";
  String _themeMode = "system";
  String _script = "indopak";
  bool _showTrans = true;
  bool _showTajweed = true;
  double _speed = 1.0;
  bool _sfxMuted = false;
  String? _storedLang;
  bool _hasSelectedLang = false;

  @override
  Future<void> ensureBoxesOpen() async {}

  @override
  Future<String> getAppMode() async => _appMode;

  @override
  Future<void> setAppMode(String mode) async => _appMode = mode;

  @override
  Future<String> getThemeModeString() async => _themeMode;

  @override
  Future<void> setThemeModeString(String mode) async => _themeMode = mode;

  @override
  Future<String> getPreferredScript({String defaultScript = "indopak"}) async =>
      _script;

  @override
  Future<void> setPreferredScript(String script) async => _script = script;

  @override
  Future<bool> getShowTransliteration() async => _showTrans;

  @override
  Future<void> setShowTransliteration(bool show) async => _showTrans = show;

  @override
  Future<bool> getShowTajweedColors() async => _showTajweed;

  @override
  Future<void> setShowTajweedColors(bool show) async => _showTajweed = show;

  @override
  Future<double> getPlaybackSpeed({double defaultSpeed = 1.0}) async => _speed;

  @override
  Future<void> setPlaybackSpeed(double speed) async => _speed = speed;

  @override
  Future<bool> getQuizSfxMuted() async => _sfxMuted;

  @override
  Future<void> setQuizSfxMuted(bool muted) async => _sfxMuted = muted;

  @override
  Future<String> getAppLanguage({String? defaultLanguage}) async {
    if (_storedLang == "bn" || _storedLang == "en") return _storedLang!;
    return defaultLanguage ?? RegionLanguageDetector.detectDefaultLanguageCode();
  }

  @override
  Future<void> setAppLanguage(String languageCode) async {
    _storedLang = languageCode == "bn" ? "bn" : "en";
  }

  @override
  Future<bool> getHasSelectedLanguage() async => _hasSelectedLang;

  @override
  Future<void> setHasSelectedLanguage(bool selected) async =>
      _hasSelectedLang = selected;

  @override
  Future<LearningStats> getLearningStats() async => const LearningStats();

  @override
  Future<Map<String, QaidaLessonProgress>> getAllProgress() async => const {};

  @override
  Future<Set<String>> getBookmarks() async => const {};
}

void main() {
  late Directory hiveTempDir;
  late QaidaProgressHiveDataSource realHiveDs;
  late _InMemoryProgressHiveDs hiveDs;
  late QaidaTeacherLocalDataSource teacherDs;
  late QaidaAudioEngine engine;
  late AppPreferencesCubit prefs;

  const recordChannel = MethodChannel("com.llfbandit.record/messages");

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, (_) async => null);
    hiveTempDir = await Directory.systemTemp.createTemp("qaida_l10n_test_");
    Hive.init(hiveTempDir.path);

    realHiveDs = QaidaProgressHiveDataSource();
    await realHiveDs.ensureBoxesOpen();
    hiveDs = _InMemoryProgressHiveDs();
    teacherDs = QaidaTeacherLocalDataSource();
    await teacherDs.ensureBoxesOpen();

    final cacheDs = QaidaAudioCacheDataSource()
      ..setBasePathForTest("${hiveTempDir.path}/audio");
    final bridge = _FakeHostBridge();
    engine = QaidaAudioEngine(bridge, cacheDs);
    prefs = AppPreferencesCubit(hiveDs, engine);

    final getIt = GetIt.instance;
    if (!getIt.isRegistered<QaidaProgressHiveDataSource>()) {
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
      getIt.registerFactory<QaidaQuizCubit>(
        () => QaidaQuizCubit(
          QaidaAudioEngine(bridge, cacheDs),
          SaveLessonProgressUseCase(_FakeQaidaRepo()),
          hiveDs,
          QuizSoundEffectsService(hiveDs),
        ),
      );
      getIt.registerSingleton<QaidaHostBridge>(bridge);
      getIt.registerSingleton<QaidaAudioEngine>(engine);
      getIt.registerSingleton<AppPreferencesCubit>(prefs);
      getIt.registerSingleton<QaidaTeacherLocalDataSource>(teacherDs);
    }
  });

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, null);
    AppStrings.setCurrentLanguage("en");
    await prefs.close();
    await Hive.close();
    if (await hiveTempDir.exists()) {
      await hiveTempDir.delete(recursive: true);
    }
  });

  group("RegionLanguageDetector Offline BD Detection", () {
    test("detects Bangladesh time zones and locales as 'bn' and others as 'en'", () {
      // Explicit Bangladesh timezone names
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 6),
          timeZoneName: "Asia/Dhaka",
          locales: const [Locale("en", "US")],
        ),
        "bn",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 6),
          timeZoneName: "Bangladesh Standard Time",
          locales: const [Locale("en", "US")],
        ),
        "bn",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 6),
          timeZoneName: "BDT",
          locales: const [Locale("en", "US")],
        ),
        "bn",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 6),
          timeZoneName: "+06",
          locales: const [Locale("en", "US")],
        ),
        "bn",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 6),
          timeZoneName: "GMT+6",
          locales: const [Locale("en", "US")],
        ),
        "bn",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 6),
          timeZoneName: "BST",
          locales: const [Locale("en", "US")],
        ),
        "bn",
      );

      // Explicit BD country locale overrides non-BD clock
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: Duration.zero,
          timeZoneName: "UTC",
          locales: const [Locale("en", "BD")],
        ),
        "bn",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: -5),
          timeZoneName: "EST",
          locales: const [Locale("bn", "BD")],
        ),
        "bn",
      );

      // Non-BD timezones (including UK British Summer Time BST at +01:00 and other UTC+6 zones) -> "en"
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 1),
          timeZoneName: "BST",
          locales: const [Locale("en", "GB")],
        ),
        "en",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: -5),
          timeZoneName: "EST",
          locales: const [Locale("en", "US")],
        ),
        "en",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 5, minutes: 30),
          timeZoneName: "IST",
          locales: const [Locale("en", "IN")],
        ),
        "en",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 3),
          timeZoneName: "Asia/Riyadh",
          locales: const [Locale("ar", "SA")],
        ),
        "en",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 6),
          timeZoneName: "Asia/Bishkek",
          locales: const [Locale("en", "US")],
        ),
        "en",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 6),
          timeZoneName: "BTT",
          locales: const [Locale("en", "US")],
        ),
        "en",
      );
      expect(
        RegionLanguageDetector.detectDefaultLanguageCode(
          timeZoneOffset: const Duration(hours: 6),
          timeZoneName: "Asia/Omsk",
          locales: const [Locale("en", "US")],
        ),
        "en",
      );
    });
  });

  group("Language Persistence & First-Launch Dialog", () {
    test("Fresh Hive follows BD/non-BD auto-detection until confirmed, then persists toggles", () async {
      addTearDown(() => RegionLanguageDetector.debugOverrideDefaultLanguage = null);
      final realPrefs = AppPreferencesCubit(realHiveDs, engine);
      addTearDown(realPrefs.close);

      expect(await realHiveDs.getHasSelectedLanguage(), isFalse);

      RegionLanguageDetector.debugOverrideDefaultLanguage = "en";
      expect(await realHiveDs.getAppLanguage(), "en");
      await realPrefs.load();
      expect(realPrefs.state.languageCode, "en");
      expect(realPrefs.state.hasSelectedLanguage, isFalse);
      expect(realPrefs.state.isBangla, isFalse);
      expect(realPrefs.state.locale, const Locale("en", "US"));
      expect(AppStrings.current.languageCode, "en");

      RegionLanguageDetector.debugOverrideDefaultLanguage = "bn";
      expect(await realHiveDs.getAppLanguage(), "bn");
      await realPrefs.load();
      expect(realPrefs.state.languageCode, "bn");
      expect(realPrefs.state.hasSelectedLanguage, isFalse);
      expect(realPrefs.state.isBangla, isTrue);
      expect(realPrefs.state.locale, const Locale("bn", "BD"));
      expect(AppStrings.current.languageCode, "bn");

      // After confirming selection, stored choice overrides detection
      RegionLanguageDetector.debugOverrideDefaultLanguage = "bn";
      await realPrefs.setLanguage("en");
      expect(realPrefs.state.languageCode, "en");
      expect(realPrefs.state.hasSelectedLanguage, isTrue);
      await realPrefs.load();
      expect(realPrefs.state.languageCode, "en");
      expect(await realHiveDs.getHasSelectedLanguage(), isTrue);

      await realPrefs.setLanguage("bn");
      expect(realPrefs.state.languageCode, "bn");
      expect(AppStrings.current.languageCode, "bn");
    });

    testWidgets("First launch outside BD pre-selects English, is non-dismissible, and persists choice", (tester) async {
      RegionLanguageDetector.debugOverrideDefaultLanguage = "en";
      addTearDown(() => RegionLanguageDetector.debugOverrideDefaultLanguage = null);

      await tester.runAsync(() async {
        await hiveDs.setHasSelectedLanguage(false);
        await prefs.load();
      });
      expect(prefs.state.languageCode, "en");
      expect(prefs.state.hasSelectedLanguage, isFalse);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        _wrapLocalizedApp(prefs: prefs, home: const AppShellScreen()),
      );
      await _pumpAndFlushAsync(tester);

      // Dialog appears with English selected by default
      expect(find.byType(LanguageSelectionDialog), findsOneWidget);
      expect(find.text("Choose Your Language"), findsOneWidget);
      expect(find.text("Continue"), findsOneWidget);

      // Tapping outside barrier must NOT dismiss the dialog
      await tester.tapAt(const Offset(10, 10));
      await _pumpAndFlushAsync(tester, rounds: 1);
      expect(find.byType(LanguageSelectionDialog), findsOneWidget);

      // Selecting Bangla updates preview text cleanly, then switching back to English
      await tester.tap(find.text("বাংলা"));
      await _pumpAndFlushAsync(tester, rounds: 1);
      expect(find.text("শুরু করুন"), findsOneWidget);

      await tester.tap(find.text("English"));
      await _pumpAndFlushAsync(tester, rounds: 1);
      expect(find.text("Continue"), findsOneWidget);

      await tester.tap(find.text("Continue"));
      await _pumpAndFlushAsync(tester);

      expect(find.byType(LanguageSelectionDialog), findsNothing);
      expect(prefs.state.languageCode, "en");
      expect(prefs.state.hasSelectedLanguage, isTrue);

      // Re-mounting AppShellScreen after selection must NOT show dialog again
      await tester.pumpWidget(
        _wrapLocalizedApp(prefs: prefs, home: const AppShellScreen()),
      );
      await _pumpAndFlushAsync(tester);
      expect(find.byType(LanguageSelectionDialog), findsNothing);
      expect(_findBanglaTextsInTree(tester), isEmpty);
    });

    testWidgets("First launch in BD pre-selects Bangla by default and persists choice", (tester) async {
      RegionLanguageDetector.debugOverrideDefaultLanguage = "bn";
      addTearDown(() => RegionLanguageDetector.debugOverrideDefaultLanguage = null);

      await tester.runAsync(() async {
        await hiveDs.setHasSelectedLanguage(false);
        await prefs.load();
      });
      expect(prefs.state.languageCode, "bn");
      expect(prefs.state.hasSelectedLanguage, isFalse);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        _wrapLocalizedApp(prefs: prefs, home: const AppShellScreen()),
      );
      await _pumpAndFlushAsync(tester);

      // Dialog appears pre-selected on Bangla
      expect(find.byType(LanguageSelectionDialog), findsOneWidget);
      expect(find.text("আপনার ভাষা নির্বাচন করুন"), findsOneWidget);
      expect(find.text("শুরু করুন"), findsOneWidget);

      await tester.tap(find.text("শুরু করুন"));
      await _pumpAndFlushAsync(tester);

      expect(find.byType(LanguageSelectionDialog), findsNothing);
      expect(prefs.state.languageCode, "bn");
      expect(prefs.state.hasSelectedLanguage, isTrue);
    });

    testWidgets("SettingsAndAudioScreen switches between English and Bangla seamlessly", (tester) async {
      await tester.runAsync(() => prefs.setLanguage("en"));
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        _wrapLocalizedApp(prefs: prefs, home: const SettingsAndAudioScreen()),
      );
      await _pumpAndFlushAsync(tester);

      expect(find.text("Audio Cache & Settings"), findsOneWidget);
      expect(find.text("Bangla"), findsOneWidget);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      await tester.tap(find.text("Bangla"));
      await _pumpAndFlushAsync(tester);

      expect(prefs.state.languageCode, "bn");
      expect(find.text("অডিও ক্যাশ ও সেটিংস"), findsOneWidget);

      await tester.tap(find.text("English"));
      await _pumpAndFlushAsync(tester);

      expect(prefs.state.languageCode, "en");
      expect(find.text("Audio Cache & Settings"), findsOneWidget);
      expect(_findBanglaTextsInTree(tester), isEmpty);
    });
  });

  group("Strict Zero-Bengali Integrity in English Mode", () {
    test("AppStringsEn, MakhrajPresets, and QaidaQuizGenerator emit zero Bengali characters", () {
      const en = AppStringsEn();

      final stringSamples = <String>[
        en.appTitle,
        en.navLessons,
        en.navStudents,
        en.navPractice,
        en.navMakhraj,
        en.navSettings,
        en.trackNoorani,
        en.trackNadiatul,
        en.homeTitle,
        en.homeSubtitle,
        en.practiceHubTitle,
        en.teacherWorkspaceTitle,
        en.qariAudioStudio,
        en.settingsTitle,
        en.makhrajAtlasTitle,
        en.letterWritingTitle,
        en.quizPromptPickArabicAudio,
        en.quizPromptMakhraj,
        en.quizPromptTajweedRule,
        en.quizPromptPronunciation,
        en.digits("0123456789"),
        en.audioTeacherSectionTitle,
        en.officialDefaultQari,
        en.chooseTeacherOrJoinBtn,
        en.selectAudioTeacherTitle,
        en.selectLessonTeacherTitle("Lesson 1"),
        en.joinWithCodeBtn,
        en.verifiedPublicTeachersTitle,
        en.signInWithGoogleTeacherBtn,
        en.teacherAudioWorkspaceTitle,
        en.submitPublicBtn,
        en.reportAudioTitle,
        en.teacherCloudStudioCardTitle,
        en.teacherCloudStudioSignedOutDesc,
        en.openAudioStudioAndSubmissionsBtn,
        en.generateNewCodeBtn,
        en.signInToSubmitPublicBtn,
        en.submitPublicProgressBtn(3, 29),
        en.completeLessonBeforeSubmitMsg,
        en.workspaceSyncFailedMsg,
        en.retryBtn,
        en.areYouATeacherCta,
        en.completeQariProfileTitle,
        en.completeQariProfileDesc,
        en.fullQariNameLabel,
        en.fullQariNameHint,
        en.fullQariNameValidation,
        en.saveFullNameBtn,
        en.keepCurrentNameBtn,
        en.qariProfileSavedMsg,
        ...en.tajweedSummaryCards.expand((c) => [c.title, c.rule]),
        ...en.tajweedCategoryOptions.map((o) => o.label),
      ];

      for (final zone in ["jauf", "halq", "lisan", "shafatan", "khaishum"]) {
        stringSamples.add(en.makhrajZoneShortLabel(zone));
        stringSamples.add(en.makhrajZoneTitle(zone));
        stringSamples.add(en.makhrajZoneDetail(zone));
      }

      for (final s in stringSamples) {
        expect(
          _banglaScriptRegex.hasMatch(s),
          isFalse,
          reason: "AppStringsEn leaked Bengali: $s",
        );
      }

      for (final preset in MakhrajPreset.authentic17Presets) {
        expect(preset.titleEn.trim(), isNotEmpty);
        expect(preset.resolvedZoneNameEn.trim(), isNotEmpty);
        expect(preset.guideEn.trim(), isNotEmpty);
        expect(_banglaScriptRegex.hasMatch(preset.titleEn), isFalse);
        expect(_banglaScriptRegex.hasMatch(preset.resolvedZoneNameEn), isFalse);
        expect(_banglaScriptRegex.hasMatch(preset.guideEn), isFalse);
      }

      const items = [
        QaidaItem(
          itemId: "i1",
          arabicIndopak: "ق",
          arabicUthmani: "ق",
          transliterationBn: "ক্বফ",
          transliterationEn: "Qaaf",
          tajweedTag: "qalqalah",
          hintBn: "ক্বফ",
          hintEn: "Deep tongue root with echoing bounce",
          makhraj: MakhrajInfo(
            zoneKey: "lisan",
            titleBn: "জিহ্বা",
            titleEn: "Deep tongue root",
            guideBn: "গাইড",
            guideEn: "Touch the back of the tongue to the soft palate.",
          ),
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "i2",
          arabicIndopak: "بَ",
          arabicUthmani: "بَ",
          transliterationBn: "বা",
          transliterationEn: "Ba",
          tajweedTag: "none",
          hintBn: "বা",
          hintEn: "Short Fathah sound",
          displayOrder: 2,
        ),
        QaidaItem(
          itemId: "i3",
          arabicIndopak: "ط",
          arabicUthmani: "ط",
          transliterationBn: "ত্বোয়া",
          transliterationEn: "Taa Heavy",
          tajweedTag: "heavy",
          hintBn: "মোটা",
          hintEn: "Heavy full-mouthed letter",
          displayOrder: 3,
        ),
        QaidaItem(
          itemId: "i4",
          arabicIndopak: "بَا",
          arabicUthmani: "بَا",
          transliterationBn: "বা-আ",
          transliterationEn: "Baa",
          tajweedTag: "madd",
          breakdownComponents: ["بَ", "ا"],
          hintBn: "১ আলিফ মাদ",
          hintEn: "Stretch for 1 Alif",
          displayOrder: 4,
        ),
      ];
      const lesson = QaidaLesson(
        lessonId: "noorani_l01",
        trackId: "noorani",
        order: 1,
        titleBn: "একক হরফ",
        titleEn: "Single Letters",
        items: items,
      );

      for (final type in QaidaQuizType.values) {
        final questions = QaidaQuizGenerator.generateQuestions(
          lesson: lesson,
          targetPool: items,
          manifest: {
            for (final it in items)
              it.itemId: QaidaAudioEntry(
                storageKey: "noorani/noorani_l01/${it.itemId}.m4a",
                url: "https://example.com/${it.itemId}.m4a",
              ),
          },
          type: type,
          random: Random(7),
          l10n: en,
        );
        expect(questions, isNotEmpty);
        for (final q in questions) {
          for (final text in [
            q.prompt,
            ...q.optionLabels,
            q.trueFalseClaimText ?? "",
            q.explanationBn ?? "",
          ]) {
            expect(
              _banglaScriptRegex.hasMatch(text),
              isFalse,
              reason: "Quiz leaked Bengali in $type: $text",
            );
          }
        }
      }
    });

    testWidgets("Core screens & sheets render zero Bengali text when English is active", (tester) async {
      await tester.runAsync(() => prefs.setLanguage("en"));
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      const sampleItems = [
        QaidaItem(
          itemId: "i1",
          arabicIndopak: "ا",
          arabicUthmani: "ا",
          transliterationBn: "আলিফ",
          transliterationEn: "Alif",
          hintBn: "স্বাভাবিক উচ্চারণ",
          hintEn: "Natural sound from open throat",
          displayOrder: 1,
        ),
        QaidaItem(
          itemId: "i2",
          arabicIndopak: "بَ",
          arabicUthmani: "بَ",
          transliterationBn: "বা",
          transliterationEn: "Ba",
          tajweedTag: "qalqalah",
          hintBn: "দুই ঠোঁট থেকে",
          hintEn: "Press both lips gently",
          makhraj: MakhrajInfo(
            zoneKey: "shafatan",
            titleBn: "দুই ঠোঁট",
            titleEn: "Both Lips",
            guideBn: "গাইড",
            guideEn: "Press the wet inner part of both lips together.",
          ),
          displayOrder: 2,
        ),
        QaidaItem(
          itemId: "i3",
          arabicIndopak: "ق",
          arabicUthmani: "ق",
          transliterationBn: "ক্বফ",
          transliterationEn: "Qaaf",
          tajweedTag: "heavy",
          hintBn: "মোটা",
          hintEn: "Full-mouthed heavy letter",
          displayOrder: 3,
        ),
        QaidaItem(
          itemId: "i4",
          arabicIndopak: "ت",
          arabicUthmani: "ت",
          transliterationBn: "তা",
          transliterationEn: "Taa",
          hintBn: "তা",
          hintEn: "Light tip of the tongue letter",
          displayOrder: 4,
        ),
      ];
      const lesson = QaidaLesson(
        lessonId: "noorani_l01",
        trackId: "noorani",
        order: 1,
        titleBn: "একক হরফ",
        titleEn: "Single Letters",
        subtitleBn: "সাবটাইটেল",
        subtitleEn: "29 isolated Arabic letters",
        ruleSummaryBn: "নিয়ম",
        ruleSummaryEn: "Pronounce each letter clearly from its Makhraj.",
        items: sampleItems,
      );
      const student = StudentProfile(
        id: "st_1",
        name: "Abdullah",
        trackId: "noorani",
        currentLessonId: "noorani_l01",
        masteredItemIds: ["noorani_l01::i1"],
        createdAt: 1000,
        updatedAt: 2000,
      );
      await tester.runAsync(() async {
        await teacherDs.saveStudent(student);
        await teacherDs.addSabakLog(
          const SabakEntry(
            id: "sb_1",
            studentId: "st_1",
            lessonId: "noorani_l01",
            lessonTitleBn: "একক হরফ",
            lessonTitleEn: "Single Letters",
            rating: 5,
            notes: "Clear recitation",
            createdAt: 3000,
          ),
        );
      });

      // 1. MakhrajAtlasScreen (17 Makharij + Tajweed Summary tabs)
      await tester.pumpWidget(
        _wrapLocalizedApp(prefs: prefs, home: const MakhrajAtlasScreen()),
      );
      await _pumpAndFlushAsync(tester);
      expect(_findBanglaTextsInTree(tester), isEmpty);
      await tester.tap(find.text("Tajweed Summary"));
      await _pumpAndFlushAsync(tester, rounds: 2);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 2. PracticeHubScreen
      await tester.pumpWidget(
        _wrapLocalizedApp(prefs: prefs, home: const PracticeHubScreen()),
      );
      await _pumpAndFlushAsync(tester);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 3. LetterTracingScreen
      await tester.pumpWidget(
        _wrapLocalizedApp(
          prefs: prefs,
          home: LetterTracingScreen(
            items: LetterTracingScreen.defaultAlphabetItems,
          ),
        ),
      );
      await _pumpAndFlushAsync(tester);
      expect(find.text("Alif"), findsOneWidget);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 4. TeacherStudentsScreen
      await tester.pumpWidget(
        _wrapLocalizedApp(prefs: prefs, home: const TeacherStudentsScreen()),
      );
      await _pumpAndFlushAsync(tester);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 5. StudentDetailScreen
      await tester.pumpWidget(
        _wrapLocalizedApp(
          prefs: prefs,
          home: const StudentDetailScreen(student: student),
        ),
      );
      await _pumpAndFlushAsync(tester);
      expect(find.textContaining("Current Lesson:"), findsOneWidget);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 6. ClassroomBoardScreen
      await tester.pumpWidget(
        _wrapLocalizedApp(
          prefs: prefs,
          home: const ClassroomBoardScreen(
            lesson: lesson,
            manifest: {},
            student: student,
          ),
        ),
      );
      await _pumpAndFlushAsync(tester, rounds: 2);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 7. QaidaQuizScreen
      await tester.pumpWidget(
        _wrapLocalizedApp(
          prefs: prefs,
          home: const QaidaQuizScreen(lesson: lesson, manifest: {}),
        ),
      );
      await _pumpAndFlushAsync(tester, rounds: 2);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 8. MakhrajDetailSheet
      await tester.pumpWidget(
        _wrapLocalizedApp(
          prefs: prefs,
          home: Scaffold(
            body: MakhrajDetailSheet(
              item: sampleItems[1],
              scriptType: "indopak",
              onPlayAudio: () {},
            ),
          ),
        ),
      );
      await _pumpAndFlushAsync(tester, rounds: 2);
      expect(find.text("Qari's Voice"), findsOneWidget);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 9. All 5 Lesson Views + Admin Dashboard + AddLessonItemSheet in English
      final lessonCubit = _StubLessonCubit(lesson);
      final adminCubit = _StubAdminCubit();
      addTearDown(() async {
        await lessonCubit.close();
        await adminCubit.close();
      });

      LessonViewConfig makeConfig(QaidaLesson targetLesson) => LessonViewConfig(
            lesson: targetLesson,
            state: QaidaLessonState(lesson: targetLesson),
            cubit: lessonCubit,
            adminCubit: adminCubit,
            isStudioMode: false,
            showMissingOnly: false,
            onItemTap: (_) {},
            onItemLongPress: (_) {},
            onAdminRecordTap: (_) {},
          );

      for (final view in [
        QaidaPageGridView(config: makeConfig(lesson)),
        QaidaCompoundView(
          config: makeConfig(
            lesson.copyWith(lessonType: "compound_deconstruction"),
          ),
        ),
        QaidaContrastView(
          config: makeConfig(
            lesson.copyWith(lessonType: "similar_sounds_comparison"),
          ),
        ),
        QaidaTajweedRulesView(
          config: makeConfig(lesson.copyWith(lessonType: "waqf_simulator")),
        ),
        QaidaRecitationView(
          config: makeConfig(lesson.copyWith(lessonType: "surah_recitation")),
        ),
      ]) {
        await tester.pumpWidget(
          _wrapLocalizedApp(
            prefs: prefs,
            home: Scaffold(body: view),
          ),
        );
        await _pumpAndFlushAsync(tester, rounds: 2);
        expect(tester.takeException(), isNull);
        expect(_findBanglaTextsInTree(tester), isEmpty);
      }

      // 10. QaidaAdminDashboardScreen
      final tracks = await _FakeQaidaRepo().getTracks();
      await tester.pumpWidget(
        _wrapLocalizedApp(
          prefs: prefs,
          home: QaidaAdminDashboardScreen(
            tracks: tracks,
            allLessons: const [lesson],
          ),
        ),
      );
      await _pumpAndFlushAsync(tester, rounds: 2);
      expect(tester.takeException(), isNull);
      expect(find.text("Qari Audio Studio"), findsOneWidget);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 11. AddLessonItemSheet
      await tester.pumpWidget(
        _wrapLocalizedApp(
          prefs: prefs,
          home: BlocProvider<QaidaAdminCubit>.value(
            value: adminCubit,
            child: const Scaffold(
              body: AddLessonItemSheet(
                trackId: "noorani",
                lesson: lesson,
              ),
            ),
          ),
        ),
      );
      await _pumpAndFlushAsync(tester, rounds: 2);
      expect(tester.takeException(), isNull);
      expect(_findBanglaTextsInTree(tester), isEmpty);

      // 12. AudioTeacherSelectorScreen (Global & Per-Lesson modes)
      await tester.pumpWidget(
        _wrapLocalizedApp(
          prefs: prefs,
          home: const AudioTeacherSelectorScreen(
            trackId: "noorani",
            lessonId: "noorani_l01",
            lessonTitle: "Single Letters",
          ),
        ),
      );
      await _pumpAndFlushAsync(tester, rounds: 2);
      expect(tester.takeException(), isNull);
      expect(_findBanglaTextsInTree(tester), isEmpty);
    });

    testWidgets("Bangla mode renders Bangla UI labels and numerals properly", (tester) async {
      await tester.runAsync(() => prefs.setLanguage("bn"));
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.reset());

      await tester.pumpWidget(
        _wrapLocalizedApp(prefs: prefs, home: const MakhrajAtlasScreen()),
      );
      await _pumpAndFlushAsync(tester);

      const bn = AppStringsBn();
      expect(find.text(bn.makhrajAtlasTitle), findsOneWidget);
      expect(find.text(bn.fiveMakhrajZonesTitle), findsOneWidget);

      await tester.pumpWidget(
        _wrapLocalizedApp(
          prefs: prefs,
          home: LetterTracingScreen(
            items: LetterTracingScreen.defaultAlphabetItems,
          ),
        ),
      );
      await _pumpAndFlushAsync(tester);
      expect(find.text("আলিফ (Alif)"), findsOneWidget);
      expect(find.text(bn.next), findsOneWidget);
    });
  });

  group("Typography & Bundled Fonts", () {
    test("All Hind Siliguri, Plus Jakarta Sans, and Lexend TTF assets exist and are valid", () {
      const expectedFonts = [
        "assets/fonts/Bengali/HindSiliguri-Regular.ttf",
        "assets/fonts/Bengali/HindSiliguri-Medium.ttf",
        "assets/fonts/Bengali/HindSiliguri-SemiBold.ttf",
        "assets/fonts/Bengali/HindSiliguri-Bold.ttf",
        "assets/fonts/Latin/PlusJakartaSans-Regular.ttf",
        "assets/fonts/Latin/PlusJakartaSans-Medium.ttf",
        "assets/fonts/Latin/PlusJakartaSans-SemiBold.ttf",
        "assets/fonts/Latin/PlusJakartaSans-Bold.ttf",
        "assets/fonts/Latin/PlusJakartaSans-ExtraBold.ttf",
        "assets/fonts/Latin/Lexend-Regular.ttf",
        "assets/fonts/Latin/Lexend-Medium.ttf",
        "assets/fonts/Latin/Lexend-SemiBold.ttf",
        "assets/fonts/Latin/Lexend-Bold.ttf",
      ];
      for (final path in expectedFonts) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: "Missing font file: $path");
        final bytes = file.readAsBytesSync();
        expect(bytes.length, greaterThan(10000), reason: "Font file too small: $path");
        final isSfnt = bytes[0] == 0x00 &&
            bytes[1] == 0x01 &&
            bytes[2] == 0x00 &&
            bytes[3] == 0x00;
        final isOtto = String.fromCharCodes(bytes.take(4)) == "OTTO";
        expect(isSfnt || isOtto, isTrue, reason: "Invalid SFNT header: $path");
      }
    });

    test("AppTheme applies Plus Jakarta Sans + Lexend for English and Hind Siliguri for Bangla", () {
      for (final theme in [
        AppTheme.light(isBangla: false),
        AppTheme.dark(isBangla: false),
      ]) {
        expect(theme.appBarTheme.titleTextStyle?.fontFamily, "PlusJakartaSans");
        expect(theme.textTheme.titleLarge?.fontFamily, "PlusJakartaSans");
        expect(theme.textTheme.labelLarge?.fontFamily, "PlusJakartaSans");
        expect(theme.textTheme.bodyLarge?.fontFamily, "Lexend");
        expect(theme.textTheme.bodyMedium?.fontFamily, "Lexend");
        expect(theme.textTheme.bodySmall?.fontFamily, "Lexend");
        expect(
          theme.textTheme.titleLarge?.fontFamilyFallback,
          containsAll(["HindSiliguri", "NotoSansBengali"]),
        );
      }

      for (final theme in [
        AppTheme.light(isBangla: true),
        AppTheme.dark(isBangla: true),
      ]) {
        expect(theme.appBarTheme.titleTextStyle?.fontFamily, "HindSiliguri");
        expect(theme.textTheme.titleLarge?.fontFamily, "HindSiliguri");
        expect(theme.textTheme.bodyMedium?.fontFamily, "HindSiliguri");
        expect(
          theme.textTheme.bodyMedium?.fontFamilyFallback,
          containsAll(["NotoSansBengali", "PlusJakartaSans"]),
        );
      }
    });
  });
}
