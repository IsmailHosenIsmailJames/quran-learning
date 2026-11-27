export interface TajweedRuleExample {
  arabicIndopak: string;
  arabicUthmani: string;
  transliterationBn: string;
  noteBn: string;
}

export interface TajweedRule {
  id: string;
  category: string;
  titleBn: string;
  titleEn: string;
  arabicLetters: string;
  summaryBn: string;
  summaryEn: string;
  detailedGuideBn: string;
  examples: TajweedRuleExample[];
  relatedLessonId?: string;
  colorHex: string;
  orderIndex: number;
  audioUrl?: string;
}

export const AUTHENTIC_TAJWEED_RULES: TajweedRule[] = [
  {
    id: 'sifat_istila',
    category: 'sifat',
    titleBn: 'পুর বা মোটা ৭টি হরফ (হুরুফে ইস্তি‘লা)',
    titleEn: '7 Heavy Letters (Huroof al-Istila)',
    arabicLetters: 'خ ص ض ط ظ غ ق',
    summaryBn: 'যেকোনো অবস্থায় এই ৭টি হরফ মুখ ভরে মোটা বা ভারী আওয়াজে উচ্চারণ করতে হয়।',
    summaryEn: 'These 7 elevated letters are always pronounced heavy (Tafkheem) by raising the back of the tongue.',
    detailedGuideBn:
      'আলাদাভাবে মুখস্থ রাখার বাক্য: خُصَّ ضَغْطٍ قِظْ (খুস্সা দাগত্বিন ক্বিয)। এই ৭টি হরফ উচ্চারণের সময় জিহ্বার গোড়া উপরের তালুর দিকে উঠে যায় ফলে আওয়াজ গম্ভীর ও মোটা হয়। বিশেষত যবর ও আলিফ মদ্দ থাকলে সবচেয়ে বেশি মোটা হয়।',
    examples: [
      {
        arabicIndopak: 'خَالِدِينَ',
        arabicUthmani: 'خَٰلِدِينَ',
        transliterationBn: 'খ-লিদীনা',
        noteBn: 'খ (خ) সর্বদা মোটা করে পড়তে হবে।',
      },
      {
        arabicIndopak: 'قَالَ رَبُّكَ',
        arabicUthmani: 'قَالَ رَبُّكَ',
        transliterationBn: 'ক্ব-লা রাব্বুকা',
        noteBn: 'ক্বফ (ق) ও র (ر) উভয়ই মোটা উচ্চারিত হয়েছে।',
      },
    ],
    relatedLessonId: 'noorani_l01',
    colorHex: '#EA580C',
    orderIndex: 1,
  },
  {
    id: 'qalqalah',
    category: 'sukun',
    titleBn: 'ক্বলক্বলাহ (প্রতিধ্বনি সহ উচ্চারণ)',
    titleEn: 'Qalqalah (Echoing Bounce)',
    arabicLetters: 'ق ط ب ج د',
    summaryBn: 'সুকূন বা জযম অবস্থায় এই ৫টি হরফে মাখরাজে ধাক্কা লেগে প্রতিধ্বনি সৃষ্টি হয়।',
    summaryEn: 'When carrying Sukun or stopping on them, these 5 letters bounce clearly off their articulation point.',
    detailedGuideBn:
      'সংগ্রহ বাক্য: قُطْبُ جَدٍّ (ক্বুত্ববু জাদ্দিন)। ক্বফ, ত্বোয়া, বা, জীম ও দাল হরফে জযম (ْ) থাকলে অথবা শব্দের শেষে ওয়াকফ করলে আওয়াজ আটকে না রেখে হালকা ধাক্কায় প্রতিধ্বনিত করতে হয়। ওয়াকফের অবস্থায় ও তাশদীদের সাথে ক্বলক্বলাহ তুলনামূলক স্পষ্ট হয় (কুবরা ও আকবর)।',
    examples: [
      {
        arabicIndopak: 'يَقْطَعُونَ',
        arabicUthmani: 'يَقْطَعُونَ',
        transliterationBn: 'ইয়াক্ব-ত্বা‘ঊনা',
        noteBn: 'শব্দের মাঝে ক্বফে জযম (সুগরা ক্বলক্বলাহ)।',
      },
      {
        arabicIndopak: 'قُلْ هُوَ اللّٰهُ أَحَدٌ ۝',
        arabicUthmani: 'قُلْ هُوَ اللَّهُ أَحَدٌ ۝',
        transliterationBn: 'কুল হুওয়াল্ল-হু আহাদ্',
        noteBn: 'আয়াতের শেষে দাল-এ ওয়াকফ করায় সুস্পষ্ট ক্বলক্বলাহ।',
      },
    ],
    relatedLessonId: 'noorani_l06',
    colorHex: '#0F766E',
    orderIndex: 2,
  },
  {
    id: 'ghunnah_wajib',
    category: 'ghunnah',
    titleBn: 'ওয়াজিব গুন্নাহ (নূন ও মীম মুশাদ্দাদ)',
    titleEn: 'Mandatory Nasalization (Wajib Ghunnah)',
    arabicLetters: 'نّ مّ',
    summaryBn: 'নূন (نّ) অথবা মীমে (مّ) তাশদীদ থাকলে কমপক্ষে ১ আলিফ (২ হারাকাত) নাকের বাঁশি থেকে গুন্নাহ করা ওয়াজিব।',
    summaryEn: 'Any Noon or Meem with Shaddah must be held with full nasal resonance for two counts.',
    detailedGuideBn:
      'নাকের ভেতরের অংশ বা খাইশুম থেকে আওয়াজ টেনে ধরে রাখাকে গুন্নাহ বলে। কুরআনের যেকোনো স্থানে نّ বা مّ দেখা গেলে তাড়াহুড়ো না করে পূর্ণ ২ হারাকাত (প্রায় ১ সেকেন্ড) নাসিকা সুর ধরে রাখতে হয়।',
    examples: [
      {
        arabicIndopak: 'إِنَّ الَّذِينَ',
        arabicUthmani: 'إِنَّ ٱلَّذِينَ',
        transliterationBn: 'ইন্নাল্লাযীনা',
        noteBn: 'নূন মুশাদ্দাদে পূর্ণ ওয়াজিব গুন্নাহ।',
      },
      {
        arabicIndopak: 'ثُمَّ كَلَّا',
        arabicUthmani: 'ثُمَّ كَلَّا',
        transliterationBn: 'ছুম্মা কাল্লা',
        noteBn: 'দুই ঠোঁট মিলিয়ে মীম মুশাদ্দাদে ওয়াজিব গুন্নাহ।',
      },
    ],
    relatedLessonId: 'noorani_l07',
    colorHex: '#059669',
    orderIndex: 3,
  },
  {
    id: 'nun_izhar',
    category: 'nun_sakin',
    titleBn: 'ইযহার (নূন সাকিন ও তানবীনের স্পষ্ট উচ্চারণ)',
    titleEn: 'Izhar Halqi (Clear Pronunciation)',
    arabicLetters: 'ء هـ ع ح غ خ',
    summaryBn: 'নূন সাকিন বা তানবীনের পর হলকের ৬টি হরফের কোনোটি আসলে গুন্নাহ ছাড়া স্পষ্ট করে পড়তে হয়।',
    summaryEn: 'Pronounce Noon Sakin or Tanween clearly without nasalization before the 6 throat letters.',
    detailedGuideBn:
      'হলকের হরফ ৬টি: হামযাহ (ء), গোল হা (هـ), আইন (ع), বড় হা (ح), গাইন (غ), খ (خ)। নূন সাকিন বা তানবীনের পর এই ৬টি হরফের যেকোনোটি আসলে নাক দিয়ে গুন্নাহ না করে নূনের উচ্চারণ একেবারে পরিষ্কার ও স্বাভাবিক গতিতে পড়তে হবে।',
    examples: [
      {
        arabicIndopak: 'مَنْ آمَنَ',
        arabicUthmani: 'مَنْ ءَامَنَ',
        transliterationBn: 'মান আ-মানা',
        noteBn: 'হামযাহর পূর্বে নূন সাকিন গুন্নাহ ছাড়া স্পষ্ট।',
      },
      {
        arabicIndopak: 'سَمِيعٌ عَلِيمٌ',
        arabicUthmani: 'سَمِيعٌ عَلِيمٌ',
        transliterationBn: 'সামী‘উন ‘আলীম',
        noteBn: 'আইনের পূর্বে তানবীন স্পষ্ট উচ্চারিত।',
      },
    ],
    relatedLessonId: 'noorani_l09',
    colorHex: '#0D9488',
    orderIndex: 4,
  },
  {
    id: 'nun_idgham',
    category: 'nun_sakin',
    titleBn: 'ইদগাম (মিলিয়ে পড়া ও ইদগামে মুত্বলাক)',
    titleEn: 'Idgham (Merging Rules)',
    arabicLetters: 'ي ر م ل و ن (يَرْمَلُونَ)',
    summaryBn: 'নূন সাকিন বা তানবীনের পর يَرْمَلُونَ এর ৬ হরফ আসলে পরবর্তী হরফে মিলিয়ে পড়তে হয়।',
    summaryEn: 'Merge Noon Sakin or Tanween into letters of Yarmaloon; with Ghunnah for Yanmoo (ي ن م و) and without for (ل ر).',
    detailedGuideBn:
      'ইদগাম ২ প্রকার: (১) ইদগামে বা-গুন্নাহ (ي ن م و - ইয়ানমূ ৪টি হরফে নাক দিয়ে গুন্নাহ সহ মিলিয়ে পড়া)। (২) ইদগামে বিলা-গুন্নাহ (ل ও ر - লাম ও র হরফে গুন্নাহ ছাড়া সরাসরি মিলিয়ে পড়া)। তবে একই শব্দের ভেতর হলে মিলানো যাবে না — যেমন دُنْيَا, بُنْيَانٌ, صِنْوَانٌ, قِنْوَانٌ (ইযহারে মুত্বলাক)।',
    examples: [
      {
        arabicIndopak: 'مَنْ يَعْمَلْ',
        arabicUthmani: 'مَن يَعْمَلْ',
        transliterationBn: 'মাইঁ-ইয়া‘মাল',
        noteBn: 'ইয়া (ي) থাকায় গুন্নাহ সহ ইদগাম।',
      },
      {
        arabicIndopak: 'مِنْ رَّبِّهِمْ',
        arabicUthmani: 'مِن رَّبِّهِمْ',
        transliterationBn: 'মির রাব্বিহিম',
        noteBn: 'র (ر) থাকায় গুন্নাহ ছাড়া সরাসরি ইদগাম।',
      },
    ],
    relatedLessonId: 'noorani_l09',
    colorHex: '#D97706',
    orderIndex: 5,
  },
  {
    id: 'nun_iqlab',
    category: 'nun_sakin',
    titleBn: 'ইক্বলাব (নূনকে মীমে পরিবর্তন)',
    titleEn: 'Iqlab (Conversion to Meem)',
    arabicLetters: 'ب',
    summaryBn: 'নূন সাকিন বা তানবীনের পর বা (ب) হরফ আসলে নূনের ধ্বনিকে মীম (م) দ্বারা পরিবর্তন করে গুন্নাহ সহ পড়া হয়।',
    summaryEn: 'Convert Noon Sakin or Tanween into a light hidden Meem with Ghunnah whenever followed by Baa (ب).',
    detailedGuideBn:
      'ইক্বলাবের হরফ মাত্র ১টি: বা (ب)। মুসহাফে প্রায়ই নূনের উপর বা তানবীনের পাশে ছোট একটি মীম (م) চিহ্ন দেওয়া থাকে। দুই ঠোঁট আলতোভাবে মিলিয়ে নাকের বাঁশি থেকে ২ হারাকাত গুন্নাহ করে পড়তে হয়।',
    examples: [
      {
        arabicIndopak: 'مِنْ بَعْدِ',
        arabicUthmani: 'مِنۢ بَعْدِ',
        transliterationBn: 'মিম্-বা‘দি',
        noteBn: 'বা-এর পূর্বে নূন সাকিন মীমে রূপান্তর।',
      },
      {
        arabicIndopak: 'سَمِيعٌ بَصِيرٌ',
        arabicUthmani: 'سَمِيعٌۢ بَصِيرٌ',
        transliterationBn: 'সামী‘উম্-বাছীর',
        noteBn: 'তানবীনের পর বা আসায় মীম সহ গুন্নাহ।',
      },
    ],
    relatedLessonId: 'noorani_l09',
    colorHex: '#2563EB',
    orderIndex: 6,
  },
  {
    id: 'nun_ikhfa',
    category: 'nun_sakin',
    titleBn: 'ইখফা (লুকিয়ে গুন্নাহ সহ পড়া)',
    titleEn: 'Ikhfa Haqiqi (Concealed Nasalization)',
    arabicLetters: 'ت ث ج د ذ ز س ش ص ض ط ظ ف ق ك',
    summaryBn: 'অবশিষ্ট ১৫টি হরফের কোনোটি নূন সাকিন বা তানবীনের পরে আসলে জিহ্বাকে মাখরাজ থেকে সামান্য সরিয়ে গুন্নাহ করতে হয়।',
    summaryEn: 'Conceal Noon Sakin or Tanween with 2-count Ghunnah while preparing the mouth for the following letter.',
    detailedGuideBn:
      'ইযহার (৬), ইদগাম (৬) ও ইক্বলাব (১) বাদে আরবি অবশিষ্ট ১৫টি হরফ ইখফার হরফ। এখানে নূনের স্থানে জিহ্বা পুরোপুরি না লাগিয়ে বরং পরবর্তী হরফের মাখরাজের কাছাকাছি রেখে নাকের সুরে ২ হারাকাত গুন্নাহ করা হয়। পরবর্তী হরফ মোটা (যেমন ق, ط, ص, ض, ظ) হলে গুন্নাহও মোটা হয়।',
    examples: [
      {
        arabicIndopak: 'مِنْ شَرِّ',
        arabicUthmani: 'مِن شَرِّ',
        transliterationBn: 'মিং-শাররি',
        noteBn: 'শীন (ش) পাতলা হরফ হওয়ায় পাতলা ইখফা গুন্নাহ।',
      },
      {
        arabicIndopak: 'مِنْ قَبْلِ',
        arabicUthmani: 'مِن قَبْلِ',
        transliterationBn: 'মিংক্বাবলি',
        noteBn: 'ক্বফ (ق) মোটা হরফ হওয়ায় মোটা ইখফা গুন্নাহ।',
      },
    ],
    relatedLessonId: 'noorani_l09',
    colorHex: '#7C3AED',
    orderIndex: 7,
  },
  {
    id: 'meem_sakin',
    category: 'meem_sakin',
    titleBn: 'মীম সাকিনের ৩টি নিয়ম (শাফাবী)',
    titleEn: '3 Rules of Meem Sakin',
    arabicLetters: 'م + ب / م / অন্যান্য ২৬ হরফ',
    summaryBn: 'মীম সাকিনের পর م আসলে ইদগাম (গুন্নাহ), ب আসলে ইখফা (গুন্নাহ), আর অন্য সব হরফে স্পষ্ট ইযহার হয়।',
    summaryEn: 'Idgham Shafawi before Meem, Ikhfa Shafawi before Baa, and Izhar Shafawi before all other 26 letters.',
    detailedGuideBn:
      '১. ইদগামে শাফাবী: مْ + م = মিলিয়ে ১ আলিফ গুন্নাহ (যেমন لَهُمْ مَّثَلًا)।\n২. ইখফায়ে শাফাবী: مْ + ب = দুই ঠোঁট হালকা মিলিয়ে ১ আলিফ গুন্নাহ (যেমন تَرْمِيهِمْ بِحِجَارَةٍ)।\n৩. ইযহারে শাফাবী: অন্য যেকোনো হরফে গুন্নাহ ছাড়া স্পষ্ট উচ্চারণ (বিশেষ করে و ও ف এর আগে সতর্ক থাকতে হয় যাতে গুন্নাহ বা লুকিয়ে না যায়)।',
    examples: [
      {
        arabicIndopak: 'لَهُمْ مَّغْفِرَةٌ',
        arabicUthmani: 'لَهُم مَّغْفِرَةٌ',
        transliterationBn: 'লাহুম্মাগফিরাতুন',
        noteBn: 'মীম সাকিনের পর মীম — ইদগামে শাফাবী।',
      },
      {
        arabicIndopak: 'عَلَيْهِمْ وَلَا',
        arabicUthmani: 'عَلَيْهِمْ وَلَا',
        transliterationBn: '‘আলাইহিম ওয়ালা',
        noteBn: 'ওয়াও-এর পূর্বে মীম সাকিন স্পষ্ট উচ্চারণ (ইযহারে শাফাবী)।',
      },
    ],
    relatedLessonId: 'noorani_l10',
    colorHex: '#0284C7',
    orderIndex: 8,
  },
  {
    id: 'madd_asli_fari',
    category: 'madd',
    titleBn: 'মদ্দের প্রকারভেদ (১ থেকে ৪ আলিফ টান)',
    titleEn: 'Rules of Elongation (Madd)',
    arabicLetters: 'ا و ي (এবং হামযাহ ও সুকূন)',
    summaryBn: 'মদ্দে আসলী ১ আলিফ (২ হারাকাত), মুনফাছিল ৩ আলিফ (৪-৫ হারাকাত) এবং মুত্তাছিল ও লাযিম ৪ আলিফ (৫-৬ হারাকাত) টানতে হয়।',
    summaryEn: 'Natural Madd (2 counts), Separated/Munfasil (4-5 counts), Connected/Muttasil & Necessary/Lazim (4-6 counts).',
    detailedGuideBn:
      '• মদ্দে ত্ববী‘ঈ / আসলী (১ আলিফ / ২ হারাকাত): যবরের পর খালি আলিফ, যেরের পর ইয়া সাকিন, পেশের পর ওয়াও সাকিন অথবা খাড়া যবর, খাড়া যের, উল্টো পেশ।\n• মদ্দে মুত্তাছিল (৩-৪ আলিফ / চিকন বা মোটা মদ্দ চিহ্ন ~): একই শব্দে মদ্দের হরফের পর হামযাহ (ء)।\n• মদ্দে মুনফাছিল (৩ আলিফ): মদ্দের হরফ এক শব্দে, পরের শব্দের শুরুতে হামযাহ।\n• মদ্দে লাযিম (৪ আলিফ / ৬ হারাকাত): মদ্দের হরফের পর আসলী সুকূন বা তাশদীদ (যেমন الضَّالِّينَ)।\n• মদ্দে আরিয: ওয়াকফের কারণে অস্থায়ী সুকূন হলে ১, ২ বা ৩ আলিফ টানা যায়।',
    examples: [
      {
        arabicIndopak: 'جَاءَ نَصْرُ اللّٰهِ',
        arabicUthmani: 'جَآءَ نَصْرُ ٱللَّهِ',
        transliterationBn: 'জা---আ নাছরুল্ল-হ',
        noteBn: 'একই শব্দে হামযাহ — মদ্দে মুত্তাছিল (৪ আলিফ)।',
      },
      {
        arabicIndopak: 'وَلَا الضَّالِّينَ',
        arabicUthmani: 'وَلَا ٱلضَّآلِّينَ',
        transliterationBn: 'ওয়ালায যোয়---ল্লীন',
        noteBn: 'মদ্দের পর তাশদীদ — মদ্দে লাযিম (৪ আলিফ)।',
      },
    ],
    relatedLessonId: 'noorani_l08',
    colorHex: '#9333EA',
    orderIndex: 9,
  },
  {
    id: 'raa_rules',
    category: 'raa_lam',
    titleBn: '‘র’ (ر) হরফ পুর ও বারীক পড়ার নিয়ম',
    titleEn: 'Heavy & Light Rules of Letter Raa',
    arabicLetters: 'ر',
    summaryBn: 'র-এ যবর বা পেশ থাকলে পুর (মোটা), আর যের থাকলে বারীক (চিকন) করে পড়তে হয়।',
    summaryEn: 'Raa is heavy (Tafkheem) with Fatha or Damma, and light (Tarqeeq) with Kasra, with specific Sukun rules.',
    detailedGuideBn:
      '• র পুর (মোটা) হয়: র-এ যবর/পেশ থাকলে; র সাকিনের পূর্বে যবর/পেশ থাকলে; র সাকিনের পূর্বে যের এবং পরে ইস্তিলা হরফ থাকলে (যেমন قِرْطَاسٍ, مِرْصَادًا)।\n• র বারীক (চিকন) হয়: র-এ যের থাকলে; র সাকিনের পূর্বে আসলী যের থাকলে (যেমন فِرْعَوْنَ); র সাকিনের পূর্বে ইয়া সাকিন থাকলে (যেমন خَيْرٌ, قَدِيرٌ ওয়াকফ অবস্থায়)।',
    examples: [
      {
        arabicIndopak: 'رَبَّنَا',
        arabicUthmani: 'رَبَّنَا',
        transliterationBn: 'রাব্বানা',
        noteBn: 'যবর থাকায় র মোটা (পুর)।',
      },
      {
        arabicIndopak: 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
        arabicUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
        transliterationBn: 'বিসমিল্লা-হির রাহমা-নির রাহীম',
        noteBn: 'র-এ যবর থাকায় মোটা, আর আল্লাহ শব্দের পূর্বে যের থাকায় লাম চিকন।',
      },
    ],
    relatedLessonId: 'noorani_l11',
    colorHex: '#B45309',
    orderIndex: 10,
  },
  {
    id: 'lam_jalalah',
    category: 'raa_lam',
    titleBn: 'আল্লাহ (اللّٰه) শব্দের লাম পড়ার নিয়ম',
    titleEn: 'Lam of Lafz al-Jalalah (Allah)',
    arabicLetters: 'اللّٰه',
    summaryBn: 'اللّٰه শব্দের পূর্বে যবর বা পেশ থাকলে লাম মোটা হয়, আর যের থাকলে লাম চিকন/পাতলা হয়।',
    summaryEn: 'The Lam in Allah is pronounced heavy when preceded by Fatha or Damma, and light when preceded by Kasra.',
    detailedGuideBn:
      'আরবি অন্যান্য সকল শব্দের লাম সর্বদা চিকন/পাতলা হয়। শুধুমাত্র মহান আল্লাহ তা‘আলার নাম (اللّٰه ও اللّٰهُمَّ) এর ক্ষেত্রে পূর্ববর্তী হরফে যবর বা পেশ থাকলে লামটি মুখ ভরে মোটা (তাল্ল-হু) করে পড়তে হয়, এবং পূর্ববর্তী হরফে যের থাকলে পাতলা (বিল্লা-হি) পড়তে হয়।',
    examples: [
      {
        arabicIndopak: 'قُلْ هُوَ اللّٰهُ',
        arabicUthmani: 'قُلْ هُوَ ٱللَّهُ',
        transliterationBn: 'কুল হুওয়াল্ল-হু',
        noteBn: 'পূর্বে ওয়াও-এ যবর থাকায় লাম মোটা।',
      },
      {
        arabicIndopak: 'أَعُوذُ بِاللّٰهِ',
        arabicUthmani: 'أَعُوذُ بِٱللَّهِ',
        transliterationBn: 'আ‘ঊযু বিল্লা-হি',
        noteBn: 'পূর্বে বা-এ যের থাকায় লাম পাতলা।',
      },
    ],
    relatedLessonId: 'tajweed_pro_l04',
    colorHex: '#059669',
    orderIndex: 11,
  },
  {
    id: 'waqf_rules',
    category: 'waqf',
    titleBn: 'ওয়াকফ ও বিরতি চিহ্নসমূহের নিয়ম',
    titleEn: 'Rules of Stopping (Waqf) & Pause Signs',
    arabicLetters: 'م ط ج ز ص لا ؞',
    summaryBn: 'ওয়াকফের সময় শেষ হরফের যবর, যের, পেশ ও দুই যের/দুই পেশ সাকিন হয়ে যায়; আর গোল তা (ة) হা (هْ) হয় এবং দুই যবর (ً) এক আলিফ (ا) হয়ে যায়।',
    summaryEn: 'Final short vowels drop to Sukun on pause, Taa Marbuta becomes Haa, and Tanween Fatha becomes 1-count Alif.',
    detailedGuideBn:
      '• م (ওয়াকফে লাযিম): থামা আবশ্যক, না থামলে অর্থ পাল্টে যেতে পারে।\n• ط (ওয়াকফে মুত্বলাক): থামা উত্তম।\n• ج (ওয়াকফে জায়িয): থামা ও চালিয়ে যাওয়া উভয়ই বৈধ (থামা ভালো)।\n• ز / ص: মিলিয়ে পড়া উত্তম।\n• لا (লা তাক্বিফ): এখানে থামা নিষেধ (আয়াতের শেষে হলে থামা যাবে)।\n• রূপান্তর নিয়ম: শেষ হরফের ১ হারাকাত সাকিন হবে; গোল তা (ة) সাকিন হা (هْ) হবে; আর খালি দুই যবর থাকলে ১ আলিফ মদ্দে ইওয়ায হয়ে থামবে।',
    examples: [
      {
        arabicIndopak: 'عَلِيمًا حَكِيمًا ۝',
        arabicUthmani: 'عَلِيمًا حَكِيمًا ۝',
        transliterationBn: '‘আলীমান হাকীমা',
        noteBn: 'শেষে দুই যবরে ওয়াকফ করলে ১ আলিফ মদ্দে ইওয়ায।',
      },
      {
        arabicIndopak: 'الْقَارِعَةُ ۝',
        arabicUthmani: 'ٱلْقَارِعَةُ ۝',
        transliterationBn: 'আল-ক্ব-রি‘আহ্',
        noteBn: 'গোল তা (ة) ওয়াকফের কারণে স্পষ্ট হা (هْ) হয়েছে।',
      },
    ],
    relatedLessonId: 'noorani_l12',
    colorHex: '#E11D48',
    orderIndex: 12,
  },
];
