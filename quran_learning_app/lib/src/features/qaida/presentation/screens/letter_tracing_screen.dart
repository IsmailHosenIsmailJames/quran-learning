import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter/services.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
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
        QaidaItem(itemId: "tr_07", arabicIndopak: "خ", arabicUthmani: "خ", transliterationEn: "Khaa", transliterationBn: "খ", displayOrder: 7),
        QaidaItem(itemId: "tr_08", arabicIndopak: "د", arabicUthmani: "د", transliterationEn: "Daal", transliterationBn: "দাল", displayOrder: 8),
        QaidaItem(itemId: "tr_09", arabicIndopak: "ذ", arabicUthmani: "ذ", transliterationEn: "Dhaal", transliterationBn: "যাল", displayOrder: 9),
        QaidaItem(itemId: "tr_10", arabicIndopak: "ر", arabicUthmani: "ر", transliterationEn: "Raa", transliterationBn: "র", displayOrder: 10),
        QaidaItem(itemId: "tr_11", arabicIndopak: "ز", arabicUthmani: "ز", transliterationEn: "Zaa", transliterationBn: "যা", displayOrder: 11),
        QaidaItem(itemId: "tr_12", arabicIndopak: "س", arabicUthmani: "س", transliterationEn: "Seen", transliterationBn: "সীন", displayOrder: 12),
        QaidaItem(itemId: "tr_13", arabicIndopak: "ش", arabicUthmani: "ش", transliterationEn: "Sheen", transliterationBn: "শীন", displayOrder: 13),
        QaidaItem(itemId: "tr_14", arabicIndopak: "ص", arabicUthmani: "ص", transliterationEn: "Saad", transliterationBn: "ছোয়াদ", displayOrder: 14),
        QaidaItem(itemId: "tr_15", arabicIndopak: "ض", arabicUthmani: "ض", transliterationEn: "Daad", transliterationBn: "দ্বোয়াদ", displayOrder: 15),
        QaidaItem(itemId: "tr_16", arabicIndopak: "ط", arabicUthmani: "ط", transliterationEn: "Taa", transliterationBn: "ত্বোয়া", displayOrder: 16),
        QaidaItem(itemId: "tr_17", arabicIndopak: "ظ", arabicUthmani: "ظ", transliterationEn: "Zaa", transliterationBn: "যোয়া", displayOrder: 17),
        QaidaItem(itemId: "tr_18", arabicIndopak: "ع", arabicUthmani: "ع", transliterationEn: "Ayn", transliterationBn: "আইন", displayOrder: 18),
        QaidaItem(itemId: "tr_19", arabicIndopak: "غ", arabicUthmani: "غ", transliterationEn: "Ghayn", transliterationBn: "গাইন", displayOrder: 19),
        QaidaItem(itemId: "tr_20", arabicIndopak: "ف", arabicUthmani: "ف", transliterationEn: "Faa", transliterationBn: "ফা", displayOrder: 20),
        QaidaItem(itemId: "tr_21", arabicIndopak: "ق", arabicUthmani: "ق", transliterationEn: "Qaaf", transliterationBn: "ক্বফ", displayOrder: 21),
        QaidaItem(itemId: "tr_22", arabicIndopak: "ك", arabicUthmani: "ك", transliterationEn: "Kaaf", transliterationBn: "কাফ", displayOrder: 22),
        QaidaItem(itemId: "tr_23", arabicIndopak: "ل", arabicUthmani: "ل", transliterationEn: "Laam", transliterationBn: "লাম", displayOrder: 23),
        QaidaItem(itemId: "tr_24", arabicIndopak: "م", arabicUthmani: "م", transliterationEn: "Meem", transliterationBn: "মীম", displayOrder: 24),
        QaidaItem(itemId: "tr_25", arabicIndopak: "ن", arabicUthmani: "ن", transliterationEn: "Noon", transliterationBn: "নূন", displayOrder: 25),
        QaidaItem(itemId: "tr_26", arabicIndopak: "و", arabicUthmani: "و", transliterationEn: "Waaw", transliterationBn: "ওয়াও", displayOrder: 26),
        QaidaItem(itemId: "tr_27", arabicIndopak: "ه", arabicUthmani: "ه", transliterationEn: "Haa", transliterationBn: "গোল হা", displayOrder: 27),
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
  Map<String, QaidaAudioEntry> _manifest = const {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.items.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.items.length - 1);
    _loadManifest();
  }

  Future<void> _loadManifest() async {
    if (!getIt.isRegistered<QaidaManifestRemoteDataSource>()) return;
    try {
      final manifest = await getIt<QaidaManifestRemoteDataSource>()
          .getLessonManifest("noorani_l01", trackId: "noorani");
      if (mounted) {
        setState(() => _manifest = manifest);
      }
    } catch (_) {}
  }

  Future<void> _playCurrentLetter() async {
    if (!getIt.isRegistered<QaidaAudioEngine>()) return;
    final n = _currentIndex + 1;
    const lessonId = "noorani_l01";
    final itemId = "noorani_l01_i${n.toString().padLeft(2, '0')}";
    final played = await getIt<QaidaAudioEngine>().playItem(
      trackId: "noorani",
      lessonId: lessonId,
      itemId: itemId,
      audioUrl: _manifest[itemId]?.url,
      version: _manifest[itemId]?.version ?? 1,
    );
    if (!played && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(context.l10n.audioNotAddedOrOffline),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _openQuickJumpSheet() async {
    final p = context.palette;
    final l10n = context.l10n;
    final arabicFont = qaidaArabicFontFamily(widget.scriptType);
    final chosen = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.chooseLetter,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: p.ink,
                ),
              ),
              const Gap(4),
              Text(
                l10n.tapToPracticeLetter,
                style: TextStyle(fontSize: 12, color: p.mutedInk),
              ),
              const Gap(12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.45,
                ),
                child: SingleChildScrollView(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(widget.items.length, (idx) {
                        final it = widget.items[idx];
                        final selected = idx == _currentIndex;
                        return InkWell(
                          onTap: () => Navigator.of(ctx).pop(idx),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 62,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? p.emeraldSoft : p.recessed,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected ? p.emerald : p.border,
                                width: selected ? 1.6 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  qaidaArabicText(it, widget.scriptType),
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily: arabicFont,
                                    fontSize: 22,
                                    color: selected ? p.emerald : p.ink,
                                    height: 1.2,
                                  ),
                                ),
                                const Gap(2),
                                Text(
                                  it.localizedTransliteration(l10n),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: selected ? p.emerald : p.mutedInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) {
      _goTo(chosen);
    }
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
    final l10n = context.l10n;
    if (widget.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.letterWritingPractice)),
        body: Center(child: Text(l10n.noLettersFound)),
      );
    }

    final item = widget.items[_currentIndex];
    final arabicText = qaidaArabicText(item, widget.scriptType);
    final fontFamily = qaidaArabicFontFamily(widget.scriptType);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.letterWritingTitle),
        actions: [
          IconButton(
            onPressed: () => setState(() => _showGhostGuide = !_showGhostGuide),
            icon: Icon(
              _showGhostGuide
                  ? FluentIcons.eye_24_filled
                  : FluentIcons.eye_off_24_regular,
              color: _showGhostGuide ? p.emerald : p.mutedInk,
            ),
            tooltip: _showGhostGuide ? l10n.hideGuide : l10n.showGuide,
          ),
          IconButton(
            onPressed: _playCurrentLetter,
            icon: Icon(FluentIcons.speaker_2_24_regular, color: p.emerald),
            tooltip: l10n.listenPronunciation,
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 680,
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
                            l10n.isBangla
                                ? "${item.transliterationBn} (${item.transliterationEn})"
                                : item.transliterationEn,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: p.ink,
                            ),
                          ),
                          Text(
                            l10n.tracingHint,
                            style: TextStyle(fontSize: 12, color: p.mutedInk),
                          ),
                        ],
                      ),
                    ),
                    const Gap(8),
                    InkWell(
                      onTap: _openQuickJumpSheet,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: p.emeraldSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: p.emerald.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "${l10n.digits(_currentIndex + 1)} / ${l10n.digits(widget.items.length)}",
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                color: p.emerald,
                              ),
                            ),
                            const Gap(4),
                            Icon(
                              Icons.grid_view_rounded,
                              size: 14,
                              color: p.emerald,
                            ),
                          ],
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
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton.filledTonal(
                          onPressed: _strokes.isEmpty
                              ? null
                              : () => setState(() => _strokes.removeLast()),
                          icon: const Icon(FluentIcons.arrow_undo_20_regular),
                          tooltip: l10n.undo,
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
                          tooltip: l10n.clear,
                        ),
                        const Gap(6),
                        ChoiceChip(
                          label: Text(
                            _strokeWidth > 11 ? l10n.thickPen : l10n.thinPen,
                          ),
                          selected: _strokeWidth > 11,
                          onSelected: (v) =>
                              setState(() => _strokeWidth = v ? 14.0 : 9.0),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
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
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n.next),
                              const Gap(4),
                              const Icon(Icons.chevron_right_rounded, size: 18),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          ),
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
