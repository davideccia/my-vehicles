import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/dimens.dart';
import '../widgets/series_keys.dart';
import 'chart_axes.dart';
import 'chart_data.dart';
import 'chart_frame.dart';

/// Stacked columns, one per bucket, with the [series] stacked bottom-up
/// (Andamento della spesa: fuel then services;
/// `docs/07-design-system.md` §11.4–§11.5, §11.8).
///
/// Takes plain values: [buckets] labels and one value per bucket in each
/// series (0 for an empty bucket, never a gap). The y-axis is zero-based
/// with 3–4 nice ticks labelled by [formatTick] (e.g. `€200`); tooltips,
/// semantics and the "Totale" row use [formatValue] (e.g. `€212,95`).
/// Selection, tooltip, keyboard and semantics come from [ChartFrame];
/// fl_chart's own touch handling is off.
///
/// **Fewer than [minBuckets] buckets are not drawn** (one bar is not a
/// chart): the widget then builds nothing, and the caller shows the note
/// `reportsTrendTooShort` instead. The table view is a separate
/// `ChartTable` the card swaps in with a `TableToggleButton`.
class SpendColumnsChart extends StatelessWidget {
  /// Creates the chart.
  const SpendColumnsChart({
    required this.buckets,
    required this.series,
    required this.formatValue,
    required this.formatTick,
    required this.semanticsLabel,
    super.key,
  });

  /// The fewest buckets the chart draws.
  static const int minBuckets = 2;

  /// The widest a column gets, and its share of the bucket slot.
  static const double maxColumnWidth = 24;

  /// A column's width as a share of its bucket slot.
  static const double columnSlotShare = 0.62;

  /// The gap between stacked segments, in the card colour.
  static const double segmentGap = 2;

  /// The x-axis buckets.
  final List<ChartBucket> buckets;

  /// The stacked series, bottom first; each has one value per bucket.
  final List<ChartBarSeries> series;

  /// Formats a value for tooltips and semantics.
  final String Function(double value) formatValue;

  /// Formats a y-axis tick.
  final String Function(double value) formatTick;

  /// The chart's accessible name, e.g. from
  /// `BucketGranularity.chartSemanticsLabel`.
  final String semanticsLabel;

  double _total(int i) => series.fold(0, (sum, s) => sum + s.values[i]);

  @override
  Widget build(BuildContext context) {
    if (buckets.length < minBuckets) return const SizedBox.shrink();
    final l10n = context.l10n;
    final totals = [for (var i = 0; i < buckets.length; i++) _total(i)];
    final scale = NiceScale.fit(0, totals.reduce(math.max), zeroBased: true);

    String bucketLabel(int i) => l10n.reportsChartBucket(
      buckets[i].fullLabel,
      [
        for (final s in series)
          l10n.reportsSeriesValue(s.name, formatValue(s.values[i])),
        l10n.reportsSeriesValue(l10n.reportsTotal, formatValue(totals[i])),
      ].join(', '),
    );

    return ChartFrame(
      buckets: buckets,
      semanticsLabel: semanticsLabel,
      bucketSemanticsLabel: bucketLabel,
      showSelectionBand: true,
      dataKey: Object.hashAll([
        ...buckets,
        for (final s in series) ...[s.name, s.color, ...s.values],
      ]),
      tooltipRows: (i) => [
        for (final s in series)
          ChartTooltipRow(
            marker: SeriesSwatch(s.color),
            name: s.name,
            value: formatValue(s.values[i]),
          ),
        ChartTooltipRow(name: l10n.reportsTotal, value: formatValue(totals[i])),
      ],
      plotBuilder: (context, selected, slot) =>
          _plot(context, scale, selected, slot),
    );
  }

  Widget _plot(
    BuildContext context,
    NiceScale scale,
    int? selected,
    double slot,
  ) {
    final theme = Theme.of(context);
    final colors = ChartColors.of(context);
    final columnWidth = math.min(maxColumnWidth, slot * columnSlotShare);
    // The plot area fl_chart draws in: the plot minus the top padding.
    const plotPixels = ChartMetrics.plotHeight - ChartMetrics.topPadding;
    final unitsPerPixel = scale.hi / plotPixels;
    final gap = segmentGap * unitsPerPixel;
    final minSegment = unitsPerPixel;

    BarChartRodData rod(int i) {
      final items = <BarChartRodStackItem>[];
      var base = 0.0;
      for (final s in series) {
        final value = s.values[i];
        if (!(value > 0)) continue;
        final from = items.isEmpty ? base : base + gap;
        final to = math.max(base + value, from + minSegment);
        final dimmed = selected != null && selected != i;
        items.add(
          BarChartRodStackItem(
            from,
            to,
            dimmed ? s.color.withValues(alpha: 0.45) : s.color,
          ),
        );
        base = to;
      }
      return BarChartRodData(
        toY: base,
        width: columnWidth,
        color: const Color(0x00000000),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xs),
        ),
        rodStackItems: items,
      );
    }

    return BarChart(
      duration: AppMotion.durationOf(context, AppMotion.medium),
      curve: AppMotion.emphasizedDecelerate,
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        minY: 0,
        maxY: scale.hi,
        barTouchData: const BarTouchData(enabled: false),
        gridData: chartGrid(scale, colors),
        borderData: chartBaseline(colors),
        titlesData: chartTitles(scale, theme, formatTick),
        barGroups: [
          for (var i = 0; i < buckets.length; i++)
            BarChartGroupData(x: i, barRods: [rod(i)]),
        ],
      ),
    );
  }
}
