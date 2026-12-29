import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/fuel_type.dart';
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
class FuelPriceSection extends StatefulWidget {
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

  /// The series colour of [type] in [colors].
  static Color colorOf(FuelType type, ChartColors colors) => switch (type) {
    FuelType.petrol => colors.series1,
    FuelType.diesel => colors.series2,
  };

  @override
  State<FuelPriceSection> createState() => _FuelPriceSectionState();
}

class _FuelPriceSectionState extends State<FuelPriceSection> {
  bool _showTable = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groups = widget.section.dataOrNull;
    final canChart =
        groups != null &&
        groups.isNotEmpty &&
        widget.buckets.buckets.length >= TrendLineChart.minBuckets;
    return ReportSectionCard(
      icon: ReportIcons.fuelPrice,
      title: l10n.reportsFuelPriceTitle,
      actions: [
        if (canChart)
          TableToggleButton(
            showingTable: _showTable,
            onPressed: () => setState(() => _showTable = !_showTable),
          ),
      ],
      child: switch (widget.section) {
        SectionReady(:final data) when data.isNotEmpty => _ready(
          context,
          data,
          canChart,
        ),
        SectionInsufficient(:final reason) => InsufficientValue(reason),
        _ => ReportEmptyLine(l10n.reportsNoRefuelsInPeriod),
      },
    );
  }

  Widget _ready(
    BuildContext context,
    List<FuelPriceGroup> groups,
    bool canChart,
  ) {
    final l10n = context.l10n;
    final f = context.formatters;
    final colors = ChartColors.of(context);
    final multi = groups.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ReportRowList(
          children: [
            for (final g in groups)
              ReportRow(
                leading: multi
                    ? SeriesLineKey(
                        FuelPriceSection.colorOf(g.fuelType, colors),
                      )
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
        else if (_showTable)
          _table(context, groups)
        else
          _chart(context, groups, colors),
      ],
    );
  }

  String _name(AppLocalizations l10n, FuelPriceGroup g) =>
      fuelTypeLabel(l10n, g.fuelType);

  Widget _chart(
    BuildContext context,
    List<FuelPriceGroup> groups,
    ChartColors colors,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final f = context.formatters;
    final plan = widget.buckets;
    final series = [
      for (final g in groups)
        ChartLineSeries(
          name: _name(l10n, g),
          color: FuelPriceSection.colorOf(g.fuelType, colors),
          values: g.trend,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.reportsAvgPricePerLitreTrend(plan.granularity.name),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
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
          buckets: ChartBucket.listFor(plan.buckets, plan.granularity, f),
          series: series,
          // One unit exists today (FuelUnit.liters); each group carries its own.
          formatValue: (v) =>
              f.pricePerUnit(v, groups.first.fuelUnit.physicalUnit),
          formatTick: f.money,
          semanticsLabel: plan.granularity.chartSemanticsLabel(l10n, [
            for (final s in series) s.name,
          ]),
        ),
      ],
    );
  }

  Widget _table(BuildContext context, List<FuelPriceGroup> groups) {
    final l10n = context.l10n;
    final f = context.formatters;
    final plan = widget.buckets;
    final buckets = ChartBucket.listFor(plan.buckets, plan.granularity, f);
    return ChartTable(
      bucketHeader: plan.granularity.tableHeader(l10n),
      columns: [
        for (final g in groups)
          l10n.reportsNameWithUnit(
            _name(l10n, g),
            f.pricePerUnitLabel(g.fuelUnit.physicalUnit),
          ),
      ],
      rows: [
        for (final (i, b) in buckets.indexed)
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
