import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "package:quran_learning/src/core/l10n/app_strings_bn.dart";
import "package:quran_learning/src/core/l10n/app_strings_en.dart";

/// Abstract localization contract supporting English ("en") and Bangla ("bn").
abstract class AppStrings {
  const AppStrings();

  static const AppStringsEn _en = AppStringsEn();
  static const AppStringsBn _bn = AppStringsBn();

  static AppStrings _current = _en;

  /// Active language strings for non-BuildContext layers (cubits, repositories,
  /// quiz generator, and isolated widget tests).
  static AppStrings get current => _current;

  static void setCurrentLanguage(String languageCode) {
    _current = forLanguageCode(languageCode);
  }

  static AppStrings forLanguageCode(String languageCode) =>
      languageCode == "bn" ? _bn : _en;

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings) ?? _current;
  }

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  String get languageCode;
  bool get isBangla => languageCode == "bn";

  /// Formats ASCII digits into localized numerals (ASCII in EN, Bengali in BN).
  String digits(dynamic input);

  // ─── App & Shell ────────────────────────────────────────────────────────
  String get appTitle;
  String get navLessons;
  String get navStudents;
  String get navPractice;
  String get navMakhraj;
  String get navSettings;

  // ─── Tracks ─────────────────────────────────────────────────────────────
  String get trackNoorani;
  String get trackNadiatul;
  String get trackNooraniShort;
  String get trackNadiatulShort;

  // ─── Home Screen ────────────────────────────────────────────────────────
  String get homeTitle;
  String get homeSubtitle;
  String get roleTeacher;
  String get roleLearner;
  String get curriculumLoadError;
  String get retry;
  String lessonsCountBadge(int count);
  String chaptersCountBadge(int count);
  String get teacherPanelBadge;
  String trackContinueBadge(String trackTitle);
  String lessonNumberedTitle(int order, String title);
  String streakDays(int days);
  String completedItemsRatio(int done, int total);
  String get openSabak;
  String get continueLearning;
  String revisionCount(int count);
  String ayahDuaCount(int count);
  String letterWordCount(int count);
  String get offlineBadge;
  String get nadiatulStage1;
  String get nadiatulStage2;
  String get nadiatulStage3;
  String get nadiatulStage4;
  String get nooraniStage1;
  String get nooraniStage2;
  String get nooraniStage3;
  String get nooraniStage4;

  // ─── Lesson Screen ──────────────────────────────────────────────────────
  String lessonTrackSubtitle(int order, String trackName);
  String get classroomBoard;
  String get focusMode;
  String get ustadTools;
  String get offlineAudioReady;
  String get downloadLessonAudio;
  String get lessonAndScriptSettings;
  String get newWord;
  String studentLabel(String name);
  String get saveSabak;
  String saveSabakDialogTitle(String name);
  String lessonLabel(String title);
  String get teacherNotesNextGoal;
  String get teacherNotesHint;
  String get cancel;
  String get saveBtn;
  String get sabakSavedSuccess;
  String get audioStudioActive;
  String get missingAudioFilter;
  String get lessonDisplaySettings;
  String get indopakScript;
  String get uthmaniScript;
  String get indopakShort;
  String get uthmaniShort;
  String get showTransliteration;
  String get showTajweedColors;
  String get audioRecordingStudio;
  String get tapLetterToRecord;
  String get addNewWordAndMakhraj;
  String get openClassroomBoard;

  // ─── Playback Bar ───────────────────────────────────────────────────────
  String get pause;
  String get continuousPlay;
  String get changeSpeed;
  String get repeatTooltip;
  String get quiz;

  // ─── Lesson Views ───────────────────────────────────────────────────────
  String get studioTapHint;
  String get learnerTapHint;
  String get noMissingAudioInLesson;
  String get noMissingAudioInFilter;
  String get noItemsFound;
  String get noAyahsFound;
  String get noRulesFound;
  String allCount(int count);
  String allRulesCount(int count);
  String get heavyLettersFilter;
  String get qalqalahFilter;
  String get dualHeavyQalqalahTooltip;
  String get deconstructChip;
  String get contrastWarning;
  String get heavyLetterBadge;
  String get lightLetterBadge;
  String get audioReady;
  String get noRecording;
  String get waslLabel;
  String get waqfLabel;
  String get waqfSymbolBadge;
  String get rasmulKhatPronounced;
  String get rasmulKhatWritten;
  String get tajweedRuleDefault;
  String lessonCategoryLabel(String category);
  String tajweedRuleLabel(String key);
  String tajweedTagPillLabel(String tag);

  // ─── Makhraj Atlas ──────────────────────────────────────────────────────
  String get makhrajAtlasTitle;
  String get makhrajAtlasSubtitle;
  String get makharij17Tab;
  String get tajweedSummaryTab;
  String get zoneAll;
  String get zoneJaufFilter;
  String get zoneHalqFilter;
  String get zoneLisanFilter;
  String get zoneShafatanFilter;
  String get zoneKhaishumFilter;
  String get findLetter;
  String letterPicked(String letter);
  String get fiveMakhrajZonesTitle;
  String get all17Btn;
  String get tapZoneInstruction;
  String get maddLettersBadge;
  String get ghunnahBadge;
  String get audioNotAddedOrOffline;
  String makhrajZoneShortLabel(String zoneKey);
  String makhrajZoneTitle(String zoneKey);
  String makhrajZoneDetail(String zoneKey);
  List<({String title, String arabic, String rule, String tag})>
      get tajweedSummaryCards;

  // ─── Makhraj Detail Sheet ───────────────────────────────────────────────
  String get savedToBookmarks;
  String get removedFromBookmarks;
  String get micPermissionNeeded;
  String get bookmarkTooltip;
  String get listenPronunciation;
  String get slowSpeed;
  String get recordAndCompareTitle;
  String get reRecord;
  String get qariVoice;
  String get playing;
  String get listen;
  String get myVoice;
  String get stopRecording;
  String get speakYourself;
  String get recordingDots;
  String get recordLabel;
  String get stopComparison;
  String get playSequentially;
  String get letterFormsTitle;
  String get formIsolated;
  String get formInitial;
  String get formMedial;
  String get formFinal;
  String get teacherEditCustom;
  String get teacherCreateCustom;

  // ─── Practice Hub & Letter Tracing ──────────────────────────────────────
  String get practiceHubTitle;
  String get practiceHubSubtitle;
  String get letterTracingTitle;
  String get letterTracingSubtitle;
  String needsRevisionHeader(int count);
  String get needsRevisionSubtitle;
  String get noWeakItemsMsg;
  String savedBookmarksHeader(int count);
  String get savedBookmarksSubtitle;
  String get noBookmarksMsg;
  String get chapterQuizzesTitle;
  String get chapterQuizzesSubtitle;
  String streakDaysCount(int days);
  String todayPracticeCount(int done, int goal);
  String quizzesCount(int count);
  String get chooseLetter;
  String get tapToPracticeLetter;
  String get letterWritingPractice;
  String get noLettersFound;
  String get letterWritingTitle;
  String get hideGuide;
  String get showGuide;
  String get tracingHint;
  String get undo;
  String get clear;
  String get thickPen;
  String get thinPen;
  String get next;

  // ─── Settings & Audio ───────────────────────────────────────────────────
  String get settingsTitle;
  String get settingsSubtitle;
  String get currentRoleTeacher;
  String get currentRoleLearner;
  String get teacherModeDesc;
  String get learnerModeDesc;
  String get learnerModePill;
  String get teacherModePill;
  String get webAudioStreaming;
  String get webAudioStreamingSub;
  String get webAudioNotice;
  String get offlineAudioCache;
  String get offlineAudioCacheSub;
  String get downloadCacheLabel;
  String get teacherRecordingsLabel;
  String filesCount(int count);
  String get downloadAll;
  String get clearRemoteCache;
  String get remoteCacheCleared;
  String get readingDisplaySettings;
  String get languageLabel;
  String get langEnglishOption;
  String get langBanglaOption;
  String get themeLabel;
  String get themeSystem;
  String get themeLight;
  String get themeDark;
  String get arabicScriptType;
  String get teacherAudioStudio;
  String get qariAudioDashboard;
  String get qariAudioDashboardSub;
  String get cloudQariLoginTitle;
  String get cloudQariLoginDesc;
  String get qariEmailLabel;
  String get studioPasscodeLabel;
  String get enterPasscodeToSwitch;
  String get enterPasscodeHint;
  String get logout;
  String get loginSave;
  String get cloudSessionCleared;
  String cloudLoginSuccess(String who);
  String signedInActive(String email);
  String emailSavedPasscodeNeeded(String email);
  String get offlineModeLoginOptional;

  // ─── Teacher, Student & Classroom Board ─────────────────────────────────
  String get teacherWorkspaceTitle;
  String get teacherWorkspaceSubtitle;
  String get openClassroomBoardSub;
  String studentsHeader(int count);
  String get noStudentsYet;
  String get noStudentsDesc;
  String get newStudent;
  String get addNewStudent;
  String get studentNameRequired;
  String get studentNameHint;
  String get addToList;
  String masteredShort(int count);
  String masteredColon(int count);
  String revisionColon(int count);
  String get deleteStudentTitle;
  String deleteStudentConfirm(String name);
  String get deleteBtn;
  String currentLessonLabel(int order, String title);
  String get selectLesson;
  String get startLesson;
  String get boardBtn;
  String sabakHistory(int count);
  String get newNote;
  String get noSabakNotes;
  String get newSabakNoteTitle;
  String get chooseLessonField;
  String lessonOptionLabel(int order, String title);
  String get teacherCommentLabel;
  String get saveShort;
  String get classroomBoardSabakNote;
  String get sabakRecordSaved;
  String get togglePronunciation;
  String get paperBoard;
  String get chalkboardMode;
  String get canRead;
  String get needsRepeat;
  String get finishSabak;
  String get penTool;
  String get eraseMarks;

  // ─── Admin Studio & Add Item Sheet ──────────────────────────────────────
  String get qariAudioStudio;
  String get audioCoverage;
  String audioAddedItemsCount(int uploaded, int total);
  String chaptersHeader(int count);
  String audioCompletedRatio(int uploaded, int total);
  String customWordsCount(int count);
  String get openBtn;
  String get ustadQariVoiceStudio;
  String itemCounterId(int idx, int total, String id);
  String get previous;
  String get offlineLocalRecSaved;
  String audioReadyVersion(int version);
  String get noAudioRecordedYet;
  String recordingTimer(String sec);
  String get recordingComplete;
  String readyFileSize(String kb);
  String get recordNow;
  String get fileBtn;
  String savingPercent(int pct);
  String get saveOffline;
  String get uploadToCloud;
  String get prevItem;
  String get nextItem;
  String get editWordAndMakhraj;
  String get addWordAndMakhraj;
  String get livePreview;
  String get pronunciationPreview;
  String get arabicWordIndoPakRequired;
  String get arabicWordHint;
  String get arabicWordValidation;
  String get addSeparateUthmani;
  String get pronunciationPrimaryRequired;
  String get pronunciationPrimaryHint;
  String get pronunciationPrimaryValidation;
  String get pronunciationSecondaryOptional;
  String get pronunciationSecondaryHint;
  String get tajweedCategoryLabel;
  List<({String value, String label})> get tajweedCategoryOptions;
  String get learnerGuidanceOptional;
  String get makhrajPreset17;
  String get makhrajNotApplicable;
  String get customMakhraj;
  String get makhrajTitleRequired;
  String get makhrajTitleValidation;
  String get makhrajGuideRequired;
  String get makhrajGuideValidation;
  String get recordVoiceOffline;
  String get savingDots;
  String get itemUpdated;
  String get itemSavedLocally;
  String saveError(String err);
  String get deleteItemTitle;
  String deleteItemBody(String arabic, String translit);

  // ─── Quiz Screen, Bodies & Generator ────────────────────────────────────
  String get practiceQuiz;
  String get notEnoughQuizItems;
  String quizQuestionTitle(bool isRetry, int idx, int total);
  String get enableQuizSound;
  String get muteQuizSound;
  String get viewResults;
  String get nextQuestion;
  String get quizTypeMixed;
  String get quizTypeListening;
  String get quizTypeVisual;
  String get quizTypeMakhraj;
  String get badgeAudioVerify;
  String get badgeVisualVerify;
  String get badgePickAudio;
  String get badgeMakhrajVerify;
  String get badgeTajweedPron;
  String get badgeVoiceVsLetter;
  String get badgeTrueFalse;
  String get badgeAssemble;
  String get badgeMatchAudio;
  String get badgeMatchPairs;
  String get slow07x;
  String get feedbackCorrect;
  String get feedbackWrong;
  String get listenHeardVoice;
  String get listenYourAnswer;
  String get listenCorrectVoice;
  String get listenCorrectAnswer;
  String get quizResultsTitle;
  String get stars3Msg;
  String get stars2Msg;
  String get stars1Msg;
  String scoreDisplay(int score, int total);
  String newlyMasteredPill(int count);
  String bestStreakPill(int count);
  String needsMorePracticeCount(int count);
  String retryMistakesOnly(int count);
  String get tryAgain;
  String get backToLesson;
  String get trueLabel;
  String get falseLabel;
  String get yourAssembledLetters;
  String get correctOrderRtl;
  String get clearBtn;
  String get verifyBtn;
  String voiceNum(int n);
  String get tapToListen;
  String get selectBtn;
  String get quizPromptPickArabicAudio;
  String quizPromptPickArabicVisual(String translit);
  String get quizPromptMakhraj;
  String get quizPromptTajweedRule;
  String get quizPromptPronunciation;
  String get quizPromptAssemble;
  String get quizPromptPickAudio;
  String get quizPromptAudioTF;
  String get quizClaimAudioMatch;
  String quizExplanationAudioTrue(String arabic, String exp);
  String quizExplanationAudioFalse(String translit, String arabic, String exp);
  String get quizPromptVerifyClaim;
  String quizClaimRuleApplies(String rule);
  String get quizPromptVerifyPron;
  String quizClaimPronIs(String translit);
  String get quizPromptMatchAudio;
  String get quizExpMatchAudioDone;
  String get quizPromptMatchPairs;
  String get quizExpMatchPairsDone;
  String expPronunciation(String val);
  String expRule(String val);
  String expMakhraj(String val);

  // ─── Cubits & Data Sources ──────────────────────────────────────────────
  String errRecordStart(String e);
  String errRecordStop(String e);
  String errFilePick(String e);
  String errPreviewPlay(String e);
  String get errRecordOrSelectFirst;
  String get msgSavedOfflineAudio;
  String get msgPublishedToCloud;
  String get errRecordingFileMissing;
  String get errSelectedAudioMissing;
  String get errFileTooLarge10Mb;
  String errUnsupportedFormat(String ext);
  String errCloudLoginFailed(String code);
  String errCloudLoginNetwork(String msg);
  String get errUploadMissingEmail;
  String get errUploadMissingSession;

  // ─── Multi-Teacher Audio & Global Studio ────────────────────────────────
  String get errGoogleSignInUnsupported;
  String get errGoogleSignInMissingToken;
  String get errGoogleSignInFailed;
  String get audioTeacherSectionTitle;
  String get currentAudioTeacherLabel;
  String get officialDefaultQari;
  String get officialDefaultQariSub;
  String get chooseTeacherOrJoinBtn;
  String get fallbackToDefaultTitle;
  String get fallbackToDefaultSub;
  String get selectAudioTeacherTitle;
  String selectLessonTeacherTitle(String lessonTitle);
  String get useGlobalTeacherBtn;
  String get activeTeacherLabel;
  String get thisLessonOverrideBadge;
  String get myPrivateTeachersTitle;
  String get joinWithCodeBtn;
  String get enterTeacherCodeTitle;
  String get enterTeacherCodeHint;
  String get teacherJoinedSuccess;
  String get noJoinedTeachersYet;
  String get verifiedPublicTeachersTitle;
  String get searchTeachersHint;
  String get noMatchingTeachersFound;
  String get verifiedBadge;
  String get privateBadge;
  String get pendingReviewBadge;
  String get changesRequestedBadge;
  String get previewVoiceBtn;
  String get stopPreviewBtn;
  String approvedLessonsSummary(int count);
  String get lessonVerifiedBadge;
  String get reportAudioTitle;
  String get reportReasonIncorrect;
  String get reportReasonQuality;
  String get reportReasonOther;
  String get reportDetailsHint;
  String get submitReportBtn;
  String get reportSubmittedSuccess;
  String get signInWithGoogleTeacherBtn;
  String get signInWithGoogleTeacherSub;
  String get staffPasscodeSignInBtn;
  String get teacherAudioWorkspaceTitle;
  String get studentJoinCodeLabel;
  String get copyCodeBtn;
  String get codeCopiedMsg;
  String get rotateCodeBtn;
  String get codeRotatedMsg;
  String get editProfileBtn;
  String get displayNameLabel;
  String get qualificationLabel;
  String get countryLabel;
  String get bioLabel;
  String get submitPublicBtn;
  String get submitPublicTermsTitle;
  String get submitPublicTermsBody;
  String get lessonSubmittedForReviewMsg;
  String get completeLessonToSubmitHint;
  String get audioTeacherPillPrefix;
  String get teacherCloudStudioCardTitle;
  String get teacherCloudStudioSignedOutDesc;
  String get openAudioStudioAndSubmissionsBtn;
  String get generateNewCodeBtn;
  String get signInToSubmitPublicBtn;
  String submitPublicProgressBtn(int uploaded, int total);
  String get completeLessonBeforeSubmitMsg;
  String get workspaceSyncFailedMsg;
  String get retryBtn;
  String get areYouATeacherCta;
  String get completeQariProfileTitle;
  String get completeQariProfileDesc;
  String get fullQariNameLabel;
  String get fullQariNameHint;
  String get fullQariNameValidation;
  String get saveFullNameBtn;
  String get keepCurrentNameBtn;
  String get qariProfileSavedMsg;
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == "en" || locale.languageCode == "bn";

  @override
  Future<AppStrings> load(Locale locale) {
    final resolved = AppStrings.forLanguageCode(locale.languageCode);
    AppStrings._current = resolved;
    return SynchronousFuture<AppStrings>(resolved);
  }

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}

extension AppStringsContextX on BuildContext {
  AppStrings get l10n => AppStrings.of(this);
}
