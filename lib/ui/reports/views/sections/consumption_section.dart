import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/vehicle_colors.dart';
import '../../../core/widgets/color_dot.dart';
import '../../../core/widgets/vehicle_filter_chips.dart';
import '../charts/chart_data.dart';
import '../charts/chart_table.dart';
import '../charts/trend_line_chart.dart';
import '../report_icons.dart';
import '../widgets/consumption_help.dart';
import '../widgets/estimated_chip.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/report_figures.dart';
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
class ConsumptionSection extends StatefulWidget {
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
  State<ConsumptionSection> createState() => _ConsumptionSectionState();
}

class _ConsumptionSectionState extends State<ConsumptionSection> {
  bool _showTable = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = widget.section.dataOrNull;
    final single = data != null && data.trend != null;
    final canChart =
        single && widget.buckets.buckets.length >= TrendLineChart.minBuckets;
    return ReportSectionCard(
      icon: ReportIcons.consumption,
      title: l10n.reportsConsumptionTitle,
      actions: [
        if (canChart)
          TableToggleButton(
            showingTable: _showTable,
            onPressed: () => setState(() => _showTable = !_showTable),
          ),
        const ConsumptionHelpButton(),
      ],
      child: switch (widget.section) {
        SectionReady(:final data) when data.trend == null => _FleetRows(data),
        SectionReady(:final data) => _single(context, data, canChart),
        SectionInsufficient(:final reason) => InsufficientValue(reason),
        SectionEmpty() => ReportEmptyLine(l10n.reportsNoRefuelsInPeriod),
      },
    );
  }

  Widget _single(BuildContext context, ConsumptionReport data, bool canChart) {
    final row = data.rows.single;
    final consumption = row.consumption;
    if (consumption is! SectionReady<Consumption>) {
      return switch (consumption) {
        SectionInsufficient(:final reason) => InsufficientValue(reason),
        _ => ReportEmptyLine(context.l10n.reportsNoRefuelsInPeriod),
      };
    }
    final c = consumption.data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ConsumptionFigure(consumption: c, unit: row.unit.physicalUnit),
        const SizedBox(height: AppSpacing.xs),
        _MethodLine(consumption: c),
        const SizedBox(height: AppSpacing.sm),
        if (!canChart)
          ReportNote(context.l10n.reportsTrendTooShort)
        else if (_showTable)
          _table(context, c, data.trend!)
        else
          _chart(context, c, data.trend!, row.unit.physicalUnit),
      ],
    );
  }

  Widget _chart(
    BuildContext context,
    Consumption c,
    List<double?> trend,
    String unit,
  ) {
    final l10n = context.l10n;
    final f = context.formatters;
    final colors = ChartColors.of(context);
    final plan = widget.buckets;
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
                plan.granularity.name,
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
          buckets: ChartBucket.listFor(plan.buckets, plan.granularity, f),
          series: [
            ChartLineSeries(name: name, color: colors.series1, values: trend),
          ],
          referenceValue: c.kmPerL,
          formatValue: (v) => f.kmPerUnit(v, unit),
          formatTick: (v) =>
              v == v.roundToDouble() ? f.count(v.round()) : f.decimal1(v),
          semanticsLabel: plan.granularity.chartSemanticsLabel(l10n, [name]),
        ),
      ],
    );
  }

  Widget _table(BuildContext context, Consumption c, List<double?> trend) {
    final l10n = context.l10n;
    final f = context.formatters;
    final plan = widget.buckets;
    final unit = widget.section.dataOrNull!.rows.single.unit.physicalUnit;
    final buckets = ChartBucket.listFor(plan.buckets, plan.granularity, f);
    return ChartTable(
      bucketHeader: plan.granularity.tableHeader(l10n),
      columns: [f.kmPerUnitLabel(unit), f.unitsPer100KmLabel(unit)],
      rows: [
        for (final (i, b) in buckets.indexed)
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

/// km/L as the key figure, then L/100 km smaller and muted (D-R7).
class _ConsumptionFigure extends StatelessWidget {
  const _ConsumptionFigure({required this.consumption, required this.unit});

  final Consumption consumption;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final f = context.formatters;
    // A Wrap, so L/100 km moves under km/L when the line is too narrow;
    // the padding lines the smaller text up with the figure's baseline.
    return Wrap(
      spacing: AppSpacing.md,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        KeyFigure(f.kmPerUnit(consumption.kmPerL, unit)),
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Text(
            f.unitsPer100Km(consumption.lPer100km, unit),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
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
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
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
    final labels = VehicleFilterChips.labelsFor(l10n, [
      for (final r in data.rows) r.vehicle,
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ReportRowList(
          children: [
            for (final row in data.rows)
              ReportRow(
                leading: ColorDot(color: parseVehicleColor(row.vehicle.color)),
                title: labels[row.vehicle.id]!,
                subtitle: switch (row.consumption) {
                  SectionReady(:final data) => Wrap(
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
                  SectionInsufficient(:final reason) => Text(
                    reason.label(l10n),
                  ),
                  SectionEmpty() => null,
                },
                value: switch (row.consumption) {
                  SectionReady(:final data) => f.kmPerUnit(
                    data.kmPerL,
                    row.unit.physicalUnit,
                  ),
                  _ => InsufficientFigure.dash,
                },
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
