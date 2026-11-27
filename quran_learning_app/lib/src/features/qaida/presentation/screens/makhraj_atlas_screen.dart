import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/makhraj_preset.dart";

/// Interactive 17 Makhraj Articulation Atlas & Complete Tajweed Reference Guide.
class MakhrajAtlasScreen extends StatefulWidget {
  const MakhrajAtlasScreen({super.key});

  @override
  State<MakhrajAtlasScreen> createState() => _MakhrajAtlasScreenState();
}

class _MakhrajAtlasScreenState extends State<MakhrajAtlasScreen> {
  int _activeTab = 0; // 0 = 17 Makharij, 1 = Tajweed Guide
  String _selectedZone = "all";

  static const List<({String key, String label})> _zones = [
    (key: "all", label: "সব (১৭টি)"),
    (key: "jauf", label: "জাওফ (মুখের খালি)"),
    (key: "halq", label: "হলক (কণ্ঠনালী)"),
    (key: "lisan", label: "লিসান (জিহ্বা)"),
    (key: "shafatan", label: "শাফাতান (দুই ঠোঁট)"),
    (key: "khaishum", label: "খাইশুম (নাক)"),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final presets = MakhrajPreset.authentic17Presets;
    final filtered = _selectedZone == "all"
        ? presets
        : presets.where((m) => m.zoneKey == _selectedZone).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "মাখরাজ ও তাজবীদ নির্দেশিকা",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: p.ink,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    "১৭টি বিশুদ্ধ মাখরাজ ও তাজবীদের মূল কায়দাসমূহ",
                    style: TextStyle(fontSize: 12.5, color: p.mutedInk),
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
            if (_activeTab == 0) ...[
              // Custom-painted 5-zone vocal tract diagram
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _VocalTractZoneCard(
                  selectedZone: _selectedZone,
                  onZoneSelected: (z) => setState(() => _selectedZone = z),
                ),
              ),
              const Gap(8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: _zones.map((z) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(z.label),
                        selected: _selectedZone == z.key,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _selectedZone = z.key),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const Gap(8),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Gap(10),
                  itemBuilder: (context, index) {
                    final m = filtered[index];
                    return _MakhrajCard(preset: m);
                  },
                ),
              ),
            ] else
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  children: const [
                    _TajweedSummaryCard(
                      title: "৭টি মোটা (ইস্তিলা) হরফ",
                      arabic: "خ ص ض ط ظ غ ق",
                      rule: "সর্বদা জিহ্বার গোড়া উপরের তালুর দিকে তুলে মুখ ভরে মোটা করে পড়তে হয় (সংক্ষেপে: خُصَّ ضَغْطٍ قِظْ)।",
                      tag: "heavy",
                    ),
                    Gap(10),
                    _TajweedSummaryCard(
                      title: "৫টি ক্বলক্বলাহ হরফ",
                      arabic: "ق ط ب ج د",
                      rule: "এই ৫টি হরফে জযম (সুকূন) বা থামার কারণে সাকিন হলে প্রতিধ্বনি বা ধাক্কাসহ স্পষ্ট উচ্চারণ করতে হয় (সংক্ষেপে: قُطْبُ جَدٍّ)।",
                      tag: "qalqalah",
                    ),
                    Gap(10),
                    _TajweedSummaryCard(
                      title: "নূন সাকিন ও তানবীনের ৪টি নিয়ম",
                      arabic: "نْ / ً ٍ ٌ",
                      rule: "১. ইযহার (৬ হরফে স্পষ্ট: ء هـ ع ح غ خ)\n২. ইদগাম (৬ হরফে মিলানো: ي ر م ل و ن)\n৩. ইক্বলাব (ب আসলে মীম দিয়ে গুন্নাহ)\n৪. ইখফা (বাকি ১৫ হরফে নাক দিয়ে গুন্নাহ)।",
                      tag: "ghunnah",
                    ),
                    Gap(10),
                    _TajweedSummaryCard(
                      title: "মীম সাকিনের ৩টি নিয়ম",
                      arabic: "مْ",
                      rule: "১. ইখফায়ে শাফাবী (পরে ب আসলে ঠোঁট নরম করে গুন্নাহ)\n২. ইদগামে শাফাবী (পরে م আসলে মিলিয়ে গুন্নাহ)\n৩. ইযহারে শাফাবী (অন্য ২৬ হরফে গুন্নাহ ছাড়া স্পষ্ট)।",
                      tag: "ikhfa",
                    ),
                    Gap(10),
                    _TajweedSummaryCard(
                      title: "মাদের পরিমাণ",
                      arabic: "ا و ي · ٓ",
                      rule: "• ১ আলিফ: মাদের হরফ, খাড়া হরকত, মাদ্দে বদল, মাদ্দে এওয়াজ।\n• ৩ আলিফ: মাদ্দে মুনফাসিল ও মাদ্দে আরেযী।\n• ৪ আলিফ: মাদ্দে মুত্তাসিল ও মাদ্দে লাযিম।",
                      tag: "madd",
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
  final ValueChanged<String> onZoneSelected;

  const _VocalTractZoneCard({
    required this.selectedZone,
    required this.onZoneSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MushafCard(
      backgroundColor: p.emeraldSoft.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: CustomPaint(
              painter: _ArticulationDiagramPainter(
                selectedZone: selectedZone,
                palette: p,
              ),
            ),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "৫টি মূল মাখরাজ অঞ্চল",
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: p.ink,
                  ),
                ),
                const Gap(4),
                Text(
                  "জাওফ (১), হলক (৩), লিসান (১০), শাফাতান (২) ও খাইশুম (১) — সর্বমোট ১৭টি মাখরাজ।",
                  style: TextStyle(
                    fontSize: 11.5,
                    color: p.mutedInk,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticulationDiagramPainter extends CustomPainter {
  final String selectedZone;
  final AppPalette palette;

  _ArticulationDiagramPainter({
    required this.selectedZone,
    required this.palette,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = palette.emerald.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // Stylized head-profile vocal tract silhouette
    final profile = Path()
      ..moveTo(size.width * 0.25, size.height * 0.15)
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.12,
        size.width * 0.80,
        size.height * 0.42,
      )
      ..lineTo(size.width * 0.88, size.height * 0.48)
      ..lineTo(size.width * 0.76, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.74,
        size.height * 0.74,
        size.width * 0.55,
        size.height * 0.76,
      )
      ..lineTo(size.width * 0.50, size.height * 0.92)
      ..moveTo(size.width * 0.25, size.height * 0.92)
      ..lineTo(size.width * 0.25, size.height * 0.15);

    canvas.drawPath(profile, outline);

    void drawZoneDot(String zone, Offset pos, double r) {
      final active = selectedZone == "all" || selectedZone == zone;
      canvas.drawCircle(
        pos,
        active ? r : r * 0.75,
        Paint()
          ..color = active
              ? palette.gold
              : palette.mutedInk.withValues(alpha: 0.35),
      );
    }

    drawZoneDot("khaishum", Offset(size.width * 0.68, size.height * 0.40), 5);
    drawZoneDot("jauf", Offset(size.width * 0.58, size.height * 0.52), 5.5);
    drawZoneDot("shafatan", Offset(size.width * 0.77, size.height * 0.56), 5);
    drawZoneDot("lisan", Offset(size.width * 0.55, size.height * 0.62), 6.5);
    drawZoneDot("halq", Offset(size.width * 0.40, size.height * 0.78), 5.5);
  }

  @override
  bool shouldRepaint(covariant _ArticulationDiagramPainter oldDelegate) =>
      oldDelegate.selectedZone != selectedZone;
}

class _MakhrajCard extends StatelessWidget {
  final MakhrajPreset preset;

  const _MakhrajCard({required this.preset});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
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
                    Text(
                      preset.zoneNameBn,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: p.emerald,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: p.recessed,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                child: Text(
                  preset.letters,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: "IndopakNastaleeq",
                    fontSize: 18,
                    color: p.ink,
                  ),
                ),
              ),
            ],
          ),
          const Gap(10),
          Text(
            preset.guideBn,
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: p.ink.withValues(alpha: 0.9),
            ),
          ),
          if (preset.guideEn.isNotEmpty) ...[
            const Gap(4),
            Text(
              preset.guideEn,
              style: TextStyle(fontSize: 11.5, color: p.mutedInk),
            ),
          ],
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

  const _TajweedSummaryCard({
    required this.title,
    required this.arabic,
    required this.rule,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = tajweedColorForTag(tag, p);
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
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: p.ink,
                  ),
                ),
              ),
            ],
          ),
          const Gap(10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              arabic,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: "IndopakNastaleeq",
                fontSize: 28,
                color: accent,
                height: 1.4,
              ),
            ),
          ),
          const Gap(10),
          Text(
            rule,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: p.ink,
            ),
          ),
        ],
      ),
    );
  }
}
