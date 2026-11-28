import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";

/// Complete Bangla localization strings preserving authentic pedagogical terms.
class AppStringsBn extends AppStrings {
  const AppStringsBn();

  @override
  String get languageCode => "bn";

  @override
  String digits(dynamic input) => BanglaNumeralHelper.toBanglaDigits(input);

  // ─── App & Shell ────────────────────────────────────────────────────────
  @override
  String get appTitle => "সহজ কুরআন শিক্ষা (কায়দা)";
  @override
  String get navLessons => "পাঠ";
  @override
  String get navStudents => "শিক্ষার্থী";
  @override
  String get navPractice => "অনুশীলন";
  @override
  String get navMakhraj => "মাখরাজ";
  @override
  String get navSettings => "অডিও ও সেটিংস";

  // ─── Tracks ─────────────────────────────────────────────────────────────
  @override
  String get trackNoorani => "নূরানী কায়দা";
  @override
  String get trackNadiatul => "নাদিয়াতুল কায়দা";
  @override
  String get trackNooraniShort => "নূরানী";
  @override
  String get trackNadiatulShort => "নাদিয়াতুল";

  // ─── Home Screen ────────────────────────────────────────────────────────
  @override
  String get homeTitle => "সহজ কুরআন শিক্ষা";
  @override
  String get homeSubtitle =>
      "নূরানী ও নাদিয়াতুল কায়দা · সম্পূর্ণ অফলাইন পাঠ্যক্রম";
  @override
  String get roleTeacher => "উস্তাদ";
  @override
  String get roleLearner => "শিক্ষার্থী";
  @override
  String get curriculumLoadError => "পাঠ্যসূচী লোড করতে সমস্যা হয়েছে";
  @override
  String get retry => "আবার চেষ্টা করুন";
  @override
  String lessonsCountBadge(int count) => "${digits(count)}টি পাঠ";
  @override
  String chaptersCountBadge(int count) => "${digits(count)}টি অধ্যায়";
  @override
  String get teacherPanelBadge => "উস্তাদ পাঠদান প্যানেল";
  @override
  String trackContinueBadge(String trackTitle) =>
      "$trackTitle · ধারাবাহিক চর্চা";
  @override
  String lessonNumberedTitle(int order, String title) =>
      "পাঠ ${digits(order.toString().padLeft(2, '0'))}: $title";
  @override
  String streakDays(int days) => "${digits(days)} দিন ধারাবাহিক";
  @override
  String completedItemsRatio(int done, int total) =>
      "সম্পন্ন ${digits(done)}/${digits(total)}";
  @override
  String get openSabak => "সবক খুলুন";
  @override
  String get continueLearning => "পড়া চালিয়ে যান";
  @override
  String revisionCount(int count) => "পুনরাবৃত্তি (${digits(count)})";
  @override
  String ayahDuaCount(int count) => "${digits(count)}টি আয়াত/দু'আ";
  @override
  String letterWordCount(int count) => "${digits(count)}টি হরফ/শব্দ";
  @override
  String get offlineBadge => "অফলাইন";
  @override
  String get nadiatulStage1 => "পর্যায় ১ · হরফ ও মুরাক্কাব পরিচিতি";
  @override
  String get nadiatulStage2 => "পর্যায় ২ · হরকত, তানবীন ও মাদ";
  @override
  String get nadiatulStage3 => "পর্যায় ৩ · তাশদীদ ও তাজবীদের কায়দা";
  @override
  String get nadiatulStage4 => "পর্যায় ৪ · রসমুল খত ও পূর্ণ তিলাওয়াত";
  @override
  String get nooraniStage1 => "পর্যায় ১ · হরফ, হরকত ও মুরাক্কাব";
  @override
  String get nooraniStage2 => "পর্যায় ২ · মাদ, জযম ও তাশদীদ";
  @override
  String get nooraniStage3 => "পর্যায় ৩ · তাজবীদের মূল কায়দাসমূহ";
  @override
  String get nooraniStage4 => "পর্যায় ৪ · সালাতের দু'আ ও সূরা তিলাওয়াত";

  // ─── Lesson Screen ──────────────────────────────────────────────────────
  @override
  String lessonTrackSubtitle(int order, String trackName) =>
      "পাঠ ${digits(order.toString().padLeft(2, '0'))} · $trackName";
  @override
  String get classroomBoard => "ক্লাসরুম বোর্ড";
  @override
  String get focusMode => "ফোকাস মোড";
  @override
  String get ustadTools => "উস্তাদ টুলস";
  @override
  String get offlineAudioReady => "অফলাইন অডিও প্রস্তুত";
  @override
  String get downloadLessonAudio => "অধ্যায়ের অডিও ডাউনলোড";
  @override
  String get lessonAndScriptSettings => "পাঠ ও স্ক্রিপ্ট সেটিংস";
  @override
  String get newWord => "নতুন শব্দ";
  @override
  String studentLabel(String name) => "শিক্ষার্থী: $name";
  @override
  String get saveSabak => "সবক সংরক্ষণ";
  @override
  String saveSabakDialogTitle(String name) => "$name — সবক সংরক্ষণ";
  @override
  String lessonLabel(String title) => "পাঠ: $title";
  @override
  String get teacherNotesNextGoal => "উস্তাদের মন্তব্য / পরবর্তী লক্ষ্য";
  @override
  String get teacherNotesHint =>
      "যেমন: মাদের টান ভালো হয়েছে, ক্বলক্বলাহ চর্চা করবে";
  @override
  String get cancel => "বাতিল";
  @override
  String get saveBtn => "সংরক্ষণ করুন";
  @override
  String get sabakSavedSuccess => "সবক সফলভাবে সংরক্ষিত হয়েছে";
  @override
  String get audioStudioActive => "অডিও স্টুডিও সক্রিয়";
  @override
  String get missingAudioFilter => "অডিও বাকি";
  @override
  String get lessonDisplaySettings => "পাঠ প্রদর্শনী সেটিংস";
  @override
  String get indopakScript => "ইন্দোপাক হরফ";
  @override
  String get uthmaniScript => "উসমানী হরফ";
  @override
  String get indopakShort => "ইন্দোপাক";
  @override
  String get uthmaniShort => "উসমানী";
  @override
  String get showTransliteration => "বাংলা উচ্চারণ দেখান";
  @override
  String get showTajweedColors => "তাজবীদ রং চিহ্ন দেখান";
  @override
  String get audioRecordingStudio => "অডিও রেকর্ডিং স্টুডিও";
  @override
  String get tapLetterToRecord => "যেকোনো হরফে চাপ দিয়ে কণ্ঠ রেকর্ড করুন";
  @override
  String get addNewWordAndMakhraj => "নতুন শব্দ ও মাখরাজ যোগ";
  @override
  String get openClassroomBoard => "ক্লাসরুম বোর্ড খুলুন";

  // ─── Playback Bar ───────────────────────────────────────────────────────
  @override
  String get pause => "থামান";
  @override
  String get continuousPlay => "ধারাবাহিক";
  @override
  String get changeSpeed => "গতি পরিবর্তন";
  @override
  String get repeatTooltip => "পুনরাবৃত্তি";
  @override
  String get quiz => "কুইজ";

  // ─── Lesson Views ───────────────────────────────────────────────────────
  @override
  String get studioTapHint =>
      "স্টুডিও মোড: যেকোনো হরফে চাপ দিয়ে কণ্ঠ রেকর্ড করুন";
  @override
  String get learnerTapHint =>
      "শুনতে চাপুন • মাখরাজ, লেখা ও তুলনার জন্য চেপে ধরে রাখুন";
  @override
  String get noMissingAudioInLesson => "এই অধ্যায়ে কোনো অডিও বাকি নেই!";
  @override
  String get noMissingAudioInFilter => "এই ফিল্টারে কোনো অডিও বাকি নেই!";
  @override
  String get noItemsFound => "কোনো আইটেম পাওয়া যায়নি";
  @override
  String get noAyahsFound => "কোনো আয়াত পাওয়া যায়নি";
  @override
  String get noRulesFound => "কোনো নিয়ম পাওয়া যায়নি";
  @override
  String allCount(int count) => "সকল (${digits(count)})";
  @override
  String allRulesCount(int count) => "সকল নিয়ম (${digits(count)})";
  @override
  String get heavyLettersFilter => "মোটা হরফ (৭টি)";
  @override
  String get qalqalahFilter => "ক্বলক্বলাহ (৫টি)";
  @override
  String get dualHeavyQalqalahTooltip => "মোটা ও ক্বলক্বলাহ উভয়ই";
  @override
  String get deconstructChip => "বিশ্লেষণ";
  @override
  String get contrastWarning =>
      "সতর্কতা: নিকটবর্তী মাখরাজের হরফের উচ্চারণ সতর্কতার সাথে পৃথক করুন।";
  @override
  String get heavyLetterBadge => "মোটা হরফ";
  @override
  String get lightLetterBadge => "পাতলা হরফ";
  @override
  String get audioReady => "অডিও প্রস্তুত";
  @override
  String get noRecording => "রেকর্ড নেই";
  @override
  String get waslLabel => "ওয়াসল (মিলিয়ে পড়া)";
  @override
  String get waqfLabel => "ওয়াকফ (থেমে পড়া)";
  @override
  String get waqfSymbolBadge => "ওয়াকফের সংকেত";
  @override
  String get rasmulKhatPronounced => "রসমুল খত (উচ্চারণ)";
  @override
  String get rasmulKhatWritten => "রসমুল খত (লিখিত)";
  @override
  String get tajweedRuleDefault => "তাজবীদ নিয়ম";

  static const Map<String, String> _categoryLabels = {
    // Vowel / Grid
    "fathah": "যবর ( َ )",
    "kasrah": "যের ( ِ )",
    "dammah": "পেশ ( ُ )",
    "fathatain": "দুই যবর ( ً )",
    "kasratain": "দুই যের ( ٍ )",
    "dammatain": "দুই পেশ ( ٌ )",
    "word_practice": "শব্দ মশক",
    "madd_letter": "মাদের হরফ",
    "khara_harakat": "খাড়া হরকত",
    "leen_letter": "লীনের হরফ",
    "contrast": "উচ্চারণের পার্থক্য",
    "qalqalah": "ক্বলক্বলাহ (৫ হরফ)",
    "normal_jazm": "সাধারণ জযম",
    "hamzah_jazm": "হামযাহ",
    "silent_before_jazm": "সাকিন নিয়ম",
    "wajib_ghunnah": "ওয়াজিব গুন্নাহ",
    "normal_tashdid": "সাধারণ তাশদীদ",
    "shamsiyyah_rule": "শামসিয়্যাহ",
    "lam_allah_pur": "আল্লাহর লাম (মোটা)",
    "lam_allah_bareeq": "আল্লাহর লাম (চিকন)",
    // Compound
    "alif_join": "আলিফ যুক্ত",
    "waw_yaa_join": "ওয়াও ও ইয়া যুক্ত",
    "letter_heads": "হরফের মাথা",
    "two_letter": "২ হরফ",
    "three_letter": "৩ হরফ",
    "multi_letter": "বহু হরফ",
    // Contrast
    "sound_contrast": "উচ্চারণের পার্থক্য",
    "makhraj_drill": "মাখরাজ অনুশীলন",
    // Recitation
    "salah_dua": "সালাতের দু'আ",
    "tashahhud_darood": "তাশাহহুদ ও দরূদ",
    "dua_masura_qunoot": "মা'ছূরাহ ও কুনূত",
    "fatihah": "সূরা আল-ফাতিহা",
    "naas": "সূরা আন-নাস",
    "falaq": "সূরা আল-ফালাক্ব",
    "ikhlas": "সূরা আল-ইখলাস",
    "lahab": "সূরা আল-লাহাব",
    "nasr": "সূরা আন-নাসর",
    "kafirun": "সূরা আল-কাফিরূন",
    "kawsar": "সূরা আল-কাওছার",
    "maun": "সূরা আল-মা'ঊন",
    "quraish": "সূরা কুরাইশ",
    "feel": "সূরা আল-ফীল",
    "verse_waqf": "আয়াত ও ওয়াকফ",
    "dua_quranic": "কুরআনী দু'আ",
    // Tajweed Rules
    "1_alif": "১ আলিফ",
    "3_alif": "৩ আলিফ",
    "4_alif": "৪ আলিফ",
    "muqattaat": "হরুফে মুকাত্তাআত",
    "tanween": "তানবীন পরিচিতি",
    "izhar": "১. ইযহার",
    "izhar_mutlaq": "ইযহারে মুতলাক্ব",
    "idgham": "২. ইদগাম",
    "iqlab": "৩. ইক্বলাব",
    "ikhfa": "৪. ইখফা",
    "ikhfa_shafawi": "১. ইখফায়ে শাফাবী",
    "idgham_shafawi": "২. ইদগামে শাফাবী",
    "izhar_shafawi": "৩. ইযহারে শাফাবী",
    "pur": "‘র’ পুর (মোটা)",
    "bareeq": "‘র’ বারিক (চিকন)",
    "imalah": "ইমালাহ",
    "lam_allah": "আল্লাহ শব্দের লাম",
    "sukoon_transform": "সুকূন রূপান্তর",
    "taa_to_haa": "গোল-তা ‘হ্’ সাকিন",
    "two_fathah_stretch": "দুই যবর ১-আলিফ",
    "symbol": "কুরআনী সংকেত",
    "rasmul_khat": "রসমুল খত",
  };

  @override
  String lessonCategoryLabel(String category) =>
      _categoryLabels[category] ?? category;

  static const Map<String, String> _ruleLabels = {
    "izhar": "ইযহার (স্পষ্ট উচ্চারণ)",
    "izhar_mutlaq": "ইযহারে মুতলাক্ব",
    "idgham": "ইদগাম (মিলিয়ে পড়া)",
    "idgham_ghunnah": "ইদগাম বাগুন্নাহ",
    "idgham_no_ghunnah": "ইদগাম বেলাগুন্নাহ",
    "iqlab": "ইক্বলাব (মীমে রূপান্তর)",
    "ikhfa": "ইখফা (গোপন গুন্নাহ)",
    "ikhfa_shafawi": "ইখফায়ে শাফাবী",
    "idgham_shafawi": "ইদগামে শাফাবী",
    "izhar_shafawi": "ইযহারে শাফাবী",
    "qalqalah": "ক্বলক্বলাহ (প্রতিধ্বনি)",
    "heavy": "মোটা হরফ (ইস্তিলা)",
    "istila": "মোটা হরফ (ইস্তিলা)",
    "ghunnah": "গুন্নাহ (নাসিকা ধ্বনি)",
    "wajib_ghunnah": "ওয়াজিব গুন্নাহ",
    "madd": "মাদ (টেনে পড়া)",
    "madd_1": "১ আলিফ মাদ",
    "madd_3": "৩ আলিফ মাদ",
    "madd_4": "৪ আলিফ মাদ",
    "madd_tabii": "মাদ্দে ত্ববাঈ (১ আলিফ)",
    "madd_badal": "মাদ্দে বদল (১ আলিফ)",
    "madd_ewad": "মাদ্দে এওয়াজ (১ আলিফ)",
    "madd_leen": "মাদ্দে লীন",
    "madd_aridi": "মাদ্দে আরেযী (৩ আলিফ)",
    "madd_munfasil": "মাদ্দে মুনফাসিল (৩ আলিফ)",
    "madd_muttasil": "মাদ্দে মুত্তাসিল (৪ আলিফ)",
    "madd_lazim": "মাদ্দে লাযিম (৪ আলিফ)",
    "1_alif": "১ আলিফ মাদ",
    "3_alif": "৩ আলিফ মাদ",
    "4_alif": "৪ আলিফ মাদ",
    "madd_letter": "মাদের হরফ",
    "khara_harakat": "খাড়া হরকত",
    "leen_letter": "লীনের হরফ",
    "leen": "লীনের হরফ",
    "pur": "‘র’ পুর (মোটা)",
    "bareeq": "‘র’ বারিক (চিকন)",
    "raa_pur": "‘র’ পুর (মোটা)",
    "raa_bareeq": "‘র’ বারিক (চিকন)",
    "raa_rule": "র-এর কায়েদা",
    "meem_sakin": "মীম সাকিন",
    "tanween": "তানবীন",
    "lam_allah_pur": "আল্লাহ শব্দের লাম (মোটা)",
    "lam_allah_bareeq": "আল্লাহ শব্দের লাম (চিকন)",
    "shamsiyyah_rule": "শামসিয়্যাহ নিয়ম",
    "fathah": "যবর ( َ )",
    "kasrah": "যের ( ِ )",
    "dammah": "পেশ ( ُ )",
    "fathatain": "দুই যবর ( ً )",
    "kasratain": "দুই যের ( ٍ )",
    "dammatain": "দুই পেশ ( ٌ )",
    "normal_jazm": "সাকিন / জযম ( ْ )",
    "hamzah_jazm": "হামযাহ সাকিন",
    "normal_tashdid": "তাশদীদ ( ّ )",
    "imalah": "ইমালাহ",
    "muqattaat": "হরুফে মুকাত্তাআত",
    "sukoon_transform": "সুকূন রূপান্তর (ওয়াকফ)",
    "waqf_sukoon": "ওয়াকফে সুকূন",
    "waqf_qalqalah": "ক্বলক্বলাহ ওয়াকফ",
    "waqf_taa_marbootah": "গোল-তা ‘হ্’ সাকিন",
    "waqf_alif_stretch": "দুই যবরে ১-আলিফ ওয়াকফ",
    "waqf_symbol": "কুরআনী ওয়াকফ সংকেত",
    "taa_to_haa": "গোল-তা ‘হ্’ সাকিন",
    "two_fathah_stretch": "দুই যবরে ১-আলিফ ওয়াকফ",
    "symbol": "কুরআনী ওয়াকফ সংকেত",
    "rasmul_khat": "রসমুল খত (লিখনরীতি)",
  };

  @override
  String tajweedRuleLabel(String key) =>
      _ruleLabels[key] ?? _categoryLabels[key] ?? key;

  @override
  String tajweedTagPillLabel(String tag) =>
      _ruleLabels[tag] ?? tag.toUpperCase();

  // ─── Makhraj Atlas ──────────────────────────────────────────────────────
  @override
  String get makhrajAtlasTitle => "মাখরাজ ও তাজবীদ নির্দেশিকা";
  @override
  String get makhrajAtlasSubtitle =>
      "১৭টি বিশুদ্ধ মাখরাজ ও তাজবীদের মূল কায়দাসমূহ";
  @override
  String get makharij17Tab => "১৭ মাখরাজ";
  @override
  String get tajweedSummaryTab => "তাজবীদ সারসংক্ষেপ";
  @override
  String get zoneAll => "সব (১৭টি)";
  @override
  String get zoneJaufFilter => "জাওফ (মুখের খালি)";
  @override
  String get zoneHalqFilter => "হলক (কণ্ঠনালী)";
  @override
  String get zoneLisanFilter => "লিসান (জিহ্বা)";
  @override
  String get zoneShafatanFilter => "শাফাতান (দুই ঠোঁট)";
  @override
  String get zoneKhaishumFilter => "খাইশুম (নাক)";
  @override
  String get findLetter => "হরফ খুঁজুন";
  @override
  String letterPicked(String letter) => "হরফ: $letter";
  @override
  String get fiveMakhrajZonesTitle => "৫টি মূল মাখরাজ অঞ্চল";
  @override
  String get all17Btn => "সব ১৭টি";
  @override
  String get tapZoneInstruction =>
      "যেকোনো নম্বর বা অঞ্চলে চাপ দিয়ে সংশ্লিষ্ট মাখরাজ ও হরফ দেখুন।";
  @override
  String get maddLettersBadge => "মাদের হরফ";
  @override
  String get ghunnahBadge => "গুন্নাহ";
  @override
  String get audioNotAddedOrOffline =>
      "অডিও এখনো যুক্ত করা হয়নি বা ইন্টারনেট সংযোগ নেই";

  @override
  String makhrajZoneShortLabel(String zoneKey) {
    switch (zoneKey) {
      case "jauf":
        return "জাওফ";
      case "halq":
        return "হলক";
      case "lisan":
        return "লিসান";
      case "shafatan":
        return "শাফাতান";
      case "khaishum":
        return "খাইশুম";
      default:
        return zoneKey;
    }
  }

  @override
  String makhrajZoneTitle(String zoneKey) {
    switch (zoneKey) {
      case "jauf":
        return "জাওফ — মুখের খালি জায়গা (১টি)";
      case "halq":
        return "হলক — কণ্ঠনালী (৩টি)";
      case "lisan":
        return "লিসান — জিহ্বা (১০টি)";
      case "shafatan":
        return "শাফাতান — দুই ঠোঁট (২টি)";
      case "khaishum":
        return "খাইশুম — নাকের বাঁশি (১টি)";
      default:
        return "";
    }
  }

  @override
  String makhrajZoneDetail(String zoneKey) {
    switch (zoneKey) {
      case "jauf":
        return "মুখ ও গলার ভেতরের শূন্যস্থান থেকে মাদের ৩টি হরফ (ا, و, ي) টেনে উচ্চারিত হয়।";
      case "halq":
        return "শুরু (বুকের দিক: ء, هـ), মধ্যভাগ (ع, ح) এবং শেষ (মুখের দিক: غ, خ) — মোট ৬ হরফ।";
      case "lisan":
        return "জিহ্বার গোড়া, মধ্যভাগ, কিনারা ও আগা মিলিয়ে সর্বাধিক ১০টি মাখরাজের ১৮টি হরফ।";
      case "shafatan":
        return "নিচের ঠোঁট ও ওপরের দাঁত (ف) এবং দুই ঠোঁটের ব্যবহার (ب, م, و) — ৪টি হরফ।";
      case "khaishum":
        return "গুন্নাহর সব ধ্বনি (নূন-মীম তাশদীদ, ইদগাম, ইখফা, ইক্বলাব) নাকের বাঁশি থেকে বের হয়।";
      default:
        return "";
    }
  }

  @override
  List<({String title, String arabic, String rule, String tag})>
      get tajweedSummaryCards => const [
            (
              title: "৭টি মোটা (ইস্তিলা) হরফ",
              arabic: "خ ص ض ط ظ غ ق",
              rule:
                  "সর্বদা জিহ্বার গোড়া উপরের তালুর দিকে তুলে মুখ ভরে মোটা করে পড়তে হয় (সংক্ষেপে: خُصَّ ضَغْطٍ قِظْ)।",
              tag: "heavy",
            ),
            (
              title: "৫টি ক্বলক্বলাহ হরফ",
              arabic: "ق ط ب ج د",
              rule:
                  "এই ৫টি হরফে জযম (সুকূন) বা থামার কারণে সাকিন হলে প্রতিধ্বনি বা ধাক্কাসহ স্পষ্ট উচ্চারণ করতে হয় (সংক্ষেপে: قُطْبُ جَدٍّ)।",
              tag: "qalqalah",
            ),
            (
              title: "নূন সাকিন ও তানবীনের ৪টি নিয়ম",
              arabic: "نْ / ً ٍ ٌ",
              rule:
                  "১. ইযহার (৬ হরফে স্পষ্ট: \u2067ء هـ ع ح غ خ\u2069)\n২. ইদগাম (৬ হরফে মিলানো: \u2067ي ر م ل و ن\u2069)\n৩. ইক্বলাব (\u2067ب\u2069 আসলে মীম দিয়ে গুন্নাহ)\n৪. ইখফা (বাকি ১৫ হরফে নাক দিয়ে গুন্নাহ)।",
              tag: "ghunnah",
            ),
            (
              title: "মীম সাকিনের ৩টি নিয়ম",
              arabic: "مْ",
              rule:
                  "১. ইখফায়ে শাফাবী (পরে ب আসলে ঠোঁট নরম করে গুন্নাহ)\n২. ইদগামে শাফাবী (পরে م আসলে মিলিয়ে গুন্নাহ)\n৩. ইযহারে শাফাবী (অন্য ২৬ হরফে গুন্নাহ ছাড়া স্পষ্ট)।",
              tag: "ikhfa",
            ),
            (
              title: "মাদের পরিমাণ",
              arabic: "ا و ي · ٓ",
              rule:
                  "• ১ আলিফ: মাদের হরফ, খাড়া হরকত, মাদ্দে বদল, মাদ্দে এওয়াজ।\n• ৩ আলিফ: মাদ্দে মুনফাসিল ও মাদ্দে আরেযী।\n• ৪ আলিফ: মাদ্দে মুত্তাসিল ও মাদ্দে লাযিম।",
              tag: "madd",
            ),
            (
              title: "‘র’ (ر) পুর ও বারিক নিয়ম",
              arabic: "رَ رُ · رِ",
              rule:
                  "• পুর (মোটা): র-এ যবর বা পেশ থাকলে, অথবা র সাকিনের ডানে যবর/পেশ থাকলে।\n• বারিক (চিকন): র-এ যের থাকলে, অথবা র সাকিনের ডানে আসল যের থাকলে ও পরে মোটা হরফ না থাকলে।",
              tag: "pur",
            ),
            (
              title: "আল্লাহ (اللّٰه) শব্দের লাম",
              arabic: "اللّٰه",
              rule:
                  "আল্লাহ শব্দের ডানে যবর বা পেশ থাকলে লাম মোটা (পুর) হয়, আর ডানে যের থাকলে লাম চিকন (বারিক) করে পড়তে হয়।",
              tag: "lam_allah_pur",
            ),
            (
              title: "ওয়াকফ (থামার) মূল চিহ্নসমূহ",
              arabic: "مـ · ط · ج · ز · لا",
              rule:
                  "• مـ (লাযিম): থামা আবশ্যক • ط (মুতলাক্ব): থামা উত্তম • ج (জায়েয): থামা বা পড়া উভয়ই জায়েয • ز/ص: মিলিয়ে পড়া উত্তম • لا: এখানে থামা নিষেধ।",
              tag: "symbol",
            ),
          ];

  // ─── Makhraj Detail Sheet ───────────────────────────────────────────────
  @override
  String get savedToBookmarks => "বুকমার্কে সংরক্ষিত হয়েছে";
  @override
  String get removedFromBookmarks => "বুকমার্ক থেকে সরানো হয়েছে";
  @override
  String get micPermissionNeeded => "মাইক্রোফোন ব্যবহারের অনুমতি প্রয়োজন";
  @override
  String get bookmarkTooltip => "বুকমার্ক";
  @override
  String get listenPronunciation => "উচ্চারণ শুনুন";
  @override
  String get slowSpeed => "ধীরে (০.৭x)";
  @override
  String get recordAndCompareTitle => "নিজের উচ্চারণ রেকর্ড ও তুলনা";
  @override
  String get reRecord => "পুনরায় রেকর্ড";
  @override
  String get qariVoice => "ক্বারীর কণ্ঠ";
  @override
  String get playing => "চলছে...";
  @override
  String get listen => "শুনুন";
  @override
  String get myVoice => "আমার কণ্ঠ";
  @override
  String get stopRecording => "রেকর্ডিং থামান";
  @override
  String get speakYourself => "নিজে বলুন";
  @override
  String get recordingDots => "রেকর্ড হচ্ছে...";
  @override
  String get recordLabel => "রেকর্ড করুন";
  @override
  String get stopComparison => "তুলনা থামান";
  @override
  String get playSequentially => "পরপর শুনুন (ক্বারী → আমি)";
  @override
  String get letterFormsTitle => "হরফের রূপভেদ (আকৃতি)";
  @override
  String get formIsolated => "একক";
  @override
  String get formInitial => "শুরুতে";
  @override
  String get formMedial => "মাঝে";
  @override
  String get formFinal => "শেষে";
  @override
  String get teacherEditCustom => "উস্তাদ সম্পাদনা (শব্দ, মাখরাজ ও অডিও)";
  @override
  String get teacherCreateCustom => "উস্তাদ নোট / কাস্টম সংস্করণ তৈরি করুন";

  // ─── Practice Hub & Letter Tracing ──────────────────────────────────────
  @override
  String get practiceHubTitle => "দৈনিক অনুশীলন ও মশক";
  @override
  String get practiceHubSubtitle =>
      "নিয়মিত চর্চা, দুর্বল হরফ পুনরাবৃত্তি এবং আরবি লেখা";
  @override
  String get letterTracingTitle => "আরবি হরফ লেখা অনুশীলন";
  @override
  String get letterTracingSubtitle =>
      "আলিফ থেকে ইয়া পর্যন্ত আঙুল দিয়ে লেখার মশক";
  @override
  String needsRevisionHeader(int count) =>
      "পুনরাবৃত্তি প্রয়োজন (${digits(count)})";
  @override
  String get needsRevisionSubtitle =>
      "কুইজে ভুল হওয়া হরফ ও শব্দগুলো এখানে জমা থাকে";
  @override
  String get noWeakItemsMsg =>
      "আলহামদুলিল্লাহ! এই মুহূর্তে কোনো দুর্বল হরফ নেই।";
  @override
  String savedBookmarksHeader(int count) =>
      "সংরক্ষিত বুকমার্ক (${digits(count)})";
  @override
  String get savedBookmarksSubtitle =>
      "যে কোনো হরফ বা শব্দে চেপে ধরে বুকমার্ক করুন";
  @override
  String get noBookmarksMsg => "এখনো কোনো হরফ বুকমার্ক করা হয়নি।";
  @override
  String get chapterQuizzesTitle => "অধ্যায়ভিত্তিক কুইজ";
  @override
  String get chapterQuizzesSubtitle => "শ্রবণ, চাক্ষুষ অথবা মাখরাজ পরীক্ষা দিন";
  @override
  String streakDaysCount(int days) => "${digits(days)} দিনের ধারাবাহিকতা";
  @override
  String todayPracticeCount(int done, int goal) =>
      "আজকের মশক: ${digits(done)}/${digits(goal)}টি হরফ";
  @override
  String quizzesCount(int count) => "${digits(count)}টি কুইজ";
  @override
  String get chooseLetter => "হরফ বাছাই করুন";
  @override
  String get tapToPracticeLetter =>
      "সরাসরি যেকোনো হরফ অনুশীলন করতে ট্যাপ করুন";
  @override
  String get letterWritingPractice => "হরফ লেখা অনুশীলন";
  @override
  String get noLettersFound => "কোনো হরফ পাওয়া যায়নি";
  @override
  String get letterWritingTitle => "হরফ লেখা মশক";
  @override
  String get hideGuide => "নমুনা লুকান";
  @override
  String get showGuide => "নমুনা দেখান";
  @override
  String get tracingHint =>
      "আঙুল দিয়ে দাগের ওপর হরফটি লিখুন · ডান থেকে বামে বা ওপর থেকে নিচে";
  @override
  String get undo => "পূর্বাবস্থায় ফেরান";
  @override
  String get clear => "মুছে ফেলুন";
  @override
  String get thickPen => "মোটা কলম";
  @override
  String get thinPen => "চিকন কলম";
  @override
  String get next => "পরবর্তী";

  // ─── Settings & Audio ───────────────────────────────────────────────────
  @override
  String get settingsTitle => "অডিও ক্যাশ ও সেটিংস";
  @override
  String get settingsSubtitle =>
      "সব ডাটা লোকাল · শুধুমাত্র অডিও অনলাইন থেকে ক্যাশ হয়";
  @override
  String get currentRoleTeacher => "বর্তমান ভূমিকা: উস্তাদ / ক্বারী মোড";
  @override
  String get currentRoleLearner => "বর্তমান ভূমিকা: শিক্ষার্থী মোড";
  @override
  String get teacherModeDesc =>
      "শিক্ষার্থী তালিকা, সবক লগ, ক্লাসরুম বোর্ড এবং ভয়েস স্টুডিও সক্রিয়।";
  @override
  String get learnerModeDesc =>
      "ধারাবাহিক চর্চা, দুর্বল হরফ পুনরাবৃত্তি, লেখা মশক ও কুইজ সক্রিয়।";
  @override
  String get learnerModePill => "শিক্ষার্থী মোড";
  @override
  String get teacherModePill => "উস্তাদ মোড";
  @override
  String get webAudioStreaming => "ওয়েব অডিও স্ট্রিমিং";
  @override
  String get webAudioStreamingSub =>
      "ব্রাউজারে তিলাওয়াত সরাসরি অনলাইন থেকে স্ট্রিম হয়";
  @override
  String get webAudioNotice =>
      "ওয়েব সংস্করণে ক্বারীর তিলাওয়াত সরাসরি ক্লাউড থেকে চলে; অফলাইন ফাইল ডাউনলোড শুধু মোবাইল অ্যাপে সক্রিয় থাকে।";
  @override
  String get offlineAudioCache => "অফলাইন অডিও ক্যাশ";
  @override
  String get offlineAudioCacheSub =>
      "ক্যাশ করলে ইন্টারনেট ছাড়াই তিলাওয়াত শোনা যাবে";
  @override
  String get downloadCacheLabel => "ডাউনলোড ক্যাশ";
  @override
  String get teacherRecordingsLabel => "উস্তাদ রেকর্ডিং";
  @override
  String filesCount(int count) => "${digits(count)}টি ফাইল";
  @override
  String get downloadAll => "সব ডাউনলোড";
  @override
  String get clearRemoteCache => "রিমোট ক্যাশ পরিষ্কার করুন";
  @override
  String get remoteCacheCleared =>
      "রিমোট অডিও ক্যাশ পরিষ্কার হয়েছে (লোকাল রেকর্ডিং সুরক্ষিত আছে)";
  @override
  String get readingDisplaySettings => "পড়ার ও প্রদর্শনী সেটিংস";
  @override
  String get languageLabel => "ভাষা (Language)";
  @override
  String get langEnglishOption => "English";
  @override
  String get langBanglaOption => "বাংলা";
  @override
  String get themeLabel => "থিম";
  @override
  String get themeSystem => "সিস্টেম";
  @override
  String get themeLight => "আলো";
  @override
  String get themeDark => "তাহাজ্জুদ";
  @override
  String get arabicScriptType => "আরবি হরফের ধরন";
  @override
  String get teacherAudioStudio => "উস্তাদ অডিও স্টুডিও";
  @override
  String get qariAudioDashboard => "ক্বারী অডিও ড্যাশবোর্ড";
  @override
  String get qariAudioDashboardSub =>
      "নূরানী ও নাদিয়াতুল কায়দার অডিও কভারেজ ও রেকর্ডিং";
  @override
  String get cloudQariLoginTitle => "ক্লাউড ক্বারী লগইন (ঐচ্ছিক)";
  @override
  String get cloudQariLoginDesc =>
      "অফলাইন রেকর্ডিংয়ের জন্য লগইন প্রয়োজন নেই। ক্লাউড R2-তে প্রকাশ করতে অনুমোদিত ক্বারী ইমেইল ও স্টুডিও পাসকোড দিয়ে লগইন করুন।";
  @override
  String get qariEmailLabel => "ক্বারী ইমেইল";
  @override
  String get studioPasscodeLabel => "স্টুডিও পাসকোড";
  @override
  String get enterPasscodeToSwitch => "সেশন পরিবর্তন করতে পাসকোড দিন";
  @override
  String get enterPasscodeHint => "পাসকোড লিখুন";
  @override
  String get logout => "লগআউট";
  @override
  String get loginSave => "লগইন / সংরক্ষণ";
  @override
  String get cloudSessionCleared => "ক্লাউড সেশন মুছে ফেলা হয়েছে";
  @override
  String cloudLoginSuccess(String who) => "ক্লাউড লগইন সফল: $who";
  @override
  String signedInActive(String email) => "সাইন-ইন সক্রিয় • $email";
  @override
  String emailSavedPasscodeNeeded(String email) =>
      "শুধু ইমেইল সংরক্ষিত ($email) • আপলোডের জন্য পাসকোড দিন";
  @override
  String get offlineModeLoginOptional => "অফলাইন মোড (লগইন ঐচ্ছিক)";

  // ─── Teacher, Student & Classroom Board ─────────────────────────────────
  @override
  String get teacherWorkspaceTitle => "উস্তাদ পাঠদান ও শিক্ষার্থী তালিকা";
  @override
  String get teacherWorkspaceSubtitle =>
      "সব তথ্য আপনার ডিভাইসে অফলাইনে সংরক্ষিত থাকে";
  @override
  String get openClassroomBoardSub =>
      "বড় হরফ ও কলম দিয়ে সরাসরি বোর্ডে পড়ান";
  @override
  String studentsHeader(int count) => "শিক্ষার্থী (${digits(count)}জন)";
  @override
  String get noStudentsYet => "এখনো কোনো শিক্ষার্থী যোগ করা হয়নি";
  @override
  String get noStudentsDesc =>
      "প্রতিটি শিক্ষার্থীর সবক, দুর্বল হরফ ও অগ্রগতি ট্র্যাক করতে নিচের বাটন থেকে যোগ করুন।";
  @override
  String get newStudent => "নতুন শিক্ষার্থী";
  @override
  String get addNewStudent => "নতুন শিক্ষার্থী যোগ করুন";
  @override
  String get studentNameRequired => "শিক্ষার্থীর নাম *";
  @override
  String get studentNameHint => "যেমন: আব্দুর রহমান";
  @override
  String get addToList => "তালিকায় যোগ করুন";
  @override
  String masteredShort(int count) => "পারদর্শী ${digits(count)}টি";
  @override
  String masteredColon(int count) => "পারদর্শী: ${digits(count)}";
  @override
  String revisionColon(int count) => "পুনরাবৃত্তি: ${digits(count)}";
  @override
  String get deleteStudentTitle => "শিক্ষার্থী মুছতে চান?";
  @override
  String deleteStudentConfirm(String name) =>
      "$name এবং সব সবক নোট মুছে যাবে।";
  @override
  String get deleteBtn => "মুছে ফেলুন";
  @override
  String currentLessonLabel(int order, String title) =>
      "বর্তমান পাঠ: পাঠ ${digits(order)} — $title";
  @override
  String get selectLesson => "পাঠ নির্বাচন করুন";
  @override
  String get startLesson => "সবক শুরু করুন";
  @override
  String get boardBtn => "বোর্ড";
  @override
  String sabakHistory(int count) => "সবক ইতিহাস (${digits(count)})";
  @override
  String get newNote => "নতুন নোট";
  @override
  String get noSabakNotes => "এখনো কোনো সবক নোট সংরক্ষণ করা হয়নি।";
  @override
  String get newSabakNoteTitle => "নতুন সবক নোট";
  @override
  String get chooseLessonField => "পাঠ নির্বাচন";
  @override
  String lessonOptionLabel(int order, String title) =>
      "পাঠ ${digits(order)}: $title";
  @override
  String get teacherCommentLabel => "উস্তাদের মন্তব্য";
  @override
  String get saveShort => "সংরক্ষণ";
  @override
  String get classroomBoardSabakNote => "ক্লাসরুম বোর্ড থেকে সবক সম্পন্ন";
  @override
  String get sabakRecordSaved => "সবক রেকর্ড সংরক্ষিত হয়েছে";
  @override
  String get togglePronunciation => "উচ্চারণ টগল";
  @override
  String get paperBoard => "কাগজ বোর্ড";
  @override
  String get chalkboardMode => "ব্ল্যাকবোর্ড মোড";
  @override
  String get canRead => "পারে";
  @override
  String get needsRepeat => "পুনরাবৃত্তি";
  @override
  String get finishSabak => "সবক শেষ";
  @override
  String get penTool => "কলম";
  @override
  String get eraseMarks => "দাগ মুছুন";

  // ─── Admin Studio & Add Item Sheet ──────────────────────────────────────
  @override
  String get qariAudioStudio => "ক্বারী অডিও স্টুডিও";
  @override
  String get audioCoverage => "অডিও কভারেজ";
  @override
  String audioAddedItemsCount(int uploaded, int total) =>
      "${digits(uploaded)} / ${digits(total)}টি হরফে অডিও যুক্ত আছে";
  @override
  String chaptersHeader(int count) => "অধ্যায়সমূহ (${digits(count)}টি)";
  @override
  String audioCompletedRatio(int uploaded, int total) =>
      "${digits(uploaded)} / ${digits(total)} অডিও সম্পন্ন";
  @override
  String customWordsCount(int count) => "${digits(count)}টি কাস্টম শব্দ";
  @override
  String get openBtn => "খুলুন";
  @override
  String get ustadQariVoiceStudio => "উস্তাদ ও ক্বারী ভয়েস স্টুডিও";
  @override
  String itemCounterId(int idx, int total, String id) =>
      "আইটেম ${digits(idx)}/${digits(total)} · $id";
  @override
  String get previous => "পূর্ববর্তী";
  @override
  String get offlineLocalRecSaved => "অফলাইন লোকাল রেকর্ডিং সংরক্ষিত আছে";
  @override
  String audioReadyVersion(int version) =>
      "অডিও প্রস্তুত আছে (v$version)";
  @override
  String get noAudioRecordedYet => "এখনো কোনো অডিও রেকর্ড করা হয়নি";
  @override
  String recordingTimer(String sec) => "ভয়েস রেকর্ড হচ্ছে... 00:$sec";
  @override
  String get recordingComplete => "রেকর্ডিং সম্পন্ন";
  @override
  String readyFileSize(String kb) => "প্রস্তুত · $kb KB";
  @override
  String get recordNow => "এখনই রেকর্ড করুন";
  @override
  String get fileBtn => "ফাইল";
  @override
  String savingPercent(int pct) => "সংরক্ষণ হচ্ছে... $pct%";
  @override
  String get saveOffline => "অফলাইনে সেভ";
  @override
  String get uploadToCloud => "ক্লাউডে আপলোড";
  @override
  String get prevItem => "পূর্ববর্তী হরফ";
  @override
  String get nextItem => "পরবর্তী হরফ";
  @override
  String get editWordAndMakhraj => "শব্দ ও মাখরাজ সম্পাদনা";
  @override
  String get addWordAndMakhraj => "নতুন শব্দ ও মাখরাজ যোগ";
  @override
  String get livePreview => "লাইভ প্রিভিউ";
  @override
  String get pronunciationPreview => "উচ্চারণ প্রিভিউ";
  @override
  String get arabicWordIndoPakRequired => "আরবি শব্দ / হরফ (ইন্দোপাক) *";
  @override
  String get arabicWordHint => "যেমন: بَ বা كِتَابٌ";
  @override
  String get arabicWordValidation => "আরবি শব্দ বা হরফ লেখা বাধ্যতামূলক";
  @override
  String get addSeparateUthmani => "উসমানী স্ক্রিপ্ট আলাদাভাবে যুক্ত করুন";
  @override
  String get pronunciationPrimaryRequired => "বাংলা উচ্চারণ *";
  @override
  String get pronunciationPrimaryHint => "যেমন: বা, কিতাবুন";
  @override
  String get pronunciationPrimaryValidation => "বাংলা উচ্চারণ লেখা বাধ্যতামূলক";
  @override
  String get pronunciationSecondaryOptional => "ইংরেজি উচ্চারণ (ঐচ্ছিক)";
  @override
  String get pronunciationSecondaryHint => "যেমন: Ba, Kitabun";
  @override
  String get tajweedCategoryLabel => "তাজবীদ ক্যাটাগরি";
  @override
  List<({String value, String label})> get tajweedCategoryOptions => const [
        (value: "none", label: "সাধারণ হরফ / শব্দ"),
        (value: "heavy", label: "মোটা বা ইস্তিলা হরফ"),
        (value: "qalqalah", label: "ক্বলক্বলাহ"),
        (value: "ghunnah", label: "গুন্নাহ"),
        (value: "wajib_ghunnah", label: "ওয়াজিব গুন্নাহ (نّ, مّ)"),
        (value: "madd", label: "মাদের হরফ (টেনে পড়া)"),
        (value: "ikhfa", label: "ইখফা"),
        (value: "idgham", label: "ইদগাম"),
        (value: "iqlab", label: "ইক্বলাব"),
        (value: "meem_sakin", label: "মীম সাকিন"),
        (value: "raa_rule", label: "র-এর কায়েদা"),
      ];
  @override
  String get learnerGuidanceOptional => "শিক্ষার্থীদের জন্য নির্দেশনা (ঐচ্ছিক)";
  @override
  String get makhrajPreset17 => "মাখরাজ প্রিসেট (১৭টি)";
  @override
  String get makhrajNotApplicable => "মাখরাজ প্রযোজ্য নয়";
  @override
  String get customMakhraj => "কাস্টম মাখরাজ";
  @override
  String get makhrajTitleRequired => "মাখরাজের শিরোনাম *";
  @override
  String get makhrajTitleValidation => "মাখরাজের শিরোনাম প্রয়োজন";
  @override
  String get makhrajGuideRequired => "উচ্চারণের বিবরণ *";
  @override
  String get makhrajGuideValidation => "মাখরাজের বিবরণ প্রয়োজন";
  @override
  String get recordVoiceOffline => "কণ্ঠ রেকর্ড (অফলাইন)";
  @override
  String get savingDots => "সংরক্ষণ হচ্ছে...";
  @override
  String get itemUpdated => "শব্দ ও মাখরাজ আপডেট হয়েছে";
  @override
  String get itemSavedLocally => "নতুন শব্দ স্থানীয়ভাবে যুক্ত হয়েছে";
  @override
  String saveError(String err) => "সংরক্ষণ করতে সমস্যা হয়েছে: $err";
  @override
  String get deleteItemTitle => "শব্দটি মুছে ফেলতে চান?";
  @override
  String deleteItemBody(String arabic, String translit) =>
      "\"$arabic\" ($translit) এই পাঠ থেকে মুছে যাবে।";

  // ─── Quiz Screen, Bodies & Generator ────────────────────────────────────
  @override
  String get practiceQuiz => "অনুশীলন কুইজ";
  @override
  String get notEnoughQuizItems => "কুইজের জন্য পর্যাপ্ত হরফ পাওয়া যায়নি";
  @override
  String quizQuestionTitle(bool isRetry, int idx, int total) =>
      "${isRetry ? 'ভুল সংশোধন' : 'প্রশ্ন'} ${digits(idx)} / ${digits(total)}";
  @override
  String get enableQuizSound => "কুইজ সাউন্ড চালু করুন";
  @override
  String get muteQuizSound => "কুইজ সাউন্ড বন্ধ করুন";
  @override
  String get viewResults => "ফলাফল দেখুন";
  @override
  String get nextQuestion => "পরবর্তী প্রশ্ন";
  @override
  String get quizTypeMixed => "মিশ্র কুইজ";
  @override
  String get quizTypeListening => "শ্রবণ";
  @override
  String get quizTypeVisual => "চাক্ষুষ";
  @override
  String get quizTypeMakhraj => "মাখরাজ";
  @override
  String get badgeAudioVerify => "শ্রবণ যাচাই";
  @override
  String get badgeVisualVerify => "চাক্ষুষ যাচাই";
  @override
  String get badgePickAudio => "কণ্ঠ বাছাই";
  @override
  String get badgeMakhrajVerify => "মাখরাজ যাচাই";
  @override
  String get badgeTajweedPron => "তাজবীদ ও উচ্চারণ";
  @override
  String get badgeVoiceVsLetter => "কণ্ঠ বনাম হরফ";
  @override
  String get badgeTrueFalse => "সঠিক না ভুল";
  @override
  String get badgeAssemble => "মুরাক্কাব গঠন";
  @override
  String get badgeMatchAudio => "অডিও জোড়া মেলানো";
  @override
  String get badgeMatchPairs => "জোড়া মেলানো";
  @override
  String get slow07x => "০.৭x ধীরে";
  @override
  String get feedbackCorrect => "মাশাআল্লাহ! সঠিক উত্তর";
  @override
  String get feedbackWrong => "আরেকটু খেয়াল করুন";
  @override
  String get listenHeardVoice => "শোনা কণ্ঠ শুনুন";
  @override
  String get listenYourAnswer => "আপনার উত্তর শুনুন";
  @override
  String get listenCorrectVoice => "সঠিক কণ্ঠ শুনুন";
  @override
  String get listenCorrectAnswer => "সঠিক উত্তর শুনুন";
  @override
  String get quizResultsTitle => "কুইজ ফলাফল";
  @override
  String get stars3Msg => "মাশাআল্লাহ! অসাধারণ দক্ষতা!";
  @override
  String get stars2Msg => "আলহামদুলিল্লাহ! খুব ভালো হয়েছে!";
  @override
  String get stars1Msg => "ইনশাআল্লাহ! আরেকটু অনুশীলন করুন!";
  @override
  String scoreDisplay(int score, int total) =>
      "স্কোর: ${digits(score)} / ${digits(total)}";
  @override
  String newlyMasteredPill(int count) => "নতুন আয়ত্ত: ${digits(count)}টি";
  @override
  String bestStreakPill(int count) => "সেরা ধারা: ${digits(count)}x";
  @override
  String needsMorePracticeCount(int count) =>
      "আরও চর্চা প্রয়োজন (${digits(count)}টি):";
  @override
  String retryMistakesOnly(int count) =>
      "শুধু ভুলগুলো আবার দিন (${digits(count)}টি)";
  @override
  String get tryAgain => "আবার দিন";
  @override
  String get backToLesson => "অধ্যায়ে ফিরুন";
  @override
  String get trueLabel => "সঠিক";
  @override
  String get falseLabel => "ভুল";
  @override
  String get yourAssembledLetters => "ডান থেকে বামে আপনার সাজানো হরফ:";
  @override
  String get correctOrderRtl => "সঠিক ক্রম (ডান → বাম):";
  @override
  String get clearBtn => "মুছুন";
  @override
  String get verifyBtn => "যাচাই করুন";
  @override
  String voiceNum(int n) => "কণ্ঠ ${digits(n)}";
  @override
  String get tapToListen => "শুনতে চাপুন";
  @override
  String get selectBtn => "নির্বাচন";
  @override
  String get quizPromptPickArabicAudio =>
      "উচ্চারণটি শুনে সঠিক হরফ বা শব্দ নির্বাচন করুন";
  @override
  String quizPromptPickArabicVisual(String translit) =>
      "নিচের কোনটি '$translit' উচ্চারণের সঠিক রূপ?";
  @override
  String get quizPromptMakhraj =>
      "এই হরফটির সঠিক মাখরাজ (উচ্চারণের স্থান) কোনটি?";
  @override
  String get quizPromptTajweedRule =>
      "এই অংশটিতে কোন তাজবীদ বা নিয়মটি প্রযোজ্য?";
  @override
  String get quizPromptPronunciation =>
      "এই আরবি অংশটির সঠিক উচ্চারণ কোনটি?";
  @override
  String get quizPromptAssemble =>
      "যুক্ত শব্দটি ডান-থেকে-বামে কোন হরফগুলো দিয়ে গঠিত? ক্রমানুসারে ট্যাপ করুন";
  @override
  String get quizPromptPickAudio =>
      "কোন কণ্ঠটি উপরের আরবিটির সঠিক উচ্চারণ? শুনে নির্বাচন করুন";
  @override
  String get quizPromptAudioTF =>
      "কণ্ঠটি শুনে বলুন — এটি কি উপরের আরবিটির সঠিক উচ্চারণ?";
  @override
  String get quizClaimAudioMatch =>
      "শোনা কণ্ঠটি কি উপরের আরবির সাথে মিলেছে?";
  @override
  String quizExplanationAudioTrue(String arabic, String exp) =>
      "সঠিক কণ্ঠই শোনানো হয়েছে ($arabic) • $exp";
  @override
  String quizExplanationAudioFalse(
    String translit,
    String arabic,
    String exp,
  ) =>
      "শোনানো হয়েছিল '$translit' ($arabic) • $exp";
  @override
  String get quizPromptVerifyClaim => "দাবিটি যাচাই করুন — সঠিক নাকি ভুল?";
  @override
  String quizClaimRuleApplies(String rule) => "এতে '$rule' নিয়ম প্রযোজ্য।";
  @override
  String get quizPromptVerifyPron =>
      "উচ্চারণটি যাচাই করুন — সঠিক নাকি ভুল?";
  @override
  String quizClaimPronIs(String translit) => "এর উচ্চারণ হলো: '$translit'";
  @override
  String get quizPromptMatchAudio =>
      "বামের কণ্ঠগুলো শুনে ডানের সঠিক আরবির সাথে মিলিয়ে নিন";
  @override
  String get quizExpMatchAudioDone =>
      "সবগুলো কণ্ঠ শুনে আরবির সাথে সফলভাবে মেলানো হয়েছে!";
  @override
  String get quizPromptMatchPairs =>
      "ডানের আরবিগুলোর সাথে বামের সঠিক উচ্চারণ মিলিয়ে নিন";
  @override
  String get quizExpMatchPairsDone =>
      "সবগুলো জোড়া মিলিয়ে রিভিশন সম্পন্ন হয়েছে!";
  @override
  String expPronunciation(String val) => "উচ্চারণ: $val";
  @override
  String expRule(String val) => "নিয়ম: $val";
  @override
  String expMakhraj(String val) => "মাখরাজ: $val";

  // ─── Cubits & Data Sources ──────────────────────────────────────────────
  @override
  String errRecordStart(String e) => "রেকর্ডিং শুরু করা যায়নি: $e";
  @override
  String errRecordStop(String e) => "রেকর্ডিং শেষ করতে ব্যর্থ: $e";
  @override
  String errFilePick(String e) => "ফাইল নির্বাচন করতে ব্যর্থ: $e";
  @override
  String errPreviewPlay(String e) => "প্রিভিউ প্লে করতে ব্যর্থ: $e";
  @override
  String get errRecordOrSelectFirst => "প্রথমে অডিও রেকর্ড বা নির্বাচন করুন।";
  @override
  String get msgSavedOfflineAudio =>
      "ডিভাইসে অফলাইন অডিও হিসেবে সংরক্ষিত হয়েছে!";
  @override
  String get msgPublishedToCloud => "অডিও ক্লাউডে পাবলিশ ও ক্যাশ হয়েছে!";
  @override
  String get errRecordingFileMissing => "রেকর্ডিং ফাইল পাওয়া যায়নি।";
  @override
  String get errSelectedAudioMissing =>
      "নির্বাচিত অডিও ফাইল পাওয়া যায়নি।";
  @override
  String get errFileTooLarge10Mb => "অডিও ফাইল ১০ মেগাবাইটের বেশি হতে পারবে না।";
  @override
  String errUnsupportedFormat(String ext) => "অসমর্থিত ফরম্যাট .$ext";
  @override
  String errCloudLoginFailed(String code) => "ক্লাউড লগইন ব্যর্থ হয়েছে ($code)";
  @override
  String errCloudLoginNetwork(String msg) =>
      "নেটওয়ার্ক সমস্যার কারণে ক্লাউড লগইন সম্পন্ন হয়নি: $msg";
  @override
  String get errUploadMissingEmail =>
      "ক্লাউডে আপলোড করতে অনুগ্রহ করে সেটিংস থেকে অনুমোদিত ক্বারী ইমেইল যুক্ত করুন।";
  @override
  String get errUploadMissingSession =>
      "ক্লাউডে আপলোড করতে অনুগ্রহ করে সেটিংস থেকে ক্বারী ইমেইল ও পাসকোড দিয়ে লগইন করুন।";

  // ─── Multi-Teacher Audio & Global Studio ────────────────────────────────
  @override
  String get errGoogleSignInUnsupported =>
      "গুগল সাইন-ইন শুধুমাত্র Android, iOS এবং Web-এ সমর্থিত।";
  @override
  String get errGoogleSignInMissingToken =>
      "গুগল আইডি টোকেন পাওয়া যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।";
  @override
  String get errGoogleSignInFailed =>
      "গুগল সাইন-ইন সম্পন্ন হয়নি। আবার চেষ্টা করুন।";
  @override
  String get audioTeacherSectionTitle => "অডিও উস্তাদ (ক্বারী)";
  @override
  String get currentAudioTeacherLabel => "সক্রিয় মূল উস্তাদ";
  @override
  String get officialDefaultQari => "অফিশিয়াল মূল ক্বারী";
  @override
  String get officialDefaultQariSub =>
      "নূরানী ও নাদিয়াতুল কায়দার বিশুদ্ধ মূল উচ্চারণ";
  @override
  String get chooseTeacherOrJoinBtn => "উস্তাদ নির্বাচন / কোড দিয়ে যুক্ত হোন";
  @override
  String get fallbackToDefaultTitle => "মূল ক্বারীর অডিও ব্যাকআপ";
  @override
  String get fallbackToDefaultSub =>
      "নির্বাচিত উস্তাদের যেসব হরফের অডিও নেই, সেখানে মূল ক্বারীর অডিও বাজবে";
  @override
  String get selectAudioTeacherTitle => "অডিও উস্তাদ নির্বাচন";
  @override
  String selectLessonTeacherTitle(String lessonTitle) =>
      "$lessonTitle-এর অডিও উস্তাদ";
  @override
  String get useGlobalTeacherBtn => "মূল উস্তাদ ব্যবহার করুন";
  @override
  String get activeTeacherLabel => "সক্রিয় উস্তাদ";
  @override
  String get thisLessonOverrideBadge => "শুধু এই পাঠ";
  @override
  String get myPrivateTeachersTitle => "আমার উস্তাদ (কোড দিয়ে যুক্ত)";
  @override
  String get joinWithCodeBtn => "কোড দিয়ে যুক্ত";
  @override
  String get enterTeacherCodeTitle => "উস্তাদের কোড দিয়ে যুক্ত হোন";
  @override
  String get enterTeacherCodeHint => "যেমন: USTAD-4829";
  @override
  String get teacherJoinedSuccess => "উস্তাদ আপনার তালিকায় যুক্ত হয়েছেন!";
  @override
  String get noJoinedTeachersYet =>
      "এখনো কোনো প্রাইভেট উস্তাদ যুক্ত নেই। আপনার উস্তাদের কোড দিয়ে যুক্ত হোন।";
  @override
  String get verifiedPublicTeachersTitle => "যাচাইকৃত পাবলিক উস্তাদ";
  @override
  String get searchTeachersHint => "নাম, যোগ্যতা বা দেশ দিয়ে খুঁজুন...";
  @override
  String get noMatchingTeachersFound =>
      "এই অনুসন্ধানে এখনো কোনো যাচাইকৃত উস্তাদ পাওয়া যায়নি।";
  @override
  String get verifiedBadge => "যাচাইকৃত";
  @override
  String get privateBadge => "প্রাইভেট";
  @override
  String get pendingReviewBadge => "যাচাইয়ের অপেক্ষায়";
  @override
  String get changesRequestedBadge => "সংশোধন প্রয়োজন";
  @override
  String get previewVoiceBtn => "শুনুন";
  @override
  String get stopPreviewBtn => "থামান";
  @override
  String approvedLessonsSummary(int count) =>
      "${digits(count)}টি পাঠ যাচাইকৃত";
  @override
  String get lessonVerifiedBadge => "এই পাঠ যাচাইকৃত";
  @override
  String get reportAudioTitle => "অডিও / উস্তাদ রিপোর্ট";
  @override
  String get reportReasonIncorrect => "ভুল উচ্চারণ বা তাজবীদ ত্রুটি";
  @override
  String get reportReasonQuality => "অস্পষ্ট শব্দ বা নয়েজ";
  @override
  String get reportReasonOther => "অন্যান্য সমস্যা";
  @override
  String get reportDetailsHint => "বিস্তারিত তথ্য (ঐচ্ছিক)";
  @override
  String get submitReportBtn => "রিপোর্ট জমা দিন";
  @override
  String get reportSubmittedSuccess =>
      "ধন্যবাদ। আপনার রিপোর্ট যাচাইয়ের জন্য জমা হয়েছে।";
  @override
  String get signInWithGoogleTeacherBtn => "Google (Gmail) দিয়ে সাইন-ইন";
  @override
  String get signInWithGoogleTeacherSub =>
      "নূরানী ও নাদিয়াতুল কায়দায় আপনার কণ্ঠে অডিও রেকর্ড করে শিক্ষার্থীদের সাথে শেয়ার করুন";
  @override
  String get staffPasscodeSignInBtn => "স্টাফ পাসকোড লগইন";
  @override
  String get teacherAudioWorkspaceTitle => "আমার উস্তাদ ওয়ার্কস্পেস";
  @override
  String get studentJoinCodeLabel => "শিক্ষার্থী জয়েন কোড";
  @override
  String get copyCodeBtn => "কপি";
  @override
  String get codeCopiedMsg => "জয়েন কোড কপি হয়েছে!";
  @override
  String get rotateCodeBtn => "নতুন কোড";
  @override
  String get codeRotatedMsg => "নতুন জয়েন কোড তৈরি হয়েছে!";
  @override
  String get editProfileBtn => "প্রোফাইল সম্পাদনা";
  @override
  String get displayNameLabel => "প্রদর্শিত নাম";
  @override
  String get qualificationLabel => "যোগ্যতা / মাদরাসা";
  @override
  String get countryLabel => "দেশ / অঞ্চল";
  @override
  String get bioLabel => "সংক্ষিপ্ত পরিচিতি";
  @override
  String get submitPublicBtn => "পাবলিকে জমা দিন";
  @override
  String get submitPublicTermsTitle => "পাবলিক ডিরেক্টরিতে পাঠ জমা";
  @override
  String get submitPublicTermsBody =>
      "নিশ্চিত করুন যে এই পাঠের সব অডিও আপনার নিজস্ব বিশুদ্ধ তিলাওয়াত, মাখরাজ ও তাজবীদ অনুসরণ করে রেকর্ড করা হয়েছে এবং শিক্ষার্থীদের জন্য বিনামূল্যে উন্মুক্ত থাকবে। আলেমদের যাচাইয়ের পর এটি পাবলিশ হবে।";
  @override
  String get lessonSubmittedForReviewMsg =>
      "পাঠটি যাচাইয়ের জন্য জমা দেওয়া হয়েছে!";
  @override
  String get completeLessonToSubmitHint =>
      "পাবলিক ডিরেক্টরিতে জমা দিতে যেকোনো একটি পাঠের ১০০% অডিও সম্পন্ন করুন";
  @override
  String get audioTeacherPillPrefix => "কণ্ঠ";
  @override
  String get teacherCloudStudioCardTitle => "উস্তাদ ক্লাউড স্টুডিও ও জয়েন কোড";
  @override
  String get teacherCloudStudioSignedOutDesc =>
      "অ্যাপের ভেতর থেকেই Gmail দিয়ে সাইন-ইন করে আপনার শিক্ষার্থী জয়েন কোড তৈরি করুন, অডিও আপলোড করুন এবং সম্পন্ন পাঠ পাবলিকে জমা দিন।";
  @override
  String get openAudioStudioAndSubmissionsBtn =>
      "অডিও স্টুডিও ও পাবলিক সাবমিশন খুলুন";
  @override
  String get generateNewCodeBtn => "নতুন কোড তৈরি";
  @override
  String get signInToSubmitPublicBtn => "পাবলিকে জমা দিতে সাইন-ইন করুন";
  @override
  String submitPublicProgressBtn(int uploaded, int total) =>
      "পাবলিকে জমা (${digits(uploaded)}/${digits(total)})";
  @override
  String get completeLessonBeforeSubmitMsg =>
      "পাবলিক ডিরেক্টরিতে জমা দিতে প্রথমে এই পাঠের ১০০% অডিও রেকর্ড ও আপলোড করুন।";
  @override
  String get workspaceSyncFailedMsg =>
      "সার্ভার থেকে উস্তাদ ওয়ার্কস্পেস লোড করা যায়নি। ইন্টারনেট সংযোগ বা ব্যাকএন্ড যাচাই করুন।";
  @override
  String get retryBtn => "আবার চেষ্টা";
  @override
  String get areYouATeacherCta => "আপনি কি উস্তাদ? সাইন-ইন করে অডিও যুক্ত করুন";
  @override
  String get completeQariProfileTitle => "আপনার পূর্ণ নাম নিশ্চিত করুন";
  @override
  String get completeQariProfileDesc =>
      "শিক্ষার্থী ও যাচাইকারীরা এই নামেই আপনার তিলাওয়াত চিনবেন। যেভাবে প্রদর্শিত হোক চান, আপনার পূর্ণ নামটি লিখুন।";
  @override
  String get fullQariNameLabel => "পূর্ণ নাম (ক্বারী / উস্তাদ) *";
  @override
  String get fullQariNameHint => "যেমন: ক্বারী মাওলানা আব্দুর রহমান";
  @override
  String get fullQariNameValidation =>
      "অনুগ্রহ করে আপনার পূর্ণ নাম লিখুন (কমপক্ষে ২ অক্ষর)।";
  @override
  String get saveFullNameBtn => "পূর্ণ নাম সংরক্ষণ";
  @override
  String get keepCurrentNameBtn => "এখনকার নাম রাখুন";
  @override
  String get qariProfileSavedMsg => "উস্তাদ প্রোফাইল সংরক্ষিত হয়েছে!";
}
