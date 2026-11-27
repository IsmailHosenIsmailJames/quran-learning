import "package:material_ui/material_ui.dart";

/// A single item paired with the column span it occupies in an adaptive row.
class QaidaAdaptiveEntry<T> {
  final T item;
  final int span;

  const QaidaAdaptiveEntry({
    required this.item,
    required this.span,
  });
}

/// Content-measuring layout engine that assigns adaptive card spans based on
/// rendered text and chip widths so dense Arabic phrases and long Bangla labels
/// automatically expand cleanly onto 2-column or full-width rows.
class QaidaAdaptiveLayoutEngine {
  const QaidaAdaptiveLayoutEngine._();

  static ({int gridUnits, List<int> candidateCols}) gridSpecForMaxCols(
    int maxCols,
  ) {
    if (maxCols <= 1) return (gridUnits: 1, candidateCols: const [1]);
    if (maxCols == 2) return (gridUnits: 2, candidateCols: const [2, 1]);
    if (maxCols == 3) return (gridUnits: 6, candidateCols: const [3, 2, 1]);
    if (maxCols == 4) return (gridUnits: 4, candidateCols: const [4, 2, 1]);
    if (maxCols == 5) {
      return (gridUnits: 30, candidateCols: const [5, 3, 2, 1]);
    }
    if (maxCols == 6) {
      return (gridUnits: 6, candidateCols: const [6, 3, 2, 1]);
    }
    return (gridUnits: 42, candidateCols: const [7, 3, 2, 1]);
  }

  static double measureSingleLineWidth({
    required String text,
    required TextStyle style,
    required TextDirection textDirection,
    required TextScaler textScaler,
  }) {
    if (text.isEmpty) return 0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  static int resolveRequiredSpan({
    required double availableWidth,
    required int maxCols,
    required double crossAxisSpacing,
    required double tileHorizontalPadding,
    required String arabicText,
    required TextStyle arabicStyle,
    String? transliterationText,
    TextStyle? transliterationStyle,
    List<String> breakdownChips = const [],
    TextStyle? chipStyle,
    required TextScaler textScaler,
    double maxTransliterationLines = 1.85,
  }) {
    final spec = gridSpecForMaxCols(maxCols);

    final arabicWidth = measureSingleLineWidth(
      text: arabicText,
      style: arabicStyle,
      textDirection: TextDirection.rtl,
      textScaler: textScaler,
    );

    final double translitWidth =
        (transliterationText != null &&
                transliterationText.isNotEmpty &&
                transliterationStyle != null)
            ? measureSingleLineWidth(
                text: transliterationText,
                style: transliterationStyle,
                textDirection: TextDirection.ltr,
                textScaler: textScaler,
              )
            : 0;

    double chipsTotalWidth = 0;
    if (breakdownChips.isNotEmpty && chipStyle != null) {
      for (final chip in breakdownChips) {
        chipsTotalWidth += measureSingleLineWidth(
              text: chip,
              style: chipStyle,
              textDirection: TextDirection.rtl,
              textScaler: textScaler,
            ) +
            18.0;
      }
    }

    for (final cols in spec.candidateCols) {
      final tileWidth =
          (availableWidth - crossAxisSpacing * (cols - 1)) / cols;
      final innerWidth =
          (tileWidth - tileHorizontalPadding).clamp(40.0, double.infinity);

      final arabicFits = arabicWidth <= innerWidth;
      final translitFits = translitWidth <= 0 ||
          translitWidth <= innerWidth * maxTransliterationLines;
      final chipsFit = breakdownChips.isEmpty ||
          chipsTotalWidth <=
              innerWidth * (breakdownChips.length <= 3 ? 1.15 : 2.15);

      if (arabicFits && translitFits && chipsFit) {
        return spec.gridUnits ~/ cols;
      }
    }

    return spec.gridUnits;
  }

  static List<List<QaidaAdaptiveEntry<T>>> packRows<T>({
    required List<QaidaAdaptiveEntry<T>> entries,
    required int gridUnits,
  }) {
    if (entries.isEmpty) return const [];
    final rows = <List<QaidaAdaptiveEntry<T>>>[];
    var currentRow = <QaidaAdaptiveEntry<T>>[];
    var currentSum = 0;

    for (final entry in entries) {
      final clampedSpan = entry.span.clamp(1, gridUnits);
      final normalized = clampedSpan == entry.span
          ? entry
          : QaidaAdaptiveEntry<T>(item: entry.item, span: clampedSpan);

      if (currentRow.isNotEmpty && currentSum + normalized.span > gridUnits) {
        rows.add(currentRow);
        currentRow = [normalized];
        currentSum = normalized.span;
      } else {
        currentRow.add(normalized);
        currentSum += normalized.span;
      }
    }

    if (currentRow.isNotEmpty) {
      rows.add(currentRow);
    }
    return rows;
  }
}

/// Sliver that measures its cross-axis extent, resolves per-item spans via
/// [QaidaAdaptiveLayoutEngine], and renders aligned uniform-height rows.
class SliverQaidaAdaptiveRows<T> extends StatelessWidget {
  final List<T> items;
  final int Function(double maxWidth) maxColsResolver;
  final int Function(
    T item,
    double availableWidth,
    int maxCols,
    TextScaler textScaler,
  ) spanResolver;
  final Widget Function(
    BuildContext context,
    T item, {
    required bool isFullWidth,
    required int span,
    required int gridUnits,
  }) itemBuilder;
  final EdgeInsetsGeometry padding;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final TextDirection textDirection;

  const SliverQaidaAdaptiveRows({
    super.key,
    required this.items,
    required this.maxColsResolver,
    required this.spanResolver,
    required this.itemBuilder,
    this.padding = const EdgeInsets.fromLTRB(16, 6, 16, 24),
    this.crossAxisSpacing = 10,
    this.mainAxisSpacing = 10,
    this.textDirection = TextDirection.rtl,
  });

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final resolvedPadding = padding.resolve(Directionality.of(context));
        final availableWidth =
            (constraints.crossAxisExtent - resolvedPadding.horizontal)
                .clamp(120.0, double.infinity);
        final maxCols = maxColsResolver(constraints.crossAxisExtent);
        final gridUnits =
            QaidaAdaptiveLayoutEngine.gridSpecForMaxCols(maxCols).gridUnits;
        final textScaler = MediaQuery.textScalerOf(context);

        final entries = [
          for (final item in items)
            QaidaAdaptiveEntry<T>(
              item: item,
              span: spanResolver(item, availableWidth, maxCols, textScaler),
            ),
        ];

        final rows = QaidaAdaptiveLayoutEngine.packRows(
          entries: entries,
          gridUnits: gridUnits,
        );

        return SliverPadding(
          padding: padding,
          sliver: SliverList.builder(
            itemCount: rows.length,
            itemBuilder: (context, rowIndex) {
              final row = rows[rowIndex];
              var rowSum = 0;
              for (final entry in row) {
                rowSum += entry.span;
              }

              final rowChildren = <Widget>[];
              for (int i = 0; i < row.length; i++) {
                if (i > 0) {
                  rowChildren.add(SizedBox(width: crossAxisSpacing));
                }
                final entry = row[i];
                rowChildren.add(
                  Expanded(
                    flex: entry.span,
                    child: itemBuilder(
                      context,
                      entry.item,
                      isFullWidth: entry.span >= gridUnits,
                      span: entry.span,
                      gridUnits: gridUnits,
                    ),
                  ),
                );
              }

              if (rowSum < gridUnits) {
                rowChildren.add(SizedBox(width: crossAxisSpacing));
                rowChildren.add(Spacer(flex: gridUnits - rowSum));
              }

              return Padding(
                padding: EdgeInsets.only(
                  bottom: rowIndex < rows.length - 1 ? mainAxisSpacing : 0,
                ),
                child: Directionality(
                  textDirection: textDirection,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: rowChildren,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
