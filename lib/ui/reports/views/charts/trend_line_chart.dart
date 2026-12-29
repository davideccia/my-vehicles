import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/dimens.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/series_keys.dart';
import 'chart_axes.dart';
import 'chart_data.dart';
import 'chart_frame.dart';

/// One or two lines over the buckets, with dots, gaps where a bucket has
/// no value and an optional dashed [referenceValue] line (km/L per bucket
/// with the period average; avg €/L per fuel group;
/// `docs/07-design-system.md` §11.4–§11.5, §11.8).
///
/// Takes plain values: [buckets] labels and one nullable value per bucket
/// in each series (null is a gap, never 0). The y-axis is fitted to the
/// data (and the reference) with 3–4 nice ticks labelled by [formatTick];
/// tooltips and semantics use [formatValue], `–` / "Non disponibile" for a
/// gap. Selection draws a 1dp crosshair and grows the dots; selection,
/// tooltip, keyboard and semantics come from [ChartFrame].
///
/// **Fewer than [minBuckets] buckets are not drawn**: the widget then
/// builds nothing and the caller shows `reportsTrendTooShort`. The table
/// view is a separate `ChartTable` the card swaps in.
class TrendLineChart extends StatelessWidget {
  /// Creates the chart.
  const TrendLineChart({
    required this.buckets,
    required this.series,
    required this.formatValue,
    required this.formatTick,
    required this.semanticsLabel,
    this.referenceValue,
    super.key,
  });

  /// The fewest buckets the chart draws.
  static const int minBuckets = 2;

  /// Dot radius, and when its bucket is selected.
  static const double dotRadius = 4;

  /// Dot radius of the selected bucket.
  static const double selectedDotRadius = 6;

  /// The x-axis buckets.
  final List<ChartBucket> buckets;

  /// The lines (one or two), each with one value per bucket.
  final List<ChartLineSeries> series;

  /// Formats a value for tooltips and semantics.
  final String Function(double value) formatValue;

  /// Formats a y-axis tick.
  final String Function(double value) formatTick;

  /// The chart's accessible name.
  final String semanticsLabel;

  /// The value of the dashed reference line (the period average), or null.
  final double? referenceValue;

  @override
  Widget build(BuildContext context) {
    if (buckets.length < minBuckets) return const SizedBox.shrink();
    final l10n = context.l10n;
    final values = [
      for (final s in series) ...s.values.nonNulls,
      ?referenceValue,
    ];
    final NiceScale scale;
    if (values.isEmpty) {
      scale = NiceScale.fit(0, 1);
    } else {
      final lo = values.reduce(math.min);
      final hi = values.reduce(math.max);
      final pad = hi > lo ? (hi - lo) * 0.15 : hi.abs() * 0.05;
      scale = NiceScale.fit(lo - pad, hi + pad);
    }

    String valueOf(double? v, {required String gap}) =>
        v == null ? gap : formatValue(v);

    return ChartFrame(
      buckets: buckets,
      semanticsLabel: semanticsLabel,
      bucketSemanticsLabel: (i) => l10n.reportsChartBucket(
        buckets[i].fullLabel,
        [
          for (final s in series)
            l10n.reportsSeriesValue(
              s.name,
              valueOf(s.values[i], gap: l10n.reportsNotAvailable),
            ),
        ].join(', '),
      ),
      dataKey: Object.hashAll([
        ...buckets,
        referenceValue,
        for (final s in series) ...[s.name, s.color, ...s.values],
      ]),
      tooltipRows: (i) => [
        for (final s in series)
          ChartTooltipRow(
            marker: SeriesLineKey(s.color),
            name: s.name,
            value: valueOf(s.values[i], gap: InsufficientFigure.dash),
          ),
      ],
      plotBuilder: (context, selected, _) => _plot(context, scale, selected),
    );
  }

  Widget _plot(BuildContext context, NiceScale scale, int? selected) {
    final theme = Theme.of(context);
    final colors = ChartColors.of(context);
    final cardColor =
        theme.cardTheme.color ?? theme.colorScheme.surfaceContainerLow;

    LineChartBarData line(ChartLineSeries s) => LineChartBarData(
      spots: [
        for (final (i, v) in s.values.indexed)
          v == null ? FlSpot.nullSpot : FlSpot(i + 0.5, v),
      ],
      color: s.color,
      barWidth: 2,
      isStrokeCapRound: true,
      isStrokeJoinRound: true,
      dotData: FlDotData(
        getDotPainter: (spot, _, _, index) => FlDotCirclePainter(
          radius: index == selected ? selectedDotRadius : dotRadius,
          color: s.color,
          strokeWidth: 2,
          strokeColor: cardColor,
        ),
      ),
    );

    return LineChart(
      duration: AppMotion.durationOf(context, AppMotion.medium),
      curve: AppMotion.emphasizedDecelerate,
      LineChartData(
        minX: 0,
        maxX: buckets.length.toDouble(),
        minY: scale.lo,
        maxY: scale.hi,
        lineTouchData: const LineTouchData(enabled: false),
        clipData: const FlClipData.none(),
        gridData: chartGrid(scale, colors),
        borderData: chartBaseline(colors),
        titlesData: chartTitles(scale, theme, formatTick),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            if (referenceValue != null)
              HorizontalLine(
                y: referenceValue!,
                color: colors.reference,
                strokeWidth: ReferenceLineStroke.width,
                dashArray: ReferenceLineStroke.dashArray,
              ),
          ],
          verticalLines: [
            if (selected != null)
              VerticalLine(
                x: selected + 0.5,
                color: colors.axis,
                strokeWidth: 1,
              ),
          ],
        ),
        lineBarsData: [for (final s in series) line(s)],
      ),
    );
  }
}
