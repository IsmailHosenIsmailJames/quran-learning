import "package:quran_learning/src/core/l10n/app_strings.dart";

/// Complete English localization strings. Must contain zero Bengali characters.
class AppStringsEn extends AppStrings {
  const AppStringsEn();

  @override
  String get languageCode => "en";

  @override
  String digits(dynamic input) => input.toString();

  // ─── App & Shell ────────────────────────────────────────────────────────
  @override
  String get appTitle => "Easy Quran Learning (Qaida)";
  @override
  String get navLessons => "Lessons";
  @override
  String get navStudents => "Students";
  @override
  String get navPractice => "Practice";
  @override
  String get navMakhraj => "Makhraj";
  @override
  String get navSettings => "Audio & Settings";

  // ─── Tracks ─────────────────────────────────────────────────────────────
  @override
  String get trackNoorani => "Noorani Qaida";
  @override
  String get trackNadiatul => "Nadiatul Qaida";
  @override
  String get trackNooraniShort => "Noorani";
  @override
  String get trackNadiatulShort => "Nadiatul";

  // ─── Home Screen ────────────────────────────────────────────────────────
  @override
  String get homeTitle => "Easy Quran Learning";
  @override
  String get homeSubtitle =>
      "Noorani & Nadiatul Qaida · Complete Offline Curriculum";
  @override
  String get roleTeacher => "Teacher";
  @override
  String get roleLearner => "Learner";
  @override
  String get curriculumLoadError => "Failed to load curriculum";
  @override
  String get retry => "Try Again";
  @override
  String lessonsCountBadge(int count) =>
      "$count ${count == 1 ? 'lesson' : 'lessons'}";
  @override
  String chaptersCountBadge(int count) =>
      "$count ${count == 1 ? 'chapter' : 'chapters'}";
  @override
  String get teacherPanelBadge => "Teacher Teaching Panel";
  @override
  String trackContinueBadge(String trackTitle) =>
      "$trackTitle · Continuous Practice";
  @override
  String lessonNumberedTitle(int order, String title) =>
      "Lesson ${order.toString().padLeft(2, '0')}: $title";
  @override
  String streakDays(int days) => "$days-day streak";
  @override
  String completedItemsRatio(int done, int total) => "Completed $done/$total";
  @override
  String get openSabak => "Open Lesson";
  @override
  String get continueLearning => "Continue Learning";
  @override
  String revisionCount(int count) => "Revision ($count)";
  @override
  String ayahDuaCount(int count) => "$count ayahs/duas";
  @override
  String letterWordCount(int count) => "$count letters/words";
  @override
  String get offlineBadge => "Offline";
  @override
  String get nadiatulStage1 => "Stage 1 · Letters & Compound Forms";
  @override
  String get nadiatulStage2 => "Stage 2 · Harakat, Tanween & Madd";
  @override
  String get nadiatulStage3 => "Stage 3 · Tashdid & Tajweed Rules";
  @override
  String get nadiatulStage4 => "Stage 4 · Rasmul Khat & Full Recitation";
  @override
  String get nooraniStage1 => "Stage 1 · Letters, Harakat & Murakkab";
  @override
  String get nooraniStage2 => "Stage 2 · Madd, Jazm & Tashdid";
  @override
  String get nooraniStage3 => "Stage 3 · Core Tajweed Rules";
  @override
  String get nooraniStage4 => "Stage 4 · Salah Duas & Surah Recitation";

  // ─── Lesson Screen ──────────────────────────────────────────────────────
  @override
  String lessonTrackSubtitle(int order, String trackName) =>
      "Lesson ${order.toString().padLeft(2, '0')} · $trackName";
  @override
  String get classroomBoard => "Classroom Board";
  @override
  String get focusMode => "Focus Mode";
  @override
  String get ustadTools => "Teacher Tools";
  @override
  String get offlineAudioReady => "Offline audio ready";
  @override
  String get downloadLessonAudio => "Download chapter audio";
  @override
  String get lessonAndScriptSettings => "Lesson & script settings";
  @override
  String get newWord => "New Word";
  @override
  String studentLabel(String name) => "Student: $name";
  @override
  String get saveSabak => "Save Lesson";
  @override
  String saveSabakDialogTitle(String name) => "$name — Save Lesson Log";
  @override
  String lessonLabel(String title) => "Lesson: $title";
  @override
  String get teacherNotesNextGoal => "Teacher's notes / next goal";
  @override
  String get teacherNotesHint =>
      "e.g., Good Madd elongation, practice Qalqalah next";
  @override
  String get cancel => "Cancel";
  @override
  String get saveBtn => "Save";
  @override
  String get sabakSavedSuccess => "Lesson log saved successfully";
  @override
  String get audioStudioActive => "Audio Studio Active";
  @override
  String get missingAudioFilter => "Missing Audio";
  @override
  String get lessonDisplaySettings => "Lesson Display Settings";
  @override
  String get indopakScript => "Indo-Pak Script";
  @override
  String get uthmaniScript => "Uthmani Script";
  @override
  String get indopakShort => "Indo-Pak";
  @override
  String get uthmaniShort => "Uthmani";
  @override
  String get showTransliteration => "Show Pronunciation";
  @override
  String get showTajweedColors => "Show Tajweed Color Coding";
  @override
  String get audioRecordingStudio => "Audio Recording Studio";
  @override
  String get tapLetterToRecord => "Tap any letter to record your voice";
  @override
  String get addNewWordAndMakhraj => "Add New Word & Makhraj";
  @override
  String get openClassroomBoard => "Open Classroom Board";

  // ─── Playback Bar ───────────────────────────────────────────────────────
  @override
  String get pause => "Pause";
  @override
  String get continuousPlay => "Auto Play";
  @override
  String get changeSpeed => "Change Speed";
  @override
  String get repeatTooltip => "Repeat";
  @override
  String get quiz => "Quiz";

  // ─── Lesson Views ───────────────────────────────────────────────────────
  @override
  String get studioTapHint => "Studio mode: Tap any letter to record audio";
  @override
  String get learnerTapHint =>
      "Tap to listen • Long press for Makhraj, writing & compare";
  @override
  String get noMissingAudioInLesson => "No missing audio in this chapter!";
  @override
  String get noMissingAudioInFilter => "No missing audio in this filter!";
  @override
  String get noItemsFound => "No items found";
  @override
  String get noAyahsFound => "No ayahs found";
  @override
  String get noRulesFound => "No rules found";
  @override
  String allCount(int count) => "All ($count)";
  @override
  String allRulesCount(int count) => "All Rules ($count)";
  @override
  String get heavyLettersFilter => "Heavy Letters (7)";
  @override
  String get qalqalahFilter => "Qalqalah (5)";
  @override
  String get dualHeavyQalqalahTooltip => "Both Heavy & Qalqalah";
  @override
  String get deconstructChip => "Breakdown";
  @override
  String get contrastWarning =>
      "Caution: Carefully distinguish the articulation of letters from adjacent Makharij.";
  @override
  String get heavyLetterBadge => "Heavy Letter";
  @override
  String get lightLetterBadge => "Light Letter";
  @override
  String get audioReady => "Audio Ready";
  @override
  String get noRecording => "Not Recorded";
  @override
  String get waslLabel => "Wasl (Continue)";
  @override
  String get waqfLabel => "Waqf (Stop)";
  @override
  String get waqfSymbolBadge => "Waqf Symbol";
  @override
  String get rasmulKhatPronounced => "Rasmul Khat (Pronounced)";
  @override
  String get rasmulKhatWritten => "Rasmul Khat (Written)";
  @override
  String get tajweedRuleDefault => "Tajweed Rule";

  static const Map<String, String> _categoryLabels = {
    // Vowel / Grid
    "fathah": "Fathah ( َ )",
    "kasrah": "Kasrah ( ِ )",
    "dammah": "Dammah ( ُ )",
    "fathatain": "Fathatain ( ً )",
    "kasratain": "Kasratain ( ٍ )",
    "dammatain": "Dammatain ( ٌ )",
    "word_practice": "Word Practice",
    "madd_letter": "Madd Letters",
    "khara_harakat": "Standing Harakat",
    "leen_letter": "Leen Letters",
    "contrast": "Sound Contrast",
    "qalqalah": "Qalqalah (5 Letters)",
    "normal_jazm": "Standard Jazm",
    "hamzah_jazm": "Hamzah",
    "silent_before_jazm": "Sakin Rule",
    "wajib_ghunnah": "Wajib Ghunnah",
    "normal_tashdid": "Standard Tashdid",
    "shamsiyyah_rule": "Shamsiyyah",
    "lam_allah_pur": "Lam of Allah (Heavy)",
    "lam_allah_bareeq": "Lam of Allah (Light)",
    // Compound
    "alif_join": "Alif Join",
    "waw_yaa_join": "Waw & Yaa Join",
    "letter_heads": "Letter Heads",
    "two_letter": "2 Letters",
    "three_letter": "3 Letters",
    "multi_letter": "Multi-Letter",
    // Contrast
    "sound_contrast": "Sound Contrast",
    "makhraj_drill": "Makhraj Practice",
    // Recitation
    "salah_dua": "Salah Duas",
    "tashahhud_darood": "Tashahhud & Durood",
    "dua_masura_qunoot": "Masurah & Qunoot",
    "fatihah": "Surah Al-Fatihah",
    "naas": "Surah An-Naas",
    "falaq": "Surah Al-Falaq",
    "ikhlas": "Surah Al-Ikhlas",
    "lahab": "Surah Al-Lahab",
    "nasr": "Surah An-Nasr",
    "kafirun": "Surah Al-Kafirun",
    "kawsar": "Surah Al-Kawthar",
    "maun": "Surah Al-Ma'un",
    "quraish": "Surah Quraish",
    "feel": "Surah Al-Fil",
    "verse_waqf": "Ayahs & Waqf",
    "dua_quranic": "Quranic Duas",
    // Tajweed Rules
    "1_alif": "1 Alif",
    "3_alif": "3 Alif",
    "4_alif": "4 Alif",
    "muqattaat": "Huruf al-Muqatta'at",
    "tanween": "Tanween Intro",
    "izhar": "1. Izhar",
    "izhar_mutlaq": "Izhar Mutlaq",
    "idgham": "2. Idgham",
    "iqlab": "3. Iqlab",
    "ikhfa": "4. Ikhfa",
    "ikhfa_shafawi": "1. Ikhfa Shafawi",
    "idgham_shafawi": "2. Idgham Shafawi",
    "izhar_shafawi": "3. Izhar Shafawi",
    "pur": "Raa Pur (Heavy)",
    "bareeq": "Raa Bareeq (Light)",
    "imalah": "Imalah",
    "lam_allah": "Lam of Allah",
    "sukoon_transform": "Sukoon Transform",
    "taa_to_haa": "Round-Taa to Haa Sakin",
    "two_fathah_stretch": "Two Fathah (1-Alif)",
    "symbol": "Quranic Symbols",
    "rasmul_khat": "Rasmul Khat",
  };

  @override
  String lessonCategoryLabel(String category) =>
      _categoryLabels[category] ?? category;

  static const Map<String, String> _ruleLabels = {
    "izhar": "Izhar (Clear Pronunciation)",
    "izhar_mutlaq": "Izhar Mutlaq",
    "idgham": "Idgham (Merging)",
    "idgham_ghunnah": "Idgham with Ghunnah",
    "idgham_no_ghunnah": "Idgham without Ghunnah",
    "iqlab": "Iqlab (Convert to Meem)",
    "ikhfa": "Ikhfa (Hidden Ghunnah)",
    "ikhfa_shafawi": "Ikhfa Shafawi",
    "idgham_shafawi": "Idgham Shafawi",
    "izhar_shafawi": "Izhar Shafawi",
    "qalqalah": "Qalqalah (Echoing Bounce)",
    "heavy": "Heavy Letter (Isti'la)",
    "istila": "Heavy Letter (Isti'la)",
    "ghunnah": "Ghunnah (Nasalization)",
    "wajib_ghunnah": "Wajib Ghunnah",
    "madd": "Madd (Elongation)",
    "madd_1": "1 Alif Madd",
    "madd_3": "3 Alif Madd",
    "madd_4": "4 Alif Madd",
    "madd_tabii": "Madd Tabi'i (1 Alif)",
    "madd_badal": "Madd Badal (1 Alif)",
    "madd_ewad": "Madd 'Iwad (1 Alif)",
    "madd_leen": "Madd Leen",
    "madd_aridi": "Madd 'Arid (3 Alif)",
    "madd_munfasil": "Madd Munfasil (3 Alif)",
    "madd_muttasil": "Madd Muttasil (4 Alif)",
    "madd_lazim": "Madd Lazim (4 Alif)",
    "1_alif": "1 Alif Madd",
    "3_alif": "3 Alif Madd",
    "4_alif": "4 Alif Madd",
    "madd_letter": "Madd Letters",
    "khara_harakat": "Standing Harakat",
    "leen_letter": "Leen Letters",
    "leen": "Leen Letters",
    "pur": "Raa Pur (Heavy)",
    "bareeq": "Raa Bareeq (Light)",
    "raa_pur": "Raa Pur (Heavy)",
    "raa_bareeq": "Raa Bareeq (Light)",
    "raa_rule": "Rules of Raa",
    "meem_sakin": "Meem Sakinah",
    "tanween": "Tanween",
    "lam_allah_pur": "Lam of Allah (Heavy)",
    "lam_allah_bareeq": "Lam of Allah (Light)",
    "shamsiyyah_rule": "Shamsiyyah Rule",
    "fathah": "Fathah ( َ )",
    "kasrah": "Kasrah ( ِ )",
    "dammah": "Dammah ( ُ )",
    "fathatain": "Fathatain ( ً )",
    "kasratain": "Kasratain ( ٍ )",
    "dammatain": "Dammatain ( ٌ )",
    "normal_jazm": "Sakin / Jazm ( ْ )",
    "hamzah_jazm": "Hamzah Sakinah",
    "normal_tashdid": "Tashdid ( ّ )",
    "imalah": "Imalah",
    "muqattaat": "Huruf al-Muqatta'at",
    "sukoon_transform": "Sukoon Transform (Waqf)",
    "waqf_sukoon": "Waqf Sukoon",
    "waqf_qalqalah": "Waqf with Qalqalah",
    "waqf_taa_marbootah": "Round-Taa to Haa Sakin",
    "waqf_alif_stretch": "Two Fathah 1-Alif Waqf",
    "waqf_symbol": "Quranic Waqf Symbol",
    "taa_to_haa": "Round-Taa to Haa Sakin",
    "two_fathah_stretch": "Two Fathah 1-Alif Waqf",
    "symbol": "Quranic Waqf Symbol",
    "rasmul_khat": "Rasmul Khat (Orthography)",
  };

  @override
  String tajweedRuleLabel(String key) =>
      _ruleLabels[key] ?? _categoryLabels[key] ?? key;

  @override
  String tajweedTagPillLabel(String tag) =>
      _ruleLabels[tag] ?? tag.replaceAll("_", " ").toUpperCase();

  // ─── Makhraj Atlas ──────────────────────────────────────────────────────
  @override
  String get makhrajAtlasTitle => "Makhraj & Tajweed Guide";
  @override
  String get makhrajAtlasSubtitle =>
      "17 Authentic Articulation Points & Core Tajweed Rules";
  @override
  String get makharij17Tab => "17 Makharij";
  @override
  String get tajweedSummaryTab => "Tajweed Summary";
  @override
  String get zoneAll => "All (17)";
  @override
  String get zoneJaufFilter => "Al-Jawf (Oral Cavity)";
  @override
  String get zoneHalqFilter => "Al-Halq (Throat)";
  @override
  String get zoneLisanFilter => "Al-Lisan (Tongue)";
  @override
  String get zoneShafatanFilter => "Ash-Shafatan (Lips)";
  @override
  String get zoneKhaishumFilter => "Al-Khaishum (Nasal)";
  @override
  String get findLetter => "Find Letter";
  @override
  String letterPicked(String letter) => "Letter: $letter";
  @override
  String get fiveMakhrajZonesTitle => "5 Main Makhraj Zones";
  @override
  String get all17Btn => "All 17";
  @override
  String get tapZoneInstruction =>
      "Tap any number or zone to view its Makhraj and letters.";
  @override
  String get maddLettersBadge => "Madd Letters";
  @override
  String get ghunnahBadge => "Ghunnah";
  @override
  String get audioNotAddedOrOffline =>
      "Audio not yet added or no internet connection";

  @override
  String makhrajZoneShortLabel(String zoneKey) {
    switch (zoneKey) {
      case "jauf":
        return "Al-Jawf";
      case "halq":
        return "Al-Halq";
      case "lisan":
        return "Al-Lisan";
      case "shafatan":
        return "Ash-Shafatan";
      case "khaishum":
        return "Al-Khaishum";
      default:
        return zoneKey;
    }
  }

  @override
  String makhrajZoneTitle(String zoneKey) {
    switch (zoneKey) {
      case "jauf":
        return "Al-Jawf — Empty Oral Cavity (1)";
      case "halq":
        return "Al-Halq — Throat (3)";
      case "lisan":
        return "Al-Lisan — Tongue (10)";
      case "shafatan":
        return "Ash-Shafatan — Both Lips (2)";
      case "khaishum":
        return "Al-Khaishum — Nasal Cavity (1)";
      default:
        return "";
    }
  }

  @override
  String makhrajZoneDetail(String zoneKey) {
    switch (zoneKey) {
      case "jauf":
        return "The 3 Madd letters (ا, و, ي) are elongated from the open space of the mouth and throat.";
      case "halq":
        return "Deep throat (ء, هـ), middle throat (ع, ح), and upper throat (غ, خ) — 6 letters in total.";
      case "lisan":
        return "The tongue root, middle, side edges, and tip produce 18 letters across 10 Makharij.";
      case "shafatan":
        return "Lower lip with upper teeth (ف) and both lips together (ب, م, و) — 4 letters.";
      case "khaishum":
        return "All nasal Ghunnah sounds (Noon/Meem Mushaddad, Idgham, Ikhfa, Iqlab) come through the nasal passage.";
      default:
        return "";
    }
  }

  @override
  List<({String title, String arabic, String rule, String tag})>
      get tajweedSummaryCards => const [
            (
              title: "7 Heavy (Isti'la) Letters",
              arabic: "خ ص ض ط ظ غ ق",
              rule:
                  "Always pronounced full-mouthed by raising the back of the tongue toward the upper palate (acronym: خُصَّ ضَغْطٍ قِظْ).",
              tag: "heavy",
            ),
            (
              title: "5 Qalqalah Letters",
              arabic: "ق ط ب ج د",
              rule:
                  "When carrying a Jazm (Sukoon) or stopping on them, pronounce with a clear echoing bounce (acronym: قُطْبُ جَدٍّ).",
              tag: "qalqalah",
            ),
            (
              title: "4 Rules of Noon Sakinah & Tanween",
              arabic: "نْ / ً ٍ ٌ",
              rule:
                  "1. Izhar (clear before 6 throat letters: \u2067ء هـ ع ح غ خ\u2069)\n2. Idgham (merge before 6 letters: \u2067ي ر م ل و ن\u2069)\n3. Iqlab (convert to Meem with Ghunnah before \u2067ب\u2069)\n4. Ikhfa (hidden nasal Ghunnah before the remaining 15 letters).",
              tag: "ghunnah",
            ),
            (
              title: "3 Rules of Meem Sakinah",
              arabic: "مْ",
              rule:
                  "1. Ikhfa Shafawi (soft lip closure with Ghunnah before ب)\n2. Idgham Shafawi (merge with Ghunnah before م)\n3. Izhar Shafawi (clear pronunciation without Ghunnah before the other 26 letters).",
              tag: "ikhfa",
            ),
            (
              title: "Lengths of Madd (Elongation)",
              arabic: "ا و ي · ٓ",
              rule:
                  "• 1 Alif: Madd letters, Standing Harakat, Madd Badal, Madd 'Iwad.\n• 3 Alif: Madd Munfasil & Madd 'Arid.\n• 4 Alif: Madd Muttasil & Madd Lazim.",
              tag: "madd",
            ),
            (
              title: "Raa (ر) Heavy & Light Rules",
              arabic: "رَ رُ · رِ",
              rule:
                  "• Pur (Heavy): When Raa has Fathah or Dammah, or Raa Sakinah follows a Fathah/Dammah.\n• Bareeq (Light): When Raa has Kasrah, or Raa Sakinah follows an original Kasrah with no heavy letter after it.",
              tag: "pur",
            ),
            (
              title: "Lam in the Name of Allah (اللّٰه)",
              arabic: "اللّٰه",
              rule:
                  "If preceded by Fathah or Dammah, the Lam of Allah is pronounced heavy (Pur); if preceded by Kasrah, it is pronounced light (Bareeq).",
              tag: "lam_allah_pur",
            ),
            (
              title: "Essential Waqf (Stopping) Signs",
              arabic: "مـ · ط · ج · ز · لا",
              rule:
                  "• مـ (Lazim): Compulsory stop • ط (Mutlaq): Better to stop • ج (Ja'iz): Permissible to stop or continue • ز/ص: Better to continue • لا: Do not stop here.",
              tag: "symbol",
            ),
          ];

  // ─── Makhraj Detail Sheet ───────────────────────────────────────────────
  @override
  String get savedToBookmarks => "Saved to bookmarks";
  @override
  String get removedFromBookmarks => "Removed from bookmarks";
  @override
  String get micPermissionNeeded => "Microphone permission is required";
  @override
  String get bookmarkTooltip => "Bookmark";
  @override
  String get listenPronunciation => "Listen";
  @override
  String get slowSpeed => "Slow (0.7x)";
  @override
  String get recordAndCompareTitle => "Record & Compare Your Voice";
  @override
  String get reRecord => "Re-record";
  @override
  String get qariVoice => "Qari's Voice";
  @override
  String get playing => "Playing...";
  @override
  String get listen => "Listen";
  @override
  String get myVoice => "My Voice";
  @override
  String get stopRecording => "Stop Recording";
  @override
  String get speakYourself => "Record Yourself";
  @override
  String get recordingDots => "Recording...";
  @override
  String get recordLabel => "Record";
  @override
  String get stopComparison => "Stop Comparison";
  @override
  String get playSequentially => "Play Back-to-Back (Qari → You)";
  @override
  String get letterFormsTitle => "Letter Shapes (Forms)";
  @override
  String get formIsolated => "Isolated";
  @override
  String get formInitial => "Initial";
  @override
  String get formMedial => "Medial";
  @override
  String get formFinal => "Final";
  @override
  String get teacherEditCustom => "Teacher Edit (Word, Makhraj & Audio)";
  @override
  String get teacherCreateCustom => "Teacher Note / Create Custom Version";

  // ─── Practice Hub & Letter Tracing ──────────────────────────────────────
  @override
  String get practiceHubTitle => "Daily Practice & Review";
  @override
  String get practiceHubSubtitle =>
      "Regular drills, weak letter revision & Arabic writing";
  @override
  String get letterTracingTitle => "Arabic Letter Writing Practice";
  @override
  String get letterTracingSubtitle =>
      "Trace letters from Alif to Yaa with your finger";
  @override
  String needsRevisionHeader(int count) => "Needs Revision ($count)";
  @override
  String get needsRevisionSubtitle =>
      "Letters and words missed in quizzes appear here";
  @override
  String get noWeakItemsMsg =>
      "Alhamdulillah! You have no weak letters right now.";
  @override
  String savedBookmarksHeader(int count) => "Saved Bookmarks ($count)";
  @override
  String get savedBookmarksSubtitle =>
      "Long press any letter or word to bookmark it";
  @override
  String get noBookmarksMsg => "No letters have been bookmarked yet.";
  @override
  String get chapterQuizzesTitle => "Chapter Quizzes";
  @override
  String get chapterQuizzesSubtitle =>
      "Take listening, visual, or Makhraj quizzes";
  @override
  String streakDaysCount(int days) => "$days-day streak";
  @override
  String todayPracticeCount(int done, int goal) =>
      "Today's practice: $done/$goal items";
  @override
  String quizzesCount(int count) =>
      "$count ${count == 1 ? 'quiz' : 'quizzes'}";
  @override
  String get chooseLetter => "Select Letter";
  @override
  String get tapToPracticeLetter =>
      "Tap any letter to jump directly to writing practice";
  @override
  String get letterWritingPractice => "Letter Writing Practice";
  @override
  String get noLettersFound => "No letters found";
  @override
  String get letterWritingTitle => "Letter Writing Practice";
  @override
  String get hideGuide => "Hide Guide";
  @override
  String get showGuide => "Show Guide";
  @override
  String get tracingHint =>
      "Trace over the dotted guide with your finger · right to left or top to bottom";
  @override
  String get undo => "Undo";
  @override
  String get clear => "Clear";
  @override
  String get thickPen => "Thick Pen";
  @override
  String get thinPen => "Thin Pen";
  @override
  String get next => "Next";

  // ─── Settings & Audio ───────────────────────────────────────────────────
  @override
  String get settingsTitle => "Audio Cache & Settings";
  @override
  String get settingsSubtitle =>
      "All data is stored locally · Only audio is cached from online";
  @override
  String get currentRoleTeacher => "Current Role: Teacher / Qari Mode";
  @override
  String get currentRoleLearner => "Current Role: Learner Mode";
  @override
  String get teacherModeDesc =>
      "Student roster, lesson logs, classroom board & voice studio active.";
  @override
  String get learnerModeDesc =>
      "Continuous practice, weak letter revision, writing & quizzes active.";
  @override
  String get learnerModePill => "Learner Mode";
  @override
  String get teacherModePill => "Teacher Mode";
  @override
  String get webAudioStreaming => "Web Audio Streaming";
  @override
  String get webAudioStreamingSub =>
      "Recitations stream directly online in your browser";
  @override
  String get webAudioNotice =>
      "On the web version, Qari recitations stream directly from the cloud; offline file downloads are available on the mobile app.";
  @override
  String get offlineAudioCache => "Offline Audio Cache";
  @override
  String get offlineAudioCacheSub =>
      "Download audio to listen to recitations without internet";
  @override
  String get downloadCacheLabel => "Download Cache";
  @override
  String get teacherRecordingsLabel => "Teacher Recordings";
  @override
  String filesCount(int count) => "$count ${count == 1 ? 'file' : 'files'}";
  @override
  String get downloadAll => "Download All";
  @override
  String get clearRemoteCache => "Clear Remote Cache";
  @override
  String get remoteCacheCleared =>
      "Remote audio cache cleared (local recordings preserved)";
  @override
  String get readingDisplaySettings => "Reading & Display Settings";
  @override
  String get languageLabel => "Language";
  @override
  String get langEnglishOption => "English";
  @override
  String get langBanglaOption => "Bangla";
  @override
  String get themeLabel => "Theme";
  @override
  String get themeSystem => "System";
  @override
  String get themeLight => "Light";
  @override
  String get themeDark => "Tahajjud";
  @override
  String get arabicScriptType => "Arabic Script Style";
  @override
  String get teacherAudioStudio => "Teacher Audio Studio";
  @override
  String get qariAudioDashboard => "Qari Audio Dashboard";
  @override
  String get qariAudioDashboardSub =>
      "Noorani & Nadiatul Qaida audio coverage & recording";
  @override
  String get cloudQariLoginTitle => "Cloud Qari Login (Optional)";
  @override
  String get cloudQariLoginDesc =>
      "No login is needed for offline recording. Sign in with an authorized Qari email and studio passcode to publish to Cloud R2.";
  @override
  String get qariEmailLabel => "Qari Email";
  @override
  String get studioPasscodeLabel => "Studio Passcode";
  @override
  String get enterPasscodeToSwitch => "Enter passcode to update session";
  @override
  String get enterPasscodeHint => "Enter passcode";
  @override
  String get logout => "Sign Out";
  @override
  String get loginSave => "Sign In / Save";
  @override
  String get cloudSessionCleared => "Cloud session cleared";
  @override
  String cloudLoginSuccess(String who) => "Cloud sign-in successful: $who";
  @override
  String signedInActive(String email) => "Signed in • $email";
  @override
  String emailSavedPasscodeNeeded(String email) =>
      "Email saved ($email) • Enter passcode to upload";
  @override
  String get offlineModeLoginOptional => "Offline Mode (Login Optional)";

  // ─── Teacher, Student & Classroom Board ─────────────────────────────────
  @override
  String get teacherWorkspaceTitle => "Teaching & Student Roster";
  @override
  String get teacherWorkspaceSubtitle =>
      "All data is stored offline on your device";
  @override
  String get openClassroomBoardSub =>
      "Teach directly on the board with large letters & pen";
  @override
  String studentsHeader(int count) => "Students ($count)";
  @override
  String get noStudentsYet => "No students added yet";
  @override
  String get noStudentsDesc =>
      "Add students below to track each student's lessons, weak letters, and progress.";
  @override
  String get newStudent => "New Student";
  @override
  String get addNewStudent => "Add New Student";
  @override
  String get studentNameRequired => "Student Name *";
  @override
  String get studentNameHint => "e.g., Abdur Rahman";
  @override
  String get addToList => "Add to Roster";
  @override
  String masteredShort(int count) => "Mastered $count";
  @override
  String masteredColon(int count) => "Mastered: $count";
  @override
  String revisionColon(int count) => "Revision: $count";
  @override
  String get deleteStudentTitle => "Delete student?";
  @override
  String deleteStudentConfirm(String name) =>
      "$name and all lesson logs will be deleted.";
  @override
  String get deleteBtn => "Delete";
  @override
  String currentLessonLabel(int order, String title) =>
      "Current Lesson: Lesson $order — $title";
  @override
  String get selectLesson => "Select Lesson";
  @override
  String get startLesson => "Start Lesson";
  @override
  String get boardBtn => "Board";
  @override
  String sabakHistory(int count) => "Lesson History ($count)";
  @override
  String get newNote => "New Note";
  @override
  String get noSabakNotes => "No lesson logs saved yet.";
  @override
  String get newSabakNoteTitle => "New Lesson Note";
  @override
  String get chooseLessonField => "Select Lesson";
  @override
  String lessonOptionLabel(int order, String title) =>
      "Lesson $order: $title";
  @override
  String get teacherCommentLabel => "Teacher's Note";
  @override
  String get saveShort => "Save";
  @override
  String get classroomBoardSabakNote =>
      "Completed lesson from Classroom Board";
  @override
  String get sabakRecordSaved => "Lesson record saved";
  @override
  String get togglePronunciation => "Toggle Pronunciation";
  @override
  String get paperBoard => "Paper Board";
  @override
  String get chalkboardMode => "Chalkboard Mode";
  @override
  String get canRead => "Mastered";
  @override
  String get needsRepeat => "Review";
  @override
  String get finishSabak => "Finish Lesson";
  @override
  String get penTool => "Pen";
  @override
  String get eraseMarks => "Erase Marks";

  // ─── Admin Studio & Add Item Sheet ──────────────────────────────────────
  @override
  String get qariAudioStudio => "Qari Audio Studio";
  @override
  String get audioCoverage => "Audio Coverage";
  @override
  String audioAddedItemsCount(int uploaded, int total) =>
      "$uploaded / $total items have audio";
  @override
  String chaptersHeader(int count) => "Chapters ($count)";
  @override
  String audioCompletedRatio(int uploaded, int total) =>
      "$uploaded / $total audio completed";
  @override
  String customWordsCount(int count) =>
      "$count custom ${count == 1 ? 'word' : 'words'}";
  @override
  String get openBtn => "Open";
  @override
  String get ustadQariVoiceStudio => "Teacher & Qari Voice Studio";
  @override
  String itemCounterId(int idx, int total, String id) =>
      "Item $idx/$total · $id";
  @override
  String get previous => "Previous";
  @override
  String get offlineLocalRecSaved => "Offline local recording saved";
  @override
  String audioReadyVersion(int version) => "Audio ready (v$version)";
  @override
  String get noAudioRecordedYet => "No audio recorded yet";
  @override
  String recordingTimer(String sec) => "Recording voice... 00:$sec";
  @override
  String get recordingComplete => "Done Recording";
  @override
  String readyFileSize(String kb) => "Ready · $kb KB";
  @override
  String get recordNow => "Record Now";
  @override
  String get fileBtn => "File";
  @override
  String savingPercent(int pct) => "Saving... $pct%";
  @override
  String get saveOffline => "Save Offline";
  @override
  String get uploadToCloud => "Upload to Cloud";
  @override
  String get prevItem => "Previous Item";
  @override
  String get nextItem => "Next Item";
  @override
  String get editWordAndMakhraj => "Edit Word & Makhraj";
  @override
  String get addWordAndMakhraj => "Add Word & Makhraj";
  @override
  String get livePreview => "Live Preview";
  @override
  String get pronunciationPreview => "Pronunciation Preview";
  @override
  String get arabicWordIndoPakRequired => "Arabic Word / Letter (Indo-Pak) *";
  @override
  String get arabicWordHint => "e.g., بَ or كِتَابٌ";
  @override
  String get arabicWordValidation => "Arabic word or letter is required";
  @override
  String get addSeparateUthmani => "Add Uthmani script separately";
  @override
  String get pronunciationPrimaryRequired => "English Pronunciation *";
  @override
  String get pronunciationPrimaryHint => "e.g., Ba, Kitabun";
  @override
  String get pronunciationPrimaryValidation =>
      "English pronunciation is required";
  @override
  String get pronunciationSecondaryOptional =>
      "Bangla Pronunciation (Optional)";
  @override
  String get pronunciationSecondaryHint => "Optional Bangla transliteration";
  @override
  String get tajweedCategoryLabel => "Tajweed Category";
  @override
  List<({String value, String label})> get tajweedCategoryOptions => const [
        (value: "none", label: "General Letter / Word"),
        (value: "heavy", label: "Heavy / Isti'la Letter"),
        (value: "qalqalah", label: "Qalqalah"),
        (value: "ghunnah", label: "Ghunnah"),
        (value: "wajib_ghunnah", label: "Wajib Ghunnah (نّ, مّ)"),
        (value: "madd", label: "Madd (Elongation)"),
        (value: "ikhfa", label: "Ikhfa"),
        (value: "idgham", label: "Idgham"),
        (value: "iqlab", label: "Iqlab"),
        (value: "meem_sakin", label: "Meem Sakinah"),
        (value: "raa_rule", label: "Rules of Raa"),
      ];
  @override
  String get learnerGuidanceOptional => "Guidance for learners (Optional)";
  @override
  String get makhrajPreset17 => "Makhraj Preset (17)";
  @override
  String get makhrajNotApplicable => "Makhraj not applicable";
  @override
  String get customMakhraj => "Custom Makhraj";
  @override
  String get makhrajTitleRequired => "Makhraj Title *";
  @override
  String get makhrajTitleValidation => "Makhraj title is required";
  @override
  String get makhrajGuideRequired => "Articulation Guide *";
  @override
  String get makhrajGuideValidation => "Makhraj description is required";
  @override
  String get recordVoiceOffline => "Record Voice (Offline)";
  @override
  String get savingDots => "Saving...";
  @override
  String get itemUpdated => "Word & Makhraj updated";
  @override
  String get itemSavedLocally => "New word added locally";
  @override
  String saveError(String err) => "Failed to save: $err";
  @override
  String get deleteItemTitle => "Delete this word?";
  @override
  String deleteItemBody(String arabic, String translit) =>
      "\"$arabic\" ($translit) will be removed from this lesson.";

  // ─── Quiz Screen, Bodies & Generator ────────────────────────────────────
  @override
  String get practiceQuiz => "Practice Quiz";
  @override
  String get notEnoughQuizItems => "Not enough items available for a quiz";
  @override
  String quizQuestionTitle(bool isRetry, int idx, int total) =>
      "${isRetry ? 'Mistake Review' : 'Question'} $idx / $total";
  @override
  String get enableQuizSound => "Enable quiz sound";
  @override
  String get muteQuizSound => "Mute quiz sound";
  @override
  String get viewResults => "View Results";
  @override
  String get nextQuestion => "Next Question";
  @override
  String get quizTypeMixed => "Mixed Quiz";
  @override
  String get quizTypeListening => "Listening";
  @override
  String get quizTypeVisual => "Visual";
  @override
  String get quizTypeMakhraj => "Makhraj";
  @override
  String get badgeAudioVerify => "Listening Check";
  @override
  String get badgeVisualVerify => "Visual Check";
  @override
  String get badgePickAudio => "Voice Selection";
  @override
  String get badgeMakhrajVerify => "Makhraj Check";
  @override
  String get badgeTajweedPron => "Tajweed & Pronunciation";
  @override
  String get badgeVoiceVsLetter => "Voice vs Letter";
  @override
  String get badgeTrueFalse => "True or False";
  @override
  String get badgeAssemble => "Word Building";
  @override
  String get badgeMatchAudio => "Audio Matching";
  @override
  String get badgeMatchPairs => "Pair Matching";
  @override
  String get slow07x => "0.7x Slow";
  @override
  String get feedbackCorrect => "Masha'Allah! Correct Answer";
  @override
  String get feedbackWrong => "Look a bit closer";
  @override
  String get listenHeardVoice => "Listen to Heard Voice";
  @override
  String get listenYourAnswer => "Listen to Your Answer";
  @override
  String get listenCorrectVoice => "Listen to Correct Voice";
  @override
  String get listenCorrectAnswer => "Listen to Correct Answer";
  @override
  String get quizResultsTitle => "Quiz Results";
  @override
  String get stars3Msg => "Masha'Allah! Outstanding Mastery!";
  @override
  String get stars2Msg => "Alhamdulillah! Very Well Done!";
  @override
  String get stars1Msg => "Insha'Allah! Practice a little more!";
  @override
  String scoreDisplay(int score, int total) => "Score: $score / $total";
  @override
  String newlyMasteredPill(int count) => "Newly Mastered: $count";
  @override
  String bestStreakPill(int count) => "Best Streak: ${count}x";
  @override
  String needsMorePracticeCount(int count) => "Needs more practice ($count):";
  @override
  String retryMistakesOnly(int count) => "Retry Mistakes Only ($count)";
  @override
  String get tryAgain => "Try Again";
  @override
  String get backToLesson => "Back to Chapter";
  @override
  String get trueLabel => "True";
  @override
  String get falseLabel => "False";
  @override
  String get yourAssembledLetters => "Your arranged letters (right to left):";
  @override
  String get correctOrderRtl => "Correct order (right → left):";
  @override
  String get clearBtn => "Clear";
  @override
  String get verifyBtn => "Check";
  @override
  String voiceNum(int n) => "Voice $n";
  @override
  String get tapToListen => "Tap to listen";
  @override
  String get selectBtn => "Select";
  @override
  String get quizPromptPickArabicAudio =>
      "Listen to the pronunciation and select the correct letter or word";
  @override
  String quizPromptPickArabicVisual(String translit) =>
      "Which of the following matches the pronunciation '$translit'?";
  @override
  String get quizPromptMakhraj =>
      "What is the correct Makhraj (articulation point) of this letter?";
  @override
  String get quizPromptTajweedRule =>
      "Which Tajweed rule applies to this item?";
  @override
  String get quizPromptPronunciation =>
      "What is the correct pronunciation of this Arabic item?";
  @override
  String get quizPromptAssemble =>
      "Which letters form this compound word from right to left? Tap in order";
  @override
  String get quizPromptPickAudio =>
      "Which voice matches the correct pronunciation above? Listen and select";
  @override
  String get quizPromptAudioTF =>
      "Listen to the voice — does it match the Arabic above?";
  @override
  String get quizClaimAudioMatch =>
      "Does the voice you heard match the Arabic above?";
  @override
  String quizExplanationAudioTrue(String arabic, String exp) =>
      "The correct voice was played ($arabic) • $exp";
  @override
  String quizExplanationAudioFalse(
    String translit,
    String arabic,
    String exp,
  ) =>
      "'$translit' ($arabic) was played instead • $exp";
  @override
  String get quizPromptVerifyClaim =>
      "Verify the statement — True or False?";
  @override
  String quizClaimRuleApplies(String rule) => "The '$rule' rule applies here.";
  @override
  String get quizPromptVerifyPron =>
      "Verify the pronunciation — True or False?";
  @override
  String quizClaimPronIs(String translit) =>
      "Its pronunciation is: '$translit'";
  @override
  String get quizPromptMatchAudio =>
      "Listen to the voices on the left and match them to the Arabic on the right";
  @override
  String get quizExpMatchAudioDone =>
      "All voices matched to their Arabic items!";
  @override
  String get quizPromptMatchPairs =>
      "Match the Arabic items on the right with their pronunciation on the left";
  @override
  String get quizExpMatchPairsDone => "All pairs matched! Revision complete.";
  @override
  String expPronunciation(String val) => "Pronunciation: $val";
  @override
  String expRule(String val) => "Rule: $val";
  @override
  String expMakhraj(String val) => "Makhraj: $val";

  // ─── Cubits & Data Sources ──────────────────────────────────────────────
  @override
  String errRecordStart(String e) => "Could not start recording: $e";
  @override
  String errRecordStop(String e) => "Failed to stop recording: $e";
  @override
  String errFilePick(String e) => "Failed to pick file: $e";
  @override
  String errPreviewPlay(String e) => "Failed to play preview: $e";
  @override
  String get errRecordOrSelectFirst =>
      "Please record or select an audio file first.";
  @override
  String get msgSavedOfflineAudio => "Saved on device as offline audio!";
  @override
  String get msgPublishedToCloud => "Audio published to cloud & cached!";
  @override
  String get errRecordingFileMissing => "Recording file not found.";
  @override
  String get errSelectedAudioMissing => "Selected audio file not found.";
  @override
  String get errFileTooLarge10Mb => "Audio file cannot exceed 10 MB.";
  @override
  String errUnsupportedFormat(String ext) => "Unsupported format .$ext";
  @override
  String errCloudLoginFailed(String code) => "Cloud sign-in failed ($code)";
  @override
  String errCloudLoginNetwork(String msg) =>
      "Cloud sign-in failed due to network error: $msg";
  @override
  String get errUploadMissingEmail =>
      "Please add an authorized Qari email in Settings to upload to the cloud.";
  @override
  String get errUploadMissingSession =>
      "Please sign in with your Qari email and passcode in Settings to upload to the cloud.";

  // ─── Multi-Teacher Audio & Global Studio ────────────────────────────────
  @override
  String get errGoogleSignInUnsupported =>
      "Google Sign-In is only supported on Android, iOS, and Web.";
  @override
  String get errGoogleSignInMissingToken =>
      "Could not obtain a Google ID token. Please try again.";
  @override
  String get errGoogleSignInFailed =>
      "Google Sign-In failed. Please try again.";
  @override
  String get audioTeacherSectionTitle => "Audio Teacher (Qari)";
  @override
  String get currentAudioTeacherLabel => "Active Global Teacher";
  @override
  String get officialDefaultQari => "Official Default Qari";
  @override
  String get officialDefaultQariSub =>
      "Authentic built-in Noorani & Nadiatul Qaida voice";
  @override
  String get chooseTeacherOrJoinBtn => "Choose Teacher / Join with Code";
  @override
  String get fallbackToDefaultTitle => "Fallback to Official Qari";
  @override
  String get fallbackToDefaultSub =>
      "Play Official Qari audio for items not yet recorded by your teacher";
  @override
  String get selectAudioTeacherTitle => "Choose Audio Teacher";
  @override
  String selectLessonTeacherTitle(String lessonTitle) =>
      "Audio for $lessonTitle";
  @override
  String get useGlobalTeacherBtn => "Use Global Teacher";
  @override
  String get activeTeacherLabel => "Active Teacher";
  @override
  String get thisLessonOverrideBadge => "This Lesson";
  @override
  String get myPrivateTeachersTitle => "My Teachers (Joined via Code)";
  @override
  String get joinWithCodeBtn => "Join with Code";
  @override
  String get enterTeacherCodeTitle => "Join Teacher with Code";
  @override
  String get enterTeacherCodeHint => "e.g. USTAD-4829";
  @override
  String get teacherJoinedSuccess => "Teacher added to My Teachers!";
  @override
  String get noJoinedTeachersYet =>
      "No private teachers joined yet. Enter a teacher's code to listen to their lessons.";
  @override
  String get verifiedPublicTeachersTitle => "Verified Public Teachers";
  @override
  String get searchTeachersHint => "Search teacher by name, title or country...";
  @override
  String get noMatchingTeachersFound =>
      "No verified teachers match this filter yet.";
  @override
  String get verifiedBadge => "Verified";
  @override
  String get privateBadge => "Private";
  @override
  String get pendingReviewBadge => "Under Review";
  @override
  String get changesRequestedBadge => "Needs Revision";
  @override
  String get previewVoiceBtn => "Preview";
  @override
  String get stopPreviewBtn => "Stop";
  @override
  String approvedLessonsSummary(int count) =>
      "$count ${count == 1 ? 'lesson' : 'lessons'} verified";
  @override
  String get lessonVerifiedBadge => "Lesson Verified";
  @override
  String get reportAudioTitle => "Report Audio / Teacher";
  @override
  String get reportReasonIncorrect => "Incorrect pronunciation / Tajweed";
  @override
  String get reportReasonQuality => "Poor audio quality / noise";
  @override
  String get reportReasonOther => "Inappropriate or other issue";
  @override
  String get reportDetailsHint => "Optional details (item or timestamp)";
  @override
  String get submitReportBtn => "Submit Report";
  @override
  String get reportSubmittedSuccess =>
      "Thank you. Your report has been submitted for review.";
  @override
  String get signInWithGoogleTeacherBtn => "Sign in with Google (Gmail)";
  @override
  String get signInWithGoogleTeacherSub =>
      "Record Noorani & Nadiatul lessons in your voice and share with students";
  @override
  String get staffPasscodeSignInBtn => "Staff Passcode Login";
  @override
  String get teacherAudioWorkspaceTitle => "My Teacher Workspace";
  @override
  String get studentJoinCodeLabel => "Student Join Code";
  @override
  String get copyCodeBtn => "Copy";
  @override
  String get codeCopiedMsg => "Teacher Join Code copied!";
  @override
  String get rotateCodeBtn => "Rotate Code";
  @override
  String get codeRotatedMsg => "New Teacher Join Code generated!";
  @override
  String get editProfileBtn => "Edit Profile";
  @override
  String get displayNameLabel => "Display Name";
  @override
  String get qualificationLabel => "Qualification / Madrasa";
  @override
  String get countryLabel => "Country / Region";
  @override
  String get bioLabel => "Short Bio";
  @override
  String get submitPublicBtn => "Submit Public";
  @override
  String get submitPublicTermsTitle => "Submit Lesson to Public Directory";
  @override
  String get submitPublicTermsBody =>
      "Confirm that all audio in this lesson is your own authentic recitation, follows Tajweed rules accurately, and is provided free for learners worldwide. Scholars will verify it before publishing.";
  @override
  String get lessonSubmittedForReviewMsg =>
      "Lesson submitted for verification!";
  @override
  String get completeLessonToSubmitHint =>
      "Record 100% of items in a lesson to submit it to the Public Directory";
  @override
  String get audioTeacherPillPrefix => "Voice";
  @override
  String get teacherCloudStudioCardTitle => "Teacher Cloud Studio & Join Code";
  @override
  String get teacherCloudStudioSignedOutDesc =>
      "Sign in with Gmail inside the app to get your Student Join Code, upload voice lessons, and submit completed lessons to the Public Directory.";
  @override
  String get openAudioStudioAndSubmissionsBtn =>
      "Open Audio Studio & Public Submissions";
  @override
  String get generateNewCodeBtn => "Generate New Code";
  @override
  String get signInToSubmitPublicBtn => "Sign in to Submit Public";
  @override
  String submitPublicProgressBtn(int uploaded, int total) =>
      "Submit Public ($uploaded/$total)";
  @override
  String get completeLessonBeforeSubmitMsg =>
      "Record and upload 100% of items in this lesson first to submit it to the Public Directory.";
  @override
  String get workspaceSyncFailedMsg =>
      "Could not sync Teacher Workspace from server. Check connection or deploy the latest backend.";
  @override
  String get retryBtn => "Retry";
  @override
  String get areYouATeacherCta => "Are you a Teacher? Sign in & Provide Audio";
  @override
  String get completeQariProfileTitle => "Confirm Your Full Qari Name";
  @override
  String get completeQariProfileDesc =>
      "Students and reviewers will see this name to recognize your recitations. Type your full name as you want it displayed.";
  @override
  String get fullQariNameLabel => "Full Name (Qari / Ustad) *";
  @override
  String get fullQariNameHint => "e.g., Qari Maulana Abdur Rahman";
  @override
  String get fullQariNameValidation =>
      "Please enter your full name (at least 2 characters).";
  @override
  String get saveFullNameBtn => "Save Full Name";
  @override
  String get keepCurrentNameBtn => "Keep for Now";
  @override
  String get qariProfileSavedMsg => "Qari profile updated!";
}
