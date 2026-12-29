import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../charts/chart_data.dart';
import '../charts/chart_table.dart';
import '../charts/trend_line_chart.dart';
import '../report_icons.dart';
import '../widgets/consumption_help.dart';
import '../widgets/estimated_chip.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/report_figures.dart';
import '../widgets/report_labels.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';
import '../widgets/series_keys.dart';

/// Consumo (`docs/06-reports.md` §4.5, `docs/07-design-system.md` §11.2,
/// §11.6): real consumption, km per unit first and bigger, units per 100 km
/// smaller and muted, with how it was measured (full-to-full segments, or
/// the "Stimato" chip and the refuel pairs).
///
/// One vehicle (the report's `trend` is set): the km/L line per bucket of
/// [buckets] with the dashed period average, swappable for its table; with
/// fewer than 2 buckets a note replaces the chart. All vehicles (`trend` is
/// null): one row per vehicle, each with its own unit and method, and a
/// note to pick a vehicle for the trend. The header's help button explains
/// the methods.
class ConsumptionSection extends StatelessWidget {
  /// Creates the section for [section], charted over [buckets].
  const ConsumptionSection({
    required this.section,
    required this.buckets,
    super.key,
  });

  /// The consumption report.
  final ReportSection<ConsumptionReport> section;

  /// The report's chart buckets.
  final BucketPlan buckets;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canChart =
        section.dataOrNull?.trend != null &&
        buckets.buckets.length >= minChartBuckets;
    return ChartOrTable(
      builder: (context, showTable, toggle) => ReportSectionCard(
        icon: ReportIcons.consumption,
        title: l10n.reportsConsumptionTitle,
        actions: [if (canChart) toggle, const ConsumptionHelpButton()],
        child: switch (section) {
          SectionReady(:final data) when data.trend == null => _FleetRows(data),
          SectionReady(:final data) => _SingleVehicle(
            report: data,
            buckets: buckets,
            canChart: canChart,
            showTable: showTable,
          ),
          SectionInsufficient(:final reason) => InsufficientValue(reason),
          SectionEmpty() => ReportEmptyLine(l10n.reportsNoRefuelsInPeriod),
        },
      ),
    );
  }
}

/// One vehicle: the figure, how it was measured, then the trend chart or
/// its table (or the too-short note).
class _SingleVehicle extends StatelessWidget {
  const _SingleVehicle({
    required this.report,
    required this.buckets,
    required this.canChart,
    required this.showTable,
  });

  final ConsumptionReport report;
  final BucketPlan buckets;
  final bool canChart;
  final bool showTable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final row = report.rows.single;
    final Consumption c;
    switch (row.consumption) {
      case SectionReady(:final data):
        c = data;
      case SectionInsufficient(:final reason):
        return InsufficientValue(reason);
      case SectionEmpty():
        return ReportEmptyLine(l10n.reportsNoRefuelsInPeriod);
    }
    final f = context.formatters;
    final unit = row.unit.physicalUnit;
    final trend = report.trend!;
    final chartBuckets = ChartBucket.listFor(
      buckets.buckets,
      buckets.granularity,
      f,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        KeyFigureLine(
          figure: KeyFigure(f.kmPerUnit(c.kmPerL, unit)),
          detail: f.unitsPer100Km(c.lPer100km, unit),
        ),
        const SizedBox(height: AppSpacing.xs),
        _MethodLine(consumption: c),
        const SizedBox(height: AppSpacing.sm),
        if (!canChart)
          ReportNote(l10n.reportsTrendTooShort)
        else if (showTable)
          _table(context, c, trend, chartBuckets, unit)
        else
          _chart(context, c, trend, chartBuckets, unit),
      ],
    );
  }

  Widget _chart(
    BuildContext context,
    Consumption c,
    List<double?> trend,
    List<ChartBucket> chartBuckets,
    String unit,
  ) {
    final l10n = context.l10n;
    final f = context.formatters;
    final colors = ChartColors.of(context);
    final granularity = buckets.granularity;
    final name = l10n.reportsConsumptionTitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ChartLegend(
          items: [
            ChartLegendItem(
              marker: SeriesLineKey(colors.series1),
              label: l10n.reportsConsumptionTrendLegend(
                f.kmPerUnitLabel(unit),
                granularity.name,
              ),
            ),
            ChartLegendItem(
              marker: SeriesLineKey(colors.reference, dashed: true),
              label: l10n.reportsPeriodAverage,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TrendLineChart(
          buckets: chartBuckets,
          series: [
            ChartLineSeries(name: name, color: colors.series1, values: trend),
          ],
          referenceValue: c.kmPerL,
          formatValue: (v) => f.kmPerUnit(v, unit),
          formatTick: (v) => chartTick(f, v),
          semanticsLabel: granularity.chartSemanticsLabel(l10n, [name]),
        ),
      ],
    );
  }

  Widget _table(
    BuildContext context,
    Consumption c,
    List<double?> trend,
    List<ChartBucket> chartBuckets,
    String unit,
  ) {
    final l10n = context.l10n;
    final f = context.formatters;
    return ChartTable(
      bucketHeader: buckets.granularity.tableHeader(l10n),
      columns: [f.kmPerUnitLabel(unit), f.unitsPer100KmLabel(unit)],
      rows: [
        for (final (i, b) in chartBuckets.indexed)
          [
            b.fullLabel,
            if (trend[i] case final v?) ...[
              f.decimal2(v),
              f.decimal1(100 / v),
            ] else ...[
              InsufficientFigure.dash,
              InsufficientFigure.dash,
            ],
          ],
      ],
      footer: [
        l10n.reportsTablePeriod,
        f.decimal2(c.kmPerL),
        f.decimal1(c.lPer100km),
      ],
    );
  }
}

/// "Da pieno a pieno · N tratti", or the "Stimato" chip and "N coppie di
/// rifornimenti".
class _MethodLine extends StatelessWidget {
  const _MethodLine({required this.consumption});

  final Consumption consumption;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = Theme.of(context).mutedCaption;
    return switch (consumption.method) {
      ConsumptionMethod.fullToFull => Text(
        l10n.reportsFullToFull(consumption.sampleCount),
        style: style,
      ),
      ConsumptionMethod.naive => Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          EstimatedChip(onPressed: () => showConsumptionHelpDialog(context)),
          Text(
            l10n.reportsEstimatedPairs(consumption.sampleCount),
            style: style,
          ),
        ],
      ),
    };
  }
}

/// All vehicles: one row per vehicle (by name, as the report orders them),
/// then the note to pick a vehicle for the trend.
class _FleetRows extends StatelessWidget {
  const _FleetRows(this.data);

  final ConsumptionReport data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = context.formatters;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ReportRowList(
          children: [
            for (final row in data.rows)
              ReportRow(
                leading: VehicleDot(row.vehicle),
                title: ReportVehicleLabels.of(context, row.vehicle),
                subtitle: row.consumption.rowSubtitle(
                  l10n,
                  (data) => Wrap(
                    spacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: switch (data.method) {
                      ConsumptionMethod.fullToFull => [
                        Text(
                          l10n.reportsDotSeparated(
                            f.unitsPer100Km(
                              data.lPer100km,
                              row.unit.physicalUnit,
                            ),
                            l10n.reportsStretches(data.sampleCount),
                          ),
                        ),
                      ],
                      ConsumptionMethod.naive => [
                        Text(
                          f.unitsPer100Km(
                            data.lPer100km,
                            row.unit.physicalUnit,
                          ),
                        ),
                        EstimatedChip(
                          onPressed: () => showConsumptionHelpDialog(context),
                        ),
                        Text(l10n.reportsEstimatedPairs(data.sampleCount)),
                      ],
                    },
                  ),
                ),
                value: row.consumption.valueOrDash(
                  (data) => f.kmPerUnit(data.kmPerL, row.unit.physicalUnit),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ReportNote(
          l10n.reportsSelectVehicleForTrend,
          icon: ReportIcons.lineChart,
        ),
      ],
    );
  }
}
