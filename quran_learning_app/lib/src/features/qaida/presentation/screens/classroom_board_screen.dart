import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_teacher_local_ds.dart";
import "package:quran_learning/src/features/qaida/data/services/qaida_audio_engine.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/sabak_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/student_profile.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/utils/qaida_script_helper.dart";

/// Full-screen distraction-free Classroom Board / Focus Presenter.
/// Teachers can annotate directly on the board, toggle chalkboard/parchment,
/// and mark a student's progress live during a Sabak session.
class ClassroomBoardScreen extends StatefulWidget {
  final QaidaLesson lesson;
  final Map<String, QaidaAudioEntry> manifest;
  final int initialIndex;
  final StudentProfile? student;

  const ClassroomBoardScreen({
    super.key,
    required this.lesson,
    required this.manifest,
    this.initialIndex = 0,
    this.student,
  });

  @override
  State<ClassroomBoardScreen> createState() => _ClassroomBoardScreenState();
}

class _ClassroomBoardScreenState extends State<ClassroomBoardScreen> {
  late int _currentIndex;
  late String _scriptType;
  bool _chalkboardMode = false;
  bool _penActive = false;
  bool _showTransliteration = true;
  Color _penColor = const Color(0xFFA63D2F);
  final List<({List<Offset> points, Color color})> _strokes = [];
  List<Offset> _activeStroke = [];
  StudentProfile? _student;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.lesson.items.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.lesson.items.length - 1);
    _scriptType = context.read<AppPreferencesCubit>().state.scriptType;
    _student = widget.student;
  }

  void _goTo(int idx) {
    if (idx < 0 || idx >= widget.lesson.items.length) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentIndex = idx;
      _strokes.clear();
      _activeStroke = [];
    });
  }

  void _playItem(QaidaItem item) {
    final entry = widget.manifest[item.itemId];
    getIt<QaidaAudioEngine>().playItem(
      trackId: widget.lesson.trackId,
      lessonId: widget.lesson.lessonId,
      itemId: item.itemId,
      audioUrl: entry?.url,
      version: entry?.version ?? 1,
    );
  }

  Future<void> _markStudent(QaidaItem item, bool mastered) async {
    final s = _student;
    if (s == null) return;
    HapticFeedback.lightImpact();
    final updated =
        await getIt<QaidaTeacherLocalDataSource>().markStudentItemStatus(
      studentId: s.id,
      itemKey: "${widget.lesson.lessonId}::${item.itemId}",
      mastered: mastered,
    );
    if (mounted && updated != null) {
      setState(() => _student = updated);
    }
  }

  Future<void> _finishSabak() async {
    final s = _student;
    if (s == null) return;
    final l10n = context.l10n;
    await getIt<QaidaTeacherLocalDataSource>().addSabakLog(
      SabakEntry(
        id: "sabak_${DateTime.now().millisecondsSinceEpoch}",
        studentId: s.id,
        lessonId: widget.lesson.lessonId,
        lessonTitleBn: widget.lesson.titleBn,
        lessonTitleEn: widget.lesson.titleEn,
        rating: 5,
        notes: l10n.classroomBoardSabakNote,
        masteredCount: s.masteredItemIds
            .where((k) => k.startsWith("${widget.lesson.lessonId}::"))
            .length,
        revisionCount: s.revisionItemIds
            .where((k) => k.startsWith("${widget.lesson.lessonId}::"))
            .length,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.sabakRecordSaved)),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final lessonTitle = widget.lesson.localizedTitle(l10n);
    if (widget.lesson.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(lessonTitle)),
        body: Center(child: Text(l10n.noItemsFound)),
      );
    }

    final item = widget.lesson.items[_currentIndex];
    final localizedHint = item.localizedHint(l10n);
    final bgColor = _chalkboardMode ? const Color(0xFF10241D) : p.canvas;
    final boardCardColor =
        _chalkboardMode ? const Color(0xFF163128) : p.paper;
    final fgColor = _chalkboardMode ? const Color(0xFFF4EFE4) : p.ink;
    final mutedFg = _chalkboardMode ? const Color(0xFFA6BCB3) : p.mutedInk;
    final accent = _chalkboardMode ? p.gold : p.emerald;

    final itemKey = "${widget.lesson.lessonId}::${item.itemId}";
    final isMastered = _student?.masteredItemIds.contains(itemKey) ?? false;
    final needsRevision = _student?.revisionItemIds.contains(itemKey) ?? false;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: fgColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _student != null
                  ? "${_student!.name} · $lessonTitle"
                  : lessonTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fgColor,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              "${l10n.digits(_currentIndex + 1)} / ${l10n.digits(widget.lesson.items.length)}",
              style: TextStyle(fontSize: 11.5, color: mutedFg),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () =>
                setState(() => _showTransliteration = !_showTransliteration),
            icon: Icon(
              _showTransliteration
                  ? FluentIcons.text_font_size_24_filled
                  : FluentIcons.text_font_size_24_regular,
              color: _showTransliteration ? accent : mutedFg,
            ),
            tooltip: l10n.togglePronunciation,
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _chalkboardMode = !_chalkboardMode;
                _penColor = _chalkboardMode
                    ? const Color(0xFFE3B866)
                    : const Color(0xFFA63D2F);
              });
            },
            icon: Icon(
              _chalkboardMode
                  ? FluentIcons.weather_sunny_24_regular
                  : FluentIcons.board_24_regular,
              color: fgColor,
            ),
            tooltip: _chalkboardMode ? l10n.paperBoard : l10n.chalkboardMode,
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _scriptType =
                    _scriptType == "indopak" ? "uthmani" : "indopak";
              });
            },
            child: Text(
              _scriptType == "indopak" ? l10n.indopakShort : l10n.uthmaniShort,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 960,
          child: Column(
            children: [
            // Main Presentation & Drawing Board
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: boardCardColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _chalkboardMode
                          ? Colors.white.withValues(alpha: 0.14)
                          : p.border,
                      width: 1.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    qaidaArabicText(item, _scriptType),
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily:
                                          qaidaArabicFontFamily(_scriptType),
                                      fontSize: 140,
                                      height:
                                          _scriptType == "indopak" ? 1.4 : 1.2,
                                      color: fgColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (item.breakdownComponents != null &&
                                item.breakdownComponents!.isNotEmpty) ...[
                              const Gap(12),
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children:
                                      item.breakdownComponents!.map((c) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accent.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        c,
                                        style: TextStyle(
                                          fontFamily:
                                              qaidaArabicFontFamily(_scriptType),
                                          fontSize: 26,
                                          color: accent,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                            if (_showTransliteration) ...[
                              const Gap(14),
                              Text(
                                l10n.isBangla
                                    ? "${item.transliterationBn}  ·  ${item.transliterationEn}"
                                    : item.transliterationEn,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                            ],
                            if (localizedHint != null &&
                                localizedHint.isNotEmpty) ...[
                              const Gap(8),
                              Text(
                                localizedHint,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: mutedFg,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Pen Annotation Overlay
                      Positioned.fill(
                        child: IgnorePointer(
                          ignoring: !_penActive,
                          child: GestureDetector(
                            onPanStart: (d) {
                              setState(() {
                                _activeStroke = [d.localPosition];
                              });
                            },
                            onPanUpdate: (d) {
                              setState(() {
                                _activeStroke = [
                                  ..._activeStroke,
                                  d.localPosition,
                                ];
                              });
                            },
                            onPanEnd: (_) {
                              if (_activeStroke.isNotEmpty) {
                                setState(() {
                                  _strokes.add((
                                    points: _activeStroke,
                                    color: _penColor,
                                  ));
                                  _activeStroke = [];
                                });
                              }
                            },
                            child: CustomPaint(
                              painter: _BoardAnnotationPainter(
                                strokes: _strokes,
                                activeStroke: _activeStroke,
                                activeColor: _penColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Student Quick Assessment Bar (when teaching a student)
            if (_student != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _markStudent(item, true),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: isMastered
                              ? p.success.withValues(alpha: 0.16)
                              : null,
                          foregroundColor: isMastered ? p.success : fgColor,
                          side: BorderSide(
                            color: isMastered ? p.success : p.border,
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 17),
                        label: Text(l10n.canRead),
                      ),
                    ),
                    const Gap(8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _markStudent(item, false),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: needsRevision
                              ? p.warning.withValues(alpha: 0.16)
                              : null,
                          foregroundColor: needsRevision ? p.warning : fgColor,
                          side: BorderSide(
                            color: needsRevision ? p.warning : p.border,
                          ),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 17),
                        label: Text(l10n.needsRepeat),
                      ),
                    ),
                    const Gap(8),
                    FilledButton(
                      onPressed: _finishSabak,
                      child: Text(l10n.finishSabak),
                    ),
                  ],
                ),
              ),

            // Bottom Board Tools & Navigation
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => _playItem(item),
                    icon: const Icon(FluentIcons.speaker_2_24_filled),
                    tooltip: l10n.listen,
                  ),
                  const Gap(6),
                  ChoiceChip(
                    avatar: Icon(
                      FluentIcons.pen_20_filled,
                      size: 16,
                      color: _penActive ? accent : mutedFg,
                    ),
                    label: Text(l10n.penTool),
                    selected: _penActive,
                    onSelected: (v) => setState(() => _penActive = v),
                  ),
                  if (_strokes.isNotEmpty) ...[
                    const Gap(4),
                    IconButton(
                      onPressed: () => setState(() => _strokes.clear()),
                      icon: Icon(
                        FluentIcons.eraser_20_regular,
                        color: fgColor,
                      ),
                      tooltip: l10n.eraseMarks,
                    ),
                  ],
                  const Spacer(),
                  OutlinedButton(
                    onPressed: _currentIndex > 0
                        ? () => _goTo(_currentIndex - 1)
                        : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: fgColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    child: const Icon(Icons.chevron_left_rounded),
                  ),
                  const Gap(8),
                  FilledButton(
                    onPressed: _currentIndex < widget.lesson.items.length - 1
                        ? () => _goTo(_currentIndex + 1)
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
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
            ),
          ],
          ),
        ),
      ),
    );
  }
}

class _BoardAnnotationPainter extends CustomPainter {
  final List<({List<Offset> points, Color color})> strokes;
  final List<Offset> activeStroke;
  final Color activeColor;

  _BoardAnnotationPainter({
    required this.strokes,
    required this.activeStroke,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final all = [
      ...strokes,
      if (activeStroke.isNotEmpty) (points: activeStroke, color: activeColor),
    ];

    for (final s in all) {
      if (s.points.isEmpty) continue;
      final paint = Paint()
        ..color = s.color
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (s.points.length == 1) {
        canvas.drawCircle(s.points.first, 3.0, Paint()..color = s.color);
        continue;
      }

      final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
      for (int i = 1; i < s.points.length; i++) {
        path.lineTo(s.points[i].dx, s.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoardAnnotationPainter oldDelegate) => true;
}
