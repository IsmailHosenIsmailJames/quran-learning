import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";
import "package:material_ui/material_ui.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/region_language_detector.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_reciter.dart";

class AppPreferencesState {
  final bool isLoaded;
  final bool isTeacherMode;
  final ThemeMode themeMode;
  final String scriptType;
  final bool showTransliteration;
  final bool showTajweedColors;
  final double playbackSpeed;
  final String languageCode;
  final bool hasSelectedLanguage;
  final String selectedReciterId;
  final Map<String, String> lessonReciterOverrides;
  final List<QaidaReciter> joinedReciters;
  final List<QaidaReciter> publicRecitersCache;
  final bool fallbackToDefaultAudio;

  const AppPreferencesState({
    this.isLoaded = false,
    this.isTeacherMode = false,
    this.themeMode = ThemeMode.system,
    this.scriptType = "indopak",
    this.showTransliteration = true,
    this.showTajweedColors = true,
    this.playbackSpeed = 1.0,
    this.languageCode = "en",
    this.hasSelectedLanguage = false,
    this.selectedReciterId = "default",
    this.lessonReciterOverrides = const {},
    this.joinedReciters = const [],
    this.publicRecitersCache = const [],
    this.fallbackToDefaultAudio = true,
  });

  bool get isBangla => languageCode == "bn";

  Locale get locale =>
      isBangla ? const Locale("bn", "BD") : const Locale("en", "US");

  String effectiveReciterIdForLesson(String lessonId) =>
      lessonReciterOverrides[lessonId] ?? selectedReciterId;

  QaidaReciter? resolveReciterMeta(String reciterId) {
    for (final r in joinedReciters) {
      if (r.id == reciterId) return r;
    }
    for (final r in publicRecitersCache) {
      if (r.id == reciterId) return r;
    }
    return null;
  }

  AppPreferencesState copyWith({
    bool? isLoaded,
    bool? isTeacherMode,
    ThemeMode? themeMode,
    String? scriptType,
    bool? showTransliteration,
    bool? showTajweedColors,
    double? playbackSpeed,
    String? languageCode,
    bool? hasSelectedLanguage,
    String? selectedReciterId,
    Map<String, String>? lessonReciterOverrides,
    List<QaidaReciter>? joinedReciters,
    List<QaidaReciter>? publicRecitersCache,
    bool? fallbackToDefaultAudio,
  }) {
    return AppPreferencesState(
      isLoaded: isLoaded ?? this.isLoaded,
      isTeacherMode: isTeacherMode ?? this.isTeacherMode,
      themeMode: themeMode ?? this.themeMode,
      scriptType: scriptType ?? this.scriptType,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      showTajweedColors: showTajweedColors ?? this.showTajweedColors,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      languageCode: languageCode ?? this.languageCode,
      hasSelectedLanguage: hasSelectedLanguage ?? this.hasSelectedLanguage,
      selectedReciterId: selectedReciterId ?? this.selectedReciterId,
      lessonReciterOverrides:
          lessonReciterOverrides ?? this.lessonReciterOverrides,
      joinedReciters: joinedReciters ?? this.joinedReciters,
      publicRecitersCache: publicRecitersCache ?? this.publicRecitersCache,
      fallbackToDefaultAudio:
          fallbackToDefaultAudio ?? this.fallbackToDefaultAudio,
    );
  }
}

@lazySingleton
class AppPreferencesCubit extends Cubit<AppPreferencesState> {
  final QaidaProgressHiveDataSource _hiveDs;
  final QaidaAudioEngine _audioEngine;

  AppPreferencesCubit(this._hiveDs, this._audioEngine)
      : super(const AppPreferencesState());

  Future<void> load() async {
    final appMode = await _hiveDs.getAppMode();
    final themeStr = await _hiveDs.getThemeModeString();
    final script = await _hiveDs.getPreferredScript();
    final showTrans = await _hiveDs.getShowTransliteration();
    final showTajweed = await _hiveDs.getShowTajweedColors();
    final speed = await _hiveDs.getPlaybackSpeed();
    final hasSelectedLang = await _hiveDs.getHasSelectedLanguage();
    final lang = hasSelectedLang
        ? await _hiveDs.getAppLanguage()
        : RegionLanguageDetector.detectDefaultLanguageCode();
    final selectedReciterId = await _hiveDs.getSelectedReciterId();
    final lessonOverrides = await _hiveDs.getLessonReciterOverrides();
    final joinedReciters = await _hiveDs.getJoinedReciters();
    final fallbackToDefault = await _hiveDs.getFallbackToDefaultAudio();

    AppStrings.setCurrentLanguage(lang);
    await _audioEngine.setSpeed(speed);

    if (!isClosed) {
      emit(
        AppPreferencesState(
          isLoaded: true,
          isTeacherMode: appMode == "teacher",
          themeMode: _parseThemeMode(themeStr),
          scriptType: script,
          showTransliteration: showTrans,
          showTajweedColors: showTajweed,
          playbackSpeed: speed,
          languageCode: lang,
          hasSelectedLanguage: hasSelectedLang,
          selectedReciterId: selectedReciterId,
          lessonReciterOverrides: lessonOverrides,
          joinedReciters: joinedReciters,
          fallbackToDefaultAudio: fallbackToDefault,
        ),
      );
    }
  }

  Future<void> setLanguage(
    String code, {
    bool markSelected = true,
  }) async {
    final normalized = code == "bn" ? "bn" : "en";
    AppStrings.setCurrentLanguage(normalized);
    await _hiveDs.setAppLanguage(normalized);
    if (markSelected) {
      await _hiveDs.setHasSelectedLanguage(true);
    }
    if (!isClosed) {
      emit(
        state.copyWith(
          languageCode: normalized,
          hasSelectedLanguage:
              markSelected ? true : state.hasSelectedLanguage,
        ),
      );
    }
  }

  Future<void> setTeacherMode(bool isTeacher) async {
    await _hiveDs.setAppMode(isTeacher ? "teacher" : "learner");
    emit(state.copyWith(isTeacherMode: isTeacher));
  }

  Future<void> toggleRole() => setTeacherMode(!state.isTeacherMode);

  Future<void> setThemeMode(ThemeMode mode) async {
    final str = switch (mode) {
      ThemeMode.light => "light",
      ThemeMode.dark => "dark",
      ThemeMode.system => "system",
    };
    await _hiveDs.setThemeModeString(str);
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> setScriptType(String script) async {
    await _hiveDs.setPreferredScript(script);
    emit(state.copyWith(scriptType: script));
  }

  Future<void> toggleScript() =>
      setScriptType(state.scriptType == "indopak" ? "uthmani" : "indopak");

  Future<void> setShowTransliteration(bool show) async {
    await _hiveDs.setShowTransliteration(show);
    emit(state.copyWith(showTransliteration: show));
  }

  Future<void> setShowTajweedColors(bool show) async {
    await _hiveDs.setShowTajweedColors(show);
    emit(state.copyWith(showTajweedColors: show));
  }

  Future<void> setPlaybackSpeed(double speed) async {
    await _hiveDs.setPlaybackSpeed(speed);
    await _audioEngine.setSpeed(speed);
    emit(state.copyWith(playbackSpeed: speed));
  }

  Future<void> setGlobalReciter(QaidaReciter reciter) async {
    await _hiveDs.setSelectedReciterId(reciter.id);
    if (!reciter.isDefault) {
      cachePublicReciters([reciter]);
    }
    if (!isClosed) {
      emit(state.copyWith(selectedReciterId: reciter.id));
    }
  }

  Future<void> setLessonReciter(
    String lessonId,
    QaidaReciter? reciter,
  ) async {
    await _hiveDs.setLessonReciterOverride(lessonId, reciter?.id);
    final nextMap = Map<String, String>.from(state.lessonReciterOverrides);
    if (reciter == null) {
      nextMap.remove(lessonId);
    } else {
      nextMap[lessonId] = reciter.id;
      if (!reciter.isDefault) {
        cachePublicReciters([reciter]);
      }
    }
    if (!isClosed) {
      emit(state.copyWith(lessonReciterOverrides: nextMap));
    }
  }

  Future<void> addJoinedReciter(QaidaReciter reciter) async {
    final updated = await _hiveDs.saveJoinedReciter(reciter);
    if (!isClosed) {
      emit(state.copyWith(joinedReciters: updated));
    }
  }

  Future<void> removeJoinedReciter(String reciterId) async {
    final updated = await _hiveDs.removeJoinedReciter(reciterId);
    final nextOverrides = Map<String, String>.from(state.lessonReciterOverrides)
      ..removeWhere((_, val) => val == reciterId);
    if (nextOverrides.length != state.lessonReciterOverrides.length) {
      for (final entry in state.lessonReciterOverrides.entries) {
        if (entry.value == reciterId) {
          await _hiveDs.setLessonReciterOverride(entry.key, null);
        }
      }
    }
    String nextGlobal = state.selectedReciterId;
    if (nextGlobal == reciterId) {
      nextGlobal = "default";
      await _hiveDs.setSelectedReciterId("default");
    }
    if (!isClosed) {
      emit(
        state.copyWith(
          joinedReciters: updated,
          selectedReciterId: nextGlobal,
          lessonReciterOverrides: nextOverrides,
        ),
      );
    }
  }

  Future<void> setFallbackToDefaultAudio(bool enabled) async {
    await _hiveDs.setFallbackToDefaultAudio(enabled);
    if (!isClosed) {
      emit(state.copyWith(fallbackToDefaultAudio: enabled));
    }
  }

  void cachePublicReciters(List<QaidaReciter> reciters) {
    final map = <String, QaidaReciter>{
      for (final r in state.publicRecitersCache) r.id: r,
    };
    for (final r in reciters) {
      map[r.id] = r;
    }
    if (!isClosed) {
      emit(state.copyWith(publicRecitersCache: map.values.toList()));
    }
  }

  static ThemeMode _parseThemeMode(String str) {
    switch (str) {
      case "light":
        return ThemeMode.light;
      case "dark":
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
