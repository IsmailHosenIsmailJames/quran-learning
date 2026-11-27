import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";

class AppPreferencesState {
  final bool isLoaded;
  final bool isTeacherMode;
  final ThemeMode themeMode;
  final String scriptType;
  final bool showTransliteration;
  final bool showTajweedColors;
  final double playbackSpeed;

  const AppPreferencesState({
    this.isLoaded = false,
    this.isTeacherMode = false,
    this.themeMode = ThemeMode.system,
    this.scriptType = "indopak",
    this.showTransliteration = true,
    this.showTajweedColors = true,
    this.playbackSpeed = 1.0,
  });

  AppPreferencesState copyWith({
    bool? isLoaded,
    bool? isTeacherMode,
    ThemeMode? themeMode,
    String? scriptType,
    bool? showTransliteration,
    bool? showTajweedColors,
    double? playbackSpeed,
  }) {
    return AppPreferencesState(
      isLoaded: isLoaded ?? this.isLoaded,
      isTeacherMode: isTeacherMode ?? this.isTeacherMode,
      themeMode: themeMode ?? this.themeMode,
      scriptType: scriptType ?? this.scriptType,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      showTajweedColors: showTajweedColors ?? this.showTajweedColors,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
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
