class MakhrajPreset {
  final int id;
  final String numberBn;
  final String zoneKey;
  final String zoneNameBn;
  final String zoneNameEn;
  final String letters;
  final String titleBn;
  final String titleEn;
  final String guideBn;
  final String guideEn;

  const MakhrajPreset({
    required this.id,
    required this.numberBn,
    required this.zoneKey,
    required this.zoneNameBn,
    this.zoneNameEn = "",
    required this.letters,
    required this.titleBn,
    required this.titleEn,
    required this.guideBn,
    required this.guideEn,
  });

  String get resolvedZoneNameEn {
    if (zoneNameEn.isNotEmpty) return zoneNameEn;
    switch (zoneKey) {
      case "jauf":
        return "Al-Jawf (Oral Cavity)";
      case "halq":
        return "Al-Halq (Throat)";
      case "lisan":
        return "Al-Lisan (Tongue)";
      case "shafatan":
        return "Ash-Shafatan (Both Lips)";
      case "khaishum":
        return "Al-Khaishum (Nasal Cavity)";
      default:
        return zoneKey;
    }
  }

  /// Individual Arabic tokens parsed cleanly from [letters].
  List<String> get letterList => letters
      .split(RegExp(r"[,،·]"))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  factory MakhrajPreset.fromJson(Map<String, dynamic> json) {
    return MakhrajPreset(
      id: json['id'] as int? ?? 0,
      numberBn: json['numberBn'] as String? ?? '',
      zoneKey: json['zoneKey'] as String? ?? 'lisan',
      zoneNameBn: json['zoneNameBn'] as String? ?? '',
      zoneNameEn: json['zoneNameEn'] as String? ?? '',
      letters: json['letters'] as String? ?? '',
      titleBn: json['titleBn'] as String? ?? '',
      titleEn: json['titleEn'] as String? ?? '',
      guideBn: json['guideBn'] as String? ?? '',
      guideEn: json['guideEn'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'numberBn': numberBn,
      'zoneKey': zoneKey,
      'zoneNameBn': zoneNameBn,
      'zoneNameEn': zoneNameEn,
      'letters': letters,
      'titleBn': titleBn,
      'titleEn': titleEn,
      'guideBn': guideBn,
      'guideEn': guideEn,
    };
  }

  static const List<MakhrajPreset> authentic17Presets = [
    MakhrajPreset(
      id: 1,
      numberBn: "১",
      zoneKey: "jauf",
      zoneNameBn: "জাওফ (মুখের খালি জায়গা)",
      zoneNameEn: "Al-Jawf (Oral Cavity)",
      letters: "ا, و, ي",
      titleBn: "মাখরাজ ১: মুখের খালি জায়গা",
      titleEn: "Makhraj 1: Empty space of mouth (Al-Jawf)",
      guideBn: "মুখ ও গলার ভেতরের খালি জায়গা হইতে মাদের ৩টি হরফ (যবরের পর খালি আলিফ, পেশের পর জযমওয়ালা ওয়াও, যেরের পর জযমওয়ালা ইয়া) স্বাভাবিক বাতাসে উচ্চারিত হয়।",
      guideEn: "Originates from the open oral cavity for elongated vowel sounds.",
    ),
    MakhrajPreset(
      id: 2,
      numberBn: "২",
      zoneKey: "halq",
      zoneNameBn: "হলক (কণ্ঠনালী)",
      zoneNameEn: "Al-Halq (Throat)",
      letters: "ء, هـ",
      titleBn: "মাখরাজ ২: হলকের শুরু (বুকের দিক)",
      titleEn: "Makhraj 2: Bottom of the throat",
      guideBn: "হলক বা কণ্ঠনালীর শুরু ভাগ (বুকের দিক · আক্বসাল হলক) হইতে হামযাহ (ء) এবং গোল হা (هـ) উচ্চারিত হয়।",
      guideEn: "Produced from the deepest part of the throat near the chest.",
    ),
    MakhrajPreset(
      id: 3,
      numberBn: "৩",
      zoneKey: "halq",
      zoneNameBn: "হলক (কণ্ঠনালী)",
      zoneNameEn: "Al-Halq (Throat)",
      letters: "ع, ح",
      titleBn: "মাখরাজ ৩: হলকের মধ্যভাগ",
      titleEn: "Makhraj 3: Middle of the throat",
      guideBn: "হলক বা কণ্ঠনালীর মধ্যভাগ হইতে আইন (ع) এবং হা (ح) উচ্চারিত হয়।",
      guideEn: "Produced from the middle portion of the throat.",
    ),
    MakhrajPreset(
      id: 4,
      numberBn: "৪",
      zoneKey: "halq",
      zoneNameBn: "হলক (কণ্ঠনালী)",
      zoneNameEn: "Al-Halq (Throat)",
      letters: "غ, خ",
      titleBn: "মাখরাজ ৪: হলকের শেষ (মুখের দিক)",
      titleEn: "Makhraj 4: Top of the throat",
      guideBn: "হলক বা কণ্ঠনালীর শেষ ভাগ (মুখের দিক · আদনাল হলক) হইতে গাইন (غ) এবং খ (خ) উচ্চারিত হয়।",
      guideEn: "Produced from the top part of the throat closest to the mouth.",
    ),
    MakhrajPreset(
      id: 5,
      numberBn: "৫",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ق",
      titleBn: "মাখরাজ ৫: জিহ্বার গোড়া ও নরম তালু",
      titleEn: "Makhraj 5: Deep tongue root & soft palate",
      guideBn: "জিহ্বার গোড়া তার বরাবর ওপরের নরম তালুর সাথে লাগিয়ে ক্বফ (ق) উচ্চারিত হয় (মোটা বা পুর করিয়া)।",
      guideEn: "Tongue root touches the opposite upper soft palate.",
    ),
    MakhrajPreset(
      id: 6,
      numberBn: "৬",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ك",
      titleBn: "মাখরাজ ৬: জিহ্বার গোড়া ও শক্ত তালু",
      titleEn: "Makhraj 6: Tongue root & hard palate",
      guideBn: "জিহ্বার গোড়া থেকে একটু সামনের অংশ তার বরাবর ওপরের তালুর সাথে লাগিয়ে কাফ (ك) উচ্চারিত হয়।",
      guideEn: "Slightly forward of the tongue root against the hard palate.",
    ),
    MakhrajPreset(
      id: 7,
      numberBn: "৭",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ج, ش, ي",
      titleBn: "মাখরাজ ৭: জিহ্বার মধ্যভাগ",
      titleEn: "Makhraj 7: Middle of the tongue",
      guideBn: "জিহ্বার মধ্যভাগ তার বরাবর ওপরের তালুর সাথে লাগিয়ে জীম (ج), শীন (ش) এবং ইয়া (ي) উচ্চারিত হয়।",
      guideEn: "Middle of the tongue contacts the upper roof of the mouth.",
    ),
    MakhrajPreset(
      id: 8,
      numberBn: "৮",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ض",
      titleBn: "মাখরাজ ৮: জিহ্বার গোড়ার কিনারা",
      titleEn: "Makhraj 8: Tongue side edge & molars",
      guideBn: "জিহ্বার গোড়ার কিনারা ওপরের মাড়ির দাঁতের গোড়ার সাথে লাগিয়ে দ্বোয়াদ (ض) উচ্চারিত হয়।",
      guideEn: "Side edge of the tongue touches the upper molar teeth.",
    ),
    MakhrajPreset(
      id: 9,
      numberBn: "৯",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ل",
      titleBn: "মাখরাজ ৯: জিহ্বার আগার কিনারা",
      titleEn: "Makhraj 9: Tongue front edge & gums",
      guideBn: "জিহ্বার আগার কিনারা সামনের ওপরের দাঁতের মাড়ির সাথে লাগিয়ে লাম (ل) উচ্চারিত হয়।",
      guideEn: "Front edge of the tongue touches the upper front gum line.",
    ),
    MakhrajPreset(
      id: 10,
      numberBn: "১০",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ن",
      titleBn: "মাখরাজ ১০: জিহ্বার আগা ও ওপরের তালু",
      titleEn: "Makhraj 10: Tongue tip & upper palate",
      guideBn: "জিহ্বার আগা তার বরাবর ওপরের তালুর সাথে লাগিয়ে নূন (ن) উচ্চারিত হয়।",
      guideEn: "Tip of the tongue touches the upper palate opposite to it.",
    ),
    MakhrajPreset(
      id: 11,
      numberBn: "১১",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ر",
      titleBn: "মাখরাজ ১১: জিহ্বার আগার পিঠ",
      titleEn: "Makhraj 11: Top side of the tongue tip",
      guideBn: "জিহ্বার আগার পিঠ তার বরাবর ওপরের তালুর সাথে লাগিয়ে র (ر) উচ্চারিত হয়।",
      guideEn: "Top surface of the tongue tip against the upper palate.",
    ),
    MakhrajPreset(
      id: 12,
      numberBn: "১২",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ت, د, ط",
      titleBn: "মাখরাজ ১২: জিহ্বার আগা ও ওপরের দুই দাঁতের গোড়া",
      titleEn: "Makhraj 12: Tongue tip & upper incisor roots",
      guideBn: "জিহ্বার আগা সামনের ওপরের দুই দাঁতের গোড়ার সাথে লাগিয়ে তা (ت), দাল (د) এবং ত্বোয়া (ط) উচ্চারিত হয়।",
      guideEn: "Tip of the tongue touches the roots of the upper two front teeth.",
    ),
    MakhrajPreset(
      id: 13,
      numberBn: "১৩",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ز, س, ص",
      titleBn: "মাখরাজ ১৩: জিহ্বার আগা ও নিচের দুই দাঁতের পেট",
      titleEn: "Makhraj 13: Tongue tip & lower incisors",
      guideBn: "জিহ্বার আগা সামনের নিচের দুই দাঁতের পেটের সাথে লাগিয়ে যা (ز), সীন (س) এবং ছোয়াদ (ص) শিস ধ্বনি সহ উচ্চারিত হয়।",
      guideEn: "Tip of the tongue rests just above the lower front teeth creating whistle effect.",
    ),
    MakhrajPreset(
      id: 14,
      numberBn: "১৪",
      zoneKey: "lisan",
      zoneNameBn: "লিসান (জিহ্বা)",
      zoneNameEn: "Al-Lisan (Tongue)",
      letters: "ث, ذ, ظ",
      titleBn: "মাখরাজ ১৪: জিহ্বার আগা ও ওপরের দুই দাঁতের আগা",
      titleEn: "Makhraj 14: Tongue tip & upper incisor edges",
      guideBn: "জিহ্বার আগা সামনের ওপরের দুই দাঁতের আগার সাথে লাগিয়ে নরমভাবে ছা (ث), যাল (ذ) এবং যোয়া (ظ) উচ্চারিত হয়।",
      guideEn: "Tip of the tongue touches the cutting edges of the upper two front teeth.",
    ),
    MakhrajPreset(
      id: 15,
      numberBn: "১৫",
      zoneKey: "shafatan",
      zoneNameBn: "শাফাতান (দুই ঠোঁট)",
      zoneNameEn: "Ash-Shafatan (Both Lips)",
      letters: "ف",
      titleBn: "মাখরাজ ১৫: নিচের ঠোঁটের পেট ও ওপরের দাঁতের আগা",
      titleEn: "Makhraj 15: Lower lip & upper teeth",
      guideBn: "নিচের ঠোঁটের ভেতরের পেট সামনের ওপরের দুই দাঁতের আগার সাথে লাগিয়ে ফা (ف) উচ্চারিত হয়।",
      guideEn: "Wet inside of the lower lip touches the edges of the upper two front teeth.",
    ),
    MakhrajPreset(
      id: 16,
      numberBn: "১৬",
      zoneKey: "shafatan",
      zoneNameBn: "শাফাতান (দুই ঠোঁট)",
      zoneNameEn: "Ash-Shafatan (Both Lips)",
      letters: "ب, م, و",
      titleBn: "মাখরাজ ১৬: দুই ঠোঁট",
      titleEn: "Makhraj 16: Both lips",
      guideBn: "দুই ঠোঁট হইতে বা (ب - ভেজা অংশ মিলিয়ে), মীম (م - শুকনা অংশ মিলিয়ে), ওয়াও (و - ঠোঁট গোল করিয়া) উচ্চারিত হয়।",
      guideEn: "Produced using both lips (closed or rounded).",
    ),
    MakhrajPreset(
      id: 17,
      numberBn: "১৭",
      zoneKey: "khaishum",
      zoneNameBn: "খাইশুম (নাকের বাঁশি)",
      zoneNameEn: "Al-Khaishum (Nasal Cavity)",
      letters: "نّ, مّ",
      titleBn: "মাখরাজ ১৭: নাকের বাঁশি (গুন্নাহ)",
      titleEn: "Makhraj 17: Nasal cavity (Ghunnah)",
      guideBn: "নাকের বাঁশি হইতে নূন ও মীম মুশদ্দাদ সহ গুন্নাহর সব ধ্বনি নাকের মাধ্যমে উচ্চারিত হয়।",
      guideEn: "Nasal resonance produced through the nasal cavity for Ghunnah.",
    ),
  ];
}
