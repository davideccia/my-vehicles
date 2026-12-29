import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/labels.dart';
import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../charts/chart_data.dart';
import '../charts/chart_table.dart';
import '../charts/trend_line_chart.dart';
import '../report_icons.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';
import '../widgets/series_keys.dart';

/// Prezzo del carburante (`docs/06-reports.md` §4.6,
/// `docs/07-design-system.md` §11.2, §11.4): one row per fuel group (name,
/// price range, refuel count, volume-weighted average per unit), then the
/// average price per bucket of [buckets], one line per group, swappable for
/// its table; with fewer than 2 buckets a note replaces the chart.
///
/// A group's colour follows its fuel type, never its rank: petrol is
/// always `series1`, diesel `series2` (`FuelType` declaration order), even
/// when only one group is present.
class FuelPriceSection extends StatelessWidget {
  /// Creates the section for [section], charted over [buckets].
  const FuelPriceSection({
    required this.section,
    required this.buckets,
    super.key,
  });

  /// The fuel groups, in `FuelType` order.
  final ReportSection<List<FuelPriceGroup>> section;

  /// The report's chart buckets.
  final BucketPlan buckets;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canChart =
        (section.dataOrNull?.isNotEmpty ?? false) &&
        buckets.buckets.length >= minChartBuckets;
    return ChartOrTable(
      builder: (context, showTable, toggle) => ReportSectionCard(
        icon: ReportIcons.fuelPrice,
        title: l10n.reportsFuelPriceTitle,
        actions: [if (canChart) toggle],
        child: switch (section) {
          SectionReady(:final data) when data.isNotEmpty => _Groups(
            groups: data,
            buckets: buckets,
            canChart: canChart,
            showTable: showTable,
          ),
          SectionInsufficient(:final reason) => InsufficientValue(reason),
          _ => ReportEmptyLine(l10n.reportsNoRefuelsInPeriod),
        },
      ),
    );
  }
}

/// The group rows, then the trend chart or its table (or the too-short
/// note).
class _Groups extends StatelessWidget {
  const _Groups({
    required this.groups,
    required this.buckets,
    required this.canChart,
    required this.showTable,
  });

  final List<FuelPriceGroup> groups;
  final BucketPlan buckets;
  final bool canChart;
  final bool showTable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = context.formatters;
    final colors = ChartColors.of(context);
    final multi = groups.length > 1;
    final chartBuckets = ChartBucket.listFor(
      buckets.buckets,
      buckets.granularity,
      f,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ReportRowList(
          children: [
            for (final g in groups)
              ReportRow(
                leading: multi
                    ? SeriesLineKey(colors.forFuelType(g.fuelType))
                    : null,
                title: fuelTypeLabel(l10n, g.fuelType),
                subtitle: Text(
                  '${l10n.reportsPriceRange(f.moneyUnit(g.minUnitPrice), f.moneyUnit(g.maxUnitPrice))}'
                  ' · ${l10n.reportsRefuelCount(g.refuelCount)}',
                ),
                value: f.pricePerUnit(g.avgPrice, g.fuelUnit.physicalUnit),
                valueStyle: AppTextStyles.figureMedium,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (!canChart)
          ReportNote(l10n.reportsTrendTooShort)
        else if (showTable)
          _table(context, chartBuckets)
        else
          _chart(context, colors, chartBuckets),
      ],
    );
  }

  Widget _chart(
    BuildContext context,
    ChartColors colors,
    List<ChartBucket> chartBuckets,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final f = context.formatters;
    final granularity = buckets.granularity;
    final series = [
      for (final g in groups)
        ChartLineSeries(
          name: fuelTypeLabel(l10n, g.fuelType),
          color: colors.forFuelType(g.fuelType),
          values: g.trend,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.reportsAvgPricePerLitreTrend(granularity.name),
          style: theme.mutedCaption,
        ),
        const SizedBox(height: AppSpacing.xs),
        ChartLegend(
          items: [
            for (final s in series)
              ChartLegendItem(marker: SeriesLineKey(s.color), label: s.name),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TrendLineChart(
          buckets: chartBuckets,
          series: series,
          // One unit exists today (FuelUnit.liters); each group carries its own.
          formatValue: (v) =>
              f.pricePerUnit(v, groups.first.fuelUnit.physicalUnit),
          formatTick: f.money,
          semanticsLabel: granularity.chartSemanticsLabel(l10n, [
            for (final s in series) s.name,
          ]),
        ),
      ],
    );
  }

  Widget _table(BuildContext context, List<ChartBucket> chartBuckets) {
    final l10n = context.l10n;
    final f = context.formatters;
    return ChartTable(
      bucketHeader: buckets.granularity.tableHeader(l10n),
      columns: [
        for (final g in groups)
          l10n.reportsNameWithUnit(
            fuelTypeLabel(l10n, g.fuelType),
            f.pricePerUnitLabel(g.fuelUnit.physicalUnit),
          ),
      ],
      rows: [
        for (final (i, b) in chartBuckets.indexed)
          [
            b.fullLabel,
            for (final g in groups)
              if (g.trend[i] case final v?)
                f.decimal3(v)
              else
                InsufficientFigure.dash,
          ],
      ],
      footer: [
        l10n.reportsTablePeriod,
        for (final g in groups) f.decimal3(g.avgPrice),
      ],
    );
  }
}
