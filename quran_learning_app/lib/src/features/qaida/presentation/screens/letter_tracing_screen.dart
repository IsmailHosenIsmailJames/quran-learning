import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter/services.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";

/// Interactive Arabic letter tracing & calligraphy practice canvas.
class LetterTracingScreen extends StatefulWidget {
  final List<QaidaItem> items;
  final int initialIndex;
  final String scriptType;

  const LetterTracingScreen({
    super.key,
    required this.items,
    this.initialIndex = 0,
    this.scriptType = "indopak",
  });

  /// Default 29 Arabic letters for standalone writing practice from Practice Hub.
  static List<QaidaItem> get defaultAlphabetItems => const [
        QaidaItem(itemId: "tr_01", arabicIndopak: "ا", arabicUthmani: "ا", transliterationEn: "Alif", transliterationBn: "আলিফ", displayOrder: 1),
        QaidaItem(itemId: "tr_02", arabicIndopak: "ب", arabicUthmani: "ب", transliterationEn: "Baa", transliterationBn: "বা", displayOrder: 2),
        QaidaItem(itemId: "tr_03", arabicIndopak: "ت", arabicUthmani: "ت", transliterationEn: "Taa", transliterationBn: "তা", displayOrder: 3),
        QaidaItem(itemId: "tr_04", arabicIndopak: "ث", arabicUthmani: "ث", transliterationEn: "Thaa", transliterationBn: "ছা", displayOrder: 4),
        QaidaItem(itemId: "tr_05", arabicIndopak: "ج", arabicUthmani: "ج", transliterationEn: "Jeem", transliterationBn: "জীম", displayOrder: 5),
        QaidaItem(itemId: "tr_06", arabicIndopak: "ح", arabicUthmani: "ح", transliterationEn: "Haa", transliterationBn: "হা", displayOrder: 6),
        QaidaItem(itemId: "tr_07", arabicIndopak: "خ", arabicUthmani: "خ", transliterationEn: "Khaa", transliterationBn: "খা", displayOrder: 7),
        QaidaItem(itemId: "tr_08", arabicIndopak: "د", arabicUthmani: "د", transliterationEn: "Daal", transliterationBn: "দাল", displayOrder: 8),
        QaidaItem(itemId: "tr_09", arabicIndopak: "ذ", arabicUthmani: "ذ", transliterationEn: "Dhaal", transliterationBn: "যাল", displayOrder: 9),
        QaidaItem(itemId: "tr_10", arabicIndopak: "ر", arabicUthmani: "ر", transliterationEn: "Raa", transliterationBn: "র", displayOrder: 10),
        QaidaItem(itemId: "tr_11", arabicIndopak: "ز", arabicUthmani: "ز", transliterationEn: "Zaa", transliterationBn: "যা", displayOrder: 11),
        QaidaItem(itemId: "tr_12", arabicIndopak: "س", arabicUthmani: "س", transliterationEn: "Seen", transliterationBn: "সীন", displayOrder: 12),
        QaidaItem(itemId: "tr_13", arabicIndopak: "ش", arabicUthmani: "ش", transliterationEn: "Sheen", transliterationBn: "শীন", displayOrder: 13),
        QaidaItem(itemId: "tr_14", arabicIndopak: "ص", arabicUthmani: "ص", transliterationEn: "Saad", transliterationBn: "ছ্বদ", displayOrder: 14),
        QaidaItem(itemId: "tr_15", arabicIndopak: "ض", arabicUthmani: "ض", transliterationEn: "Daad", transliterationBn: "দ্বদ", displayOrder: 15),
        QaidaItem(itemId: "tr_16", arabicIndopak: "ط", arabicUthmani: "ط", transliterationEn: "Taa", transliterationBn: "ত্বোয়া", displayOrder: 16),
        QaidaItem(itemId: "tr_17", arabicIndopak: "ظ", arabicUthmani: "ظ", transliterationEn: "Zaa", transliterationBn: "জোয়া", displayOrder: 17),
        QaidaItem(itemId: "tr_18", arabicIndopak: "ع", arabicUthmani: "ع", transliterationEn: "Ayn", transliterationBn: "আইন", displayOrder: 18),
        QaidaItem(itemId: "tr_19", arabicIndopak: "غ", arabicUthmani: "غ", transliterationEn: "Ghayn", transliterationBn: "গাইন", displayOrder: 19),
        QaidaItem(itemId: "tr_20", arabicIndopak: "ف", arabicUthmani: "ف", transliterationEn: "Faa", transliterationBn: "ফা", displayOrder: 20),
        QaidaItem(itemId: "tr_21", arabicIndopak: "ق", arabicUthmani: "ق", transliterationEn: "Qaaf", transliterationBn: "ক্বফ", displayOrder: 21),
        QaidaItem(itemId: "tr_22", arabicIndopak: "ك", arabicUthmani: "ك", transliterationEn: "Kaaf", transliterationBn: "কাফ", displayOrder: 22),
        QaidaItem(itemId: "tr_23", arabicIndopak: "ل", arabicUthmani: "ل", transliterationEn: "Laam", transliterationBn: "লাম", displayOrder: 23),
        QaidaItem(itemId: "tr_24", arabicIndopak: "م", arabicUthmani: "م", transliterationEn: "Meem", transliterationBn: "মীম", displayOrder: 24),
        QaidaItem(itemId: "tr_25", arabicIndopak: "ن", arabicUthmani: "ن", transliterationEn: "Noon", transliterationBn: "নূন", displayOrder: 25),
        QaidaItem(itemId: "tr_26", arabicIndopak: "و", arabicUthmani: "و", transliterationEn: "Waaw", transliterationBn: "ওয়াও", displayOrder: 26),
        QaidaItem(itemId: "tr_27", arabicIndopak: "ه", arabicUthmani: "ه", transliterationEn: "Haa", transliterationBn: "হা", displayOrder: 27),
        QaidaItem(itemId: "tr_28", arabicIndopak: "ء", arabicUthmani: "ء", transliterationEn: "Hamzah", transliterationBn: "হামযাহ", displayOrder: 28),
        QaidaItem(itemId: "tr_29", arabicIndopak: "ي", arabicUthmani: "ي", transliterationEn: "Yaa", transliterationBn: "ইয়া", displayOrder: 29),
      ];

  @override
  State<LetterTracingScreen> createState() => _LetterTracingScreenState();
}

class _LetterTracingScreenState extends State<LetterTracingScreen> {
  late int _currentIndex;
  final List<List<Offset>> _strokes = [];
  List<Offset> _activeStroke = [];
  bool _showGhostGuide = true;
  double _strokeWidth = 10.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.items.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.items.length - 1);
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.items.length) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentIndex = index;
      _strokes.clear();
      _activeStroke = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (widget.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("হরফ লেখা অনুশীলন")),
        body: const Center(child: Text("কোনো হরফ পাওয়া যায়নি")),
      );
    }

    final item = widget.items[_currentIndex];
    final arabicText = qaidaArabicText(item, widget.scriptType);
    final fontFamily = qaidaArabicFontFamily(widget.scriptType);

    return Scaffold(
      appBar: AppBar(
        title: const Text("হরফ লেখা মশক"),
        actions: [
          IconButton(
            onPressed: () => setState(() => _showGhostGuide = !_showGhostGuide),
            icon: Icon(
              _showGhostGuide
                  ? FluentIcons.eye_24_filled
                  : FluentIcons.eye_off_24_regular,
              color: _showGhostGuide ? p.emerald : p.mutedInk,
            ),
            tooltip: _showGhostGuide ? "নমুনা লুকান" : "নমুনা দেখান",
          ),
          IconButton(
            onPressed: () {
              final n = _currentIndex + 1;
              final lessonId = "noorani_l01";
              final itemId = "noorani_l01_i${n.toString().padLeft(2, '0')}";
              getIt<QaidaAudioEngine>().playItem(
                trackId: "noorani",
                lessonId: lessonId,
                itemId: itemId,
              );
            },
            icon: Icon(FluentIcons.speaker_2_24_regular, color: p.emerald),
            tooltip: "উচ্চারণ শুনুন",
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top letter title & counter
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${item.transliterationBn} (${item.transliterationEn})",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                          ),
                        ),
                        Text(
                          "আঙুল দিয়ে দাগের ওপর হরফটি লিখুন",
                          style: TextStyle(fontSize: 12, color: p.mutedInk),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: p.emeraldSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${BanglaNumeralHelper.toBanglaDigits(_currentIndex + 1)} / ${BanglaNumeralHelper.toBanglaDigits(widget.items.length)}",
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: p.emerald,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tracing Parchment Canvas
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: p.paper,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: p.border, width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Ruled manuscript lines
                      CustomPaint(
                        painter: _RuledManuscriptPainter(
                          lineColor: p.border.withValues(alpha: 0.7),
                          baselineColor: p.gold.withValues(alpha: 0.35),
                        ),
                      ),
                      // Ghost letter guide
                      if (_showGhostGuide)
                        IgnorePointer(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  arabicText,
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily: fontFamily,
                                    fontSize: 220,
                                    height: 1.35,
                                    color: p.mutedInk.withValues(alpha: 0.16),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      // Finger drawing layer
                      GestureDetector(
                        onPanStart: (details) {
                          setState(() {
                            _activeStroke = [details.localPosition];
                          });
                        },
                        onPanUpdate: (details) {
                          setState(() {
                            _activeStroke = [
                              ..._activeStroke,
                              details.localPosition,
                            ];
                          });
                        },
                        onPanEnd: (_) {
                          if (_activeStroke.isNotEmpty) {
                            setState(() {
                              _strokes.add(_activeStroke);
                              _activeStroke = [];
                            });
                          }
                        },
                        child: CustomPaint(
                          painter: _InkStrokePainter(
                            strokes: _strokes,
                            activeStroke: _activeStroke,
                            inkColor: p.emerald,
                            strokeWidth: _strokeWidth,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom tools & prev/next
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _strokes.isEmpty
                        ? null
                        : () => setState(() => _strokes.removeLast()),
                    icon: const Icon(FluentIcons.arrow_undo_20_regular),
                    tooltip: "পূর্বাবস্থায় ফেরান",
                  ),
                  const Gap(6),
                  IconButton.filledTonal(
                    onPressed: _strokes.isEmpty
                        ? null
                        : () => setState(() {
                              _strokes.clear();
                              _activeStroke = [];
                            }),
                    icon: const Icon(FluentIcons.eraser_20_regular),
                    tooltip: "মুছে ফেলুন",
                  ),
                  const Gap(6),
                  ChoiceChip(
                    label: Text(_strokeWidth > 11 ? "মোটা কলম" : "চিকন কলম"),
                    selected: _strokeWidth > 11,
                    onSelected: (v) =>
                        setState(() => _strokeWidth = v ? 14.0 : 9.0),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: _currentIndex > 0
                        ? () => _goTo(_currentIndex - 1)
                        : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    child: const Icon(Icons.chevron_left_rounded),
                  ),
                  const Gap(8),
                  FilledButton(
                    onPressed: _currentIndex < widget.items.length - 1
                        ? () => _goTo(_currentIndex + 1)
                        : null,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("পরবর্তী"),
                        Gap(4),
                        Icon(Icons.chevron_right_rounded, size: 18),
                      ],
                    ),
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

class _RuledManuscriptPainter extends CustomPainter {
  final Color lineColor;
  final Color baselineColor;

  _RuledManuscriptPainter({
    required this.lineColor,
    required this.baselineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final guidePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    final basePaint = Paint()
      ..color = baselineColor
      ..strokeWidth = 1.5;

    final centerY = size.height * 0.56;
    canvas.drawLine(
      Offset(20, centerY),
      Offset(size.width - 20, centerY),
      basePaint,
    );
    canvas.drawLine(
      Offset(20, size.height * 0.30),
      Offset(size.width - 20, size.height * 0.30),
      guidePaint,
    );
    canvas.drawLine(
      Offset(20, size.height * 0.80),
      Offset(size.width - 20, size.height * 0.80),
      guidePaint,
    );
    canvas.drawLine(
      Offset(size.width / 2, 20),
      Offset(size.width / 2, size.height - 20),
      guidePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RuledManuscriptPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.baselineColor != baselineColor;
}

class _InkStrokePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> activeStroke;
  final Color inkColor;
  final double strokeWidth;

  _InkStrokePainter({
    required this.strokes,
    required this.activeStroke,
    required this.inkColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = inkColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in [...strokes, activeStroke]) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(
          stroke.first,
          strokeWidth / 2,
          Paint()..color = inkColor,
        );
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        final prev = stroke[i - 1];
        final curr = stroke[i];
        final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
        path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
      }
      path.lineTo(stroke.last.dx, stroke.last.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _InkStrokePainter oldDelegate) => true;
}
