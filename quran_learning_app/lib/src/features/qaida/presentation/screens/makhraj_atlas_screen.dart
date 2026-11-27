import "dart:convert";

import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter/services.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_quiz_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_quiz_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";

/// Interactive 17 Makhraj Articulation Atlas & Complete Tajweed Reference Guide.
class MakhrajAtlasScreen extends StatefulWidget {
  const MakhrajAtlasScreen({super.key});

  @override
  State<MakhrajAtlasScreen> createState() => _MakhrajAtlasScreenState();
}

class _MakhrajAtlasScreenState extends State<MakhrajAtlasScreen> {
  int _activeTab = 0; // 0 = 17 Makharij, 1 = Tajweed Guide
  String _selectedZone = "all";
  bool _showLetterLookup = false;
  String? _selectedLetter;
  String? _playingLetter;

  QaidaLesson? _alphabetLesson;
  Map<String, QaidaItem> _letterItemMap = const {};
  Map<String, QaidaAudioEntry> _manifest = const {};

  static const List<({String key, String label})> _zones = [
    (key: "all", label: "সব (১৭টি)"),
    (key: "jauf", label: "জাওফ (মুখের খালি)"),
    (key: "halq", label: "হলক (কণ্ঠনালী)"),
    (key: "lisan", label: "লিসান (জিহ্বা)"),
    (key: "shafatan", label: "শাফাতান (দুই ঠোঁট)"),
    (key: "khaishum", label: "খাইশুম (নাক)"),
  ];

  static const Map<String, ({String title, String detail})> _zoneInfo = {
    "jauf": (
      title: "জাওফ — মুখের খালি জায়গা (১টি)",
      detail: "মুখ ও গলার ভেতরের শূন্যস্থান থেকে মাদের ৩টি হরফ (ا, و, ي) টেনে উচ্চারিত হয়।",
    ),
    "halq": (
      title: "হলক — কণ্ঠনালী (৩টি)",
      detail: "শুরু (বুকের দিক: ء, هـ), মধ্যভাগ (ع, ح) এবং শেষ (মুখের দিক: غ, خ) — মোট ৬ হরফ।",
    ),
    "lisan": (
      title: "লিসান — জিহ্বা (১০টি)",
      detail: "জিহ্বার গোড়া, মধ্যভাগ, কিনারা ও আগা মিলিয়ে সর্বাধিক ১০টি মাখরাজের ১৮টি হরফ।",
    ),
    "shafatan": (
      title: "শাফাতান — দুই ঠোঁট (২টি)",
      detail: "নিচের ঠোঁট ও ওপরের দাঁত (ف) এবং দুই ঠোঁটের ব্যবহার (ب, م, و) — ৪টি হরফ।",
    ),
    "khaishum": (
      title: "খাইশুম — নাকের বাঁশি (১টি)",
      detail: "গুন্নাহর সব ধ্বনি (নূন-মীম তাশদীদ, ইদগাম, ইখফা, ইক্বলাব) নাকের বাঁশি থেকে বের হয়।",
    ),
  };

  // Authentic 29 Arabic letters ordered for Quick Lookup strip
  static const List<String> _arabicLookupAlphabet = [
    "ا",
    "ب",
    "ت",
    "ث",
    "ج",
    "ح",
    "خ",
    "د",
    "ذ",
    "ر",
    "ز",
    "س",
    "ش",
    "ص",
    "ض",
    "ط",
    "ظ",
    "ع",
    "غ",
    "ف",
    "ق",
    "ك",
    "ل",
    "م",
    "ن",
    "و",
    "ه",
    "ء",
    "ي",
  ];

  @override
  void initState() {
    super.initState();
    _loadAlphabetAndAudio();
  }

  Future<void> _loadAlphabetAndAudio() async {
    try {
      final raw =
          await rootBundle.loadString("assets/qaida/noorani/lesson_01.json");
      final lesson = QaidaLesson.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      final map = <String, QaidaItem>{};
      for (final item in lesson.items) {
        final key = _normalizeBaseLetter(item.arabicIndopak);
        if (key.isNotEmpty) {
          map[key] = item;
        }
      }
      if (!mounted) return;
      setState(() {
        _alphabetLesson = lesson;
        _letterItemMap = map;
      });
    } catch (_) {
      // Safe fallback in isolated environments without bundle assets.
    }

    try {
      if (getIt.isRegistered<QaidaManifestRemoteDataSource>()) {
        final manifest = await getIt<QaidaManifestRemoteDataSource>()
            .getLessonManifest("noorani_l01", trackId: "noorani");
        if (mounted) {
          setState(() => _manifest = manifest);
        }
      }
    } catch (_) {}
  }

  String _normalizeBaseLetter(String rawArabic) {
    var clean = stripArabicDiacritics(rawArabic).replaceAll(" ", "");
    clean = clean.replaceAll("ـ", "").replaceAll("ى", "ي");
    return clean;
  }

  QaidaItem? _resolveItemForLetter(String rawArabic) {
    final key = _normalizeBaseLetter(rawArabic);
    return _letterItemMap[key];
  }

  bool _presetMatchesLetter(MakhrajPreset preset, String targetLetter) {
    final normalizedTarget = _normalizeBaseLetter(targetLetter);
    return preset.letterList.any(
      (token) => _normalizeBaseLetter(token) == normalizedTarget,
    );
  }

  Future<void> _playLetter(String rawArabic) async {
    HapticFeedback.selectionClick();
    final item = _resolveItemForLetter(rawArabic);
    if (item == null || !getIt.isRegistered<QaidaAudioEngine>()) return;

    setState(() => _playingLetter = rawArabic);
    bool played = false;
    try {
      played = await getIt<QaidaAudioEngine>().playItem(
        trackId: "noorani",
        lessonId: "noorani_l01",
        itemId: item.itemId,
        audioUrl: _manifest[item.itemId]?.url,
      );
    } catch (_) {
      played = false;
    }
    if (mounted) {
      if (_playingLetter == rawArabic) {
        setState(() => _playingLetter = null);
      }
      if (!played) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text("অডিও এখনো যুক্ত করা হয়নি বা ইন্টারনেট সংযোগ নেই"),
              duration: Duration(seconds: 2),
            ),
          );
      }
    }
  }

  void _openMakhrajQuiz() {
    final lesson = _alphabetLesson;
    if (lesson == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QaidaQuizScreen(
          lesson: lesson,
          manifest: _manifest,
          initialType: QaidaQuizType.makhraj,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final presets = MakhrajPreset.authentic17Presets;
    final List<MakhrajPreset> filtered;
    if (_selectedLetter != null) {
      filtered = presets
          .where((m) => _presetMatchesLetter(m, _selectedLetter!))
          .toList();
    } else if (_selectedZone == "all") {
      filtered = presets;
    } else {
      filtered = presets.where((m) => m.zoneKey == _selectedZone).toList();
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "মাখরাজ ও তাজবীদ নির্দেশিকা",
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink,
                                ),
                              ),
                              const Gap(2),
                              Text(
                                "১৭টি বিশুদ্ধ মাখরাজ ও তাজবীদের মূল কায়দাসমূহ",
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: p.mutedInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_alphabetLesson != null) ...[
                          const Gap(8),
                          FilledButton.tonalIcon(
                            onPressed: _openMakhrajQuiz,
                            icon: const Icon(
                              FluentIcons.quiz_new_24_regular,
                              size: 18,
                            ),
                            label: const Text(
                              "কুইজ",
                              style: TextStyle(fontSize: 12.5),
                            ),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const Gap(12),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: p.recessed,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        children: [
                          _TabButton(
                            label: "১৭ মাখরাজ",
                            selected: _activeTab == 0,
                            onTap: () => setState(() => _activeTab = 0),
                          ),
                          _TabButton(
                            label: "তাজবীদ সারসংক্ষেপ",
                            selected: _activeTab == 1,
                            onTap: () => setState(() => _activeTab = 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_activeTab == 0) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _VocalTractZoneCard(
                    selectedZone: _selectedZone,
                    zoneInfo: _zoneInfo[_selectedZone],
                    onZoneSelected: (z) => setState(() {
                      _selectedLetter = null;
                      _selectedZone = z == _selectedZone ? "all" : z;
                    }),
                    onResetZone: () => setState(() {
                      _selectedZone = "all";
                      _selectedLetter = null;
                    }),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                      child: Row(
                        children: [
                          _AtlasFilterPill(
                            icon: _selectedLetter != null
                                ? FluentIcons.dismiss_16_regular
                                : FluentIcons.search_16_regular,
                            label: _selectedLetter != null
                                ? "হরফ: $_selectedLetter"
                                : "হরফ খুঁজুন",
                            selected:
                                _showLetterLookup || _selectedLetter != null,
                            onTap: () => setState(() {
                              if (_selectedLetter != null) {
                                _selectedLetter = null;
                              } else {
                                _showLetterLookup = !_showLetterLookup;
                              }
                            }),
                          ),
                          Container(
                            width: 1,
                            height: 20,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            color: p.border,
                          ),
                          ..._zones.map((z) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _AtlasFilterPill(
                                label: z.label,
                                selected: _selectedLetter == null &&
                                    _selectedZone == z.key,
                                onTap: () => setState(() {
                                  _selectedLetter = null;
                                  _selectedZone = z.key;
                                }),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    if (_showLetterLookup || _selectedLetter != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: p.recessed.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.border),
                          ),
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _arabicLookupAlphabet.map((letter) {
                                  final isPicked = _selectedLetter == letter;
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 6),
                                    child: InkWell(
                                      onTap: () => setState(() {
                                        _selectedZone = "all";
                                        _selectedLetter =
                                            isPicked ? null : letter;
                                      }),
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isPicked
                                              ? p.emerald
                                              : p.paper,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isPicked
                                                ? p.emerald
                                                : p.border,
                                          ),
                                        ),
                                        child: Text(
                                          letter,
                                          style: TextStyle(
                                            fontFamily: "IndopakNastaleeq",
                                            fontSize: 19,
                                            color: isPicked ? p.paper : p.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                sliver: SliverList.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Gap(10),
                  itemBuilder: (context, index) {
                    final m = filtered[index];
                    return _MakhrajCard(
                      preset: m,
                      playingLetter: _playingLetter,
                      hasAudioEngine: _alphabetLesson != null,
                      onLetterTap: _playLetter,
                    );
                  },
                ),
              ),
            ] else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                sliver: SliverList.list(
                  children: [
                    _TajweedSummaryCard(
                      title: "৭টি মোটা (ইস্তিলা) হরফ",
                      arabic: "خ ص ض ط ظ غ ق",
                      rule:
                          "সর্বদা জিহ্বার গোড়া উপরের তালুর দিকে তুলে মুখ ভরে মোটা করে পড়তে হয় (সংক্ষেপে: خُصَّ ضَغْطٍ قِظْ)।",
                      tag: "heavy",
                      playingLetter: _playingLetter,
                      onLetterTap: _playLetter,
                    ),
                    const Gap(10),
                    _TajweedSummaryCard(
                      title: "৫টি ক্বলক্বলাহ হরফ",
                      arabic: "ق ط ب ج د",
                      rule:
                          "এই ৫টি হরফে জযম (সুকূন) বা থামার কারণে সাকিন হলে প্রতিধ্বনি বা ধাক্কাসহ স্পষ্ট উচ্চারণ করতে হয় (সংক্ষেপে: قُطْبُ جَدٍّ)।",
                      tag: "qalqalah",
                      playingLetter: _playingLetter,
                      onLetterTap: _playLetter,
                    ),
                    const Gap(10),
                    const _TajweedSummaryCard(
                      title: "নূন সাকিন ও তানবীনের ৪টি নিয়ম",
                      arabic: "نْ / ً ٍ ٌ",
                      rule:
                          "১. ইযহার (৬ হরফে স্পষ্ট: \u2067ء هـ ع ح غ خ\u2069)\n২. ইদগাম (৬ হরফে মিলানো: \u2067ي ر م ل و ن\u2069)\n৩. ইক্বলাব (\u2067ب\u2069 আসলে মীম দিয়ে গুন্নাহ)\n৪. ইখফা (বাকি ১৫ হরফে নাক দিয়ে গুন্নাহ)।",
                      tag: "ghunnah",
                    ),
                    const Gap(10),
                    const _TajweedSummaryCard(
                      title: "মীম সাকিনের ৩টি নিয়ম",
                      arabic: "مْ",
                      rule:
                          "১. ইখফায়ে শাফাবী (পরে ب আসলে ঠোঁট নরম করে গুন্নাহ)\n২. ইদগামে শাফাবী (পরে م আসলে মিলিয়ে গুন্নাহ)\n৩. ইযহারে শাফাবী (অন্য ২৬ হরফে গুন্নাহ ছাড়া স্পষ্ট)।",
                      tag: "ikhfa",
                    ),
                    const Gap(10),
                    const _TajweedSummaryCard(
                      title: "মাদের পরিমাণ",
                      arabic: "ا و ي · ٓ",
                      rule:
                          "• ১ আলিফ: মাদের হরফ, খাড়া হরকত, মাদ্দে বদল, মাদ্দে এওয়াজ।\n• ৩ আলিফ: মাদ্দে মুনফাসিল ও মাদ্দে আরেযী।\n• ৪ আলিফ: মাদ্দে মুত্তাসিল ও মাদ্দে লাযিম।",
                      tag: "madd",
                    ),
                    const Gap(10),
                    const _TajweedSummaryCard(
                      title: "‘র’ (ر) পুর ও বারিক নিয়ম",
                      arabic: "رَ رُ · رِ",
                      rule:
                          "• পুর (মোটা): র-এ যবর বা পেশ থাকলে, অথবা র সাকিনের ডানে যবর/পেশ থাকলে।\n• বারিক (চিকন): র-এ যের থাকলে, অথবা র সাকিনের ডানে আসল যের থাকলে ও পরে মোটা হরফ না থাকলে।",
                      tag: "pur",
                    ),
                    const Gap(10),
                    const _TajweedSummaryCard(
                      title: "আল্লাহ (اللّٰه) শব্দের লাম",
                      arabic: "اللّٰه",
                      rule:
                          "আল্লাহ শব্দের ডানে যবর বা পেশ থাকলে লাম মোটা (পুর) হয়, আর ডানে যের থাকলে লাম চিকন (বারিক) করে পড়তে হয়।",
                      tag: "lam_allah_pur",
                    ),
                    const Gap(10),
                    const _TajweedSummaryCard(
                      title: "ওয়াকফ (থামার) মূল চিহ্নসমূহ",
                      arabic: "مـ · ط · ج · ز · لا",
                      rule:
                          "• مـ (লাযিম): থামা আবশ্যক • ط (মুতলাক্ব): থামা উত্তম • ج (জায়েয): থামা বা পড়া উভয়ই জায়েয • ز/ص: মিলিয়ে পড়া উত্তম • لا: এখানে থামা নিষেধ।",
                      tag: "symbol",
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? p.paper : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: selected ? Border.all(color: p.border) : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? p.emerald : p.mutedInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VocalTractZoneCard extends StatelessWidget {
  final String selectedZone;
  final ({String title, String detail})? zoneInfo;
  final ValueChanged<String> onZoneSelected;
  final VoidCallback onResetZone;

  const _VocalTractZoneCard({
    required this.selectedZone,
    required this.zoneInfo,
    required this.onZoneSelected,
    required this.onResetZone,
  });

  static const List<
      ({String key, String numBn, String shortLabel, Offset pos})> _hotspots = [
    (
      key: "jauf",
      numBn: "১",
      shortLabel: "জাওফ",
      pos: Offset(0.61, 0.53),
    ),
    (
      key: "halq",
      numBn: "২",
      shortLabel: "হলক",
      pos: Offset(0.49, 0.77),
    ),
    (
      key: "lisan",
      numBn: "৩",
      shortLabel: "লিসান",
      pos: Offset(0.61, 0.67),
    ),
    (
      key: "shafatan",
      numBn: "৪",
      shortLabel: "শাফাতান",
      pos: Offset(0.77, 0.61),
    ),
    (
      key: "khaishum",
      numBn: "৫",
      shortLabel: "খাইশুম",
      pos: Offset(0.66, 0.43),
    ),
  ];

  Widget _buildDiagramBox(AppPalette p, double boxExtent) {
    final selectedSpot = _hotspots
        .cast<({String key, String numBn, String shortLabel, Offset pos})?>()
        .firstWhere(
          (h) => h?.key == selectedZone,
          orElse: () => null,
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: boxExtent,
        height: boxExtent,
        decoration: BoxDecoration(
          color: const Color(0xFFEDF3EF),
          border: Border.all(
            color: p.emerald.withValues(alpha: 0.2),
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                "assets/images/makhraj_vocal_tract.jpg",
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Icon(
                    FluentIcons.person_voice_24_regular,
                    size: 48,
                    color: p.emerald,
                  ),
                ),
              ),
            ),
            if (selectedSpot != null)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: p.emerald.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "${selectedSpot.numBn} · ${selectedSpot.shortLabel}",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: p.paper,
                    ),
                  ),
                ),
              ),
            for (final spot in _hotspots)
              Positioned(
                left: spot.pos.dx * boxExtent - 13,
                top: spot.pos.dy * boxExtent - 13,
                child: GestureDetector(
                  onTap: () => onZoneSelected(spot.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selectedZone == spot.key
                          ? p.emerald
                          : (selectedZone == "all"
                              ? p.gold
                              : p.mutedInk.withValues(alpha: 0.65)),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: selectedZone == spot.key ? 2.2 : 1.6,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(
                      spot.numBn,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendPills(AppPalette p, {required WrapAlignment alignment}) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: alignment,
      children: _hotspots.map((spot) {
        final isSelected = selectedZone == spot.key;
        return InkWell(
          onTap: () => onZoneSelected(spot.key),
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color:
                  isSelected ? p.emerald : p.paper.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? p.emerald : p.border,
              ),
            ),
            child: Text(
              "${spot.numBn} ${spot.shortLabel}",
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? p.paper : p.ink,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final info = zoneInfo;

    return MushafCard(
      backgroundColor: const Color(0xFFEDF3EF),
      padding: const EdgeInsets.all(14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 580;
          final headerRow = Row(
            children: [
              Expanded(
                child: Text(
                  info?.title ?? "৫টি মূল মাখরাজ অঞ্চল",
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: p.ink,
                  ),
                ),
              ),
              if (info != null)
                TextButton(
                  onPressed: onResetZone,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    "সব ১৭টি",
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          );

          final detailText = Text(
            info?.detail ??
                "যেকোনো নম্বর বা অঞ্চলে চাপ দিয়ে সংশ্লিষ্ট মাখরাজ ও হরফ দেখুন।",
            textAlign: isWide ? TextAlign.start : TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: p.mutedInk,
              height: 1.45,
            ),
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildDiagramBox(p, 236.0),
                const Gap(18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      headerRow,
                      const Gap(10),
                      _buildLegendPills(p, alignment: WrapAlignment.start),
                      const Gap(12),
                      detailText,
                    ],
                  ),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              headerRow,
              const Gap(10),
              Center(child: _buildDiagramBox(p, 224.0)),
              const Gap(10),
              _buildLegendPills(p, alignment: WrapAlignment.center),
              const Gap(8),
              detailText,
            ],
          );
        },
      ),
    );
  }
}

class _AtlasFilterPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AtlasFilterPill({
    this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? p.emeraldSoft : p.recessed,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? p.emerald.withValues(alpha: 0.5) : p.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: selected ? p.emerald : p.mutedInk,
              ),
              const Gap(6),
            ],
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? p.emerald : p.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MakhrajCard extends StatelessWidget {
  final MakhrajPreset preset;
  final String? playingLetter;
  final bool hasAudioEngine;
  final ValueChanged<String> onLetterTap;

  const _MakhrajCard({
    required this.preset,
    required this.playingLetter,
    required this.hasAudioEngine,
    required this.onLetterTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final letters = preset.letterList;
    final String? contextBadge =
        preset.id == 1 ? "মাদের হরফ" : (preset.id == 17 ? "গুন্নাহ" : null);

    return MushafCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AyahMedallion(number: preset.id, size: 36, isCompleted: true),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preset.titleBn,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: p.ink,
                      ),
                    ),
                    const Gap(2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            preset.zoneNameBn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: p.emerald,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (contextBadge != null) ...[
                          const Gap(8),
                          TajweedRulePill(
                            label: contextBadge,
                            color: p.gold,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(10),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: letters.map((letter) {
                final isPlaying = playingLetter == letter;
                return InkWell(
                  onTap: hasAudioEngine ? () => onLetterTap(letter) : null,
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isPlaying ? p.emeraldSoft : p.recessed,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isPlaying ? p.emerald : p.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          letter,
                          style: TextStyle(
                            fontFamily: "IndopakNastaleeq",
                            fontSize: 22,
                            height: 1.25,
                            color: isPlaying ? p.emerald : p.ink,
                          ),
                        ),
                        if (hasAudioEngine) ...[
                          const Gap(5),
                          Icon(
                            isPlaying
                                ? FluentIcons.speaker_2_16_filled
                                : FluentIcons.speaker_2_16_regular,
                            size: 13,
                            color: isPlaying ? p.emerald : p.mutedInk,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Gap(10),
          Text(
            preset.guideBn,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: p.ink.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _TajweedSummaryCard extends StatelessWidget {
  final String title;
  final String arabic;
  final String rule;
  final String tag;
  final String? playingLetter;
  final ValueChanged<String>? onLetterTap;

  const _TajweedSummaryCard({
    required this.title,
    required this.arabic,
    required this.rule,
    required this.tag,
    this.playingLetter,
    this.onLetterTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = tajweedColorForTag(tag, p);
    final bool hasInteractiveLetters =
        onLetterTap != null && !arabic.contains("/") && !arabic.contains("·");

    return MushafCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                FluentIcons.book_letter_24_regular,
                size: 19,
                color: accent,
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: p.ink,
                  ),
                ),
              ),
            ],
          ),
          const Gap(10),
          if (hasInteractiveLetters)
            Directionality(
              textDirection: TextDirection.rtl,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: arabic
                    .split(" ")
                    .where((s) => s.trim().isNotEmpty)
                    .map((letter) {
                  final isPlaying = playingLetter == letter;
                  return InkWell(
                    onTap: () => onLetterTap!(letter),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isPlaying
                            ? accent.withValues(alpha: 0.2)
                            : accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isPlaying
                              ? accent
                              : accent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            letter,
                            style: TextStyle(
                              fontFamily: "IndopakNastaleeq",
                              fontSize: 22,
                              color: accent,
                            ),
                          ),
                          const Gap(4),
                          Icon(
                            isPlaying
                                ? FluentIcons.speaker_2_16_filled
                                : FluentIcons.speaker_2_16_regular,
                            size: 12,
                            color: accent,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                arabic,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: "IndopakNastaleeq",
                  fontSize: 24,
                  color: accent,
                ),
              ),
            ),
          const Gap(10),
          Text(
            rule,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: p.ink.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}
