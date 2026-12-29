import 'package:material_ui/material_ui.dart';

import '../../../../domain/formatters.dart';
import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/dimens.dart';
import '../charts/chart_data.dart';
import '../charts/chart_table.dart';
import '../charts/spend_columns_chart.dart';
import '../report_icons.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';
import '../widgets/series_keys.dart';

/// Andamento della spesa (`docs/06-reports.md` §4.2,
/// `docs/07-design-system.md` §11.2, §11.4–§11.5): stacked columns fuel +
/// services per bucket under a "Per mese" / "Per anno" caption and the
/// legend, with a table toggle (session-only, kept in this widget's
/// state).
///
/// Fewer than 2 buckets draw no chart and offer no table: the card shows
/// the note `reportsTrendTooShort`. Empty (no buckets) shows the
/// "Nessuna spesa nel periodo" line.
class SpendTrendSection extends StatefulWidget {
  /// Creates the section for [trend].
  const SpendTrendSection({required this.trend, super.key});

  /// The spend per bucket.
  final ReportSection<SpendTrend> trend;

  @override
  State<SpendTrendSection> createState() => _SpendTrendSectionState();
}

class _SpendTrendSectionState extends State<SpendTrendSection> {
  bool _showTable = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trend = widget.trend;
    final drawable = switch (trend) {
      SectionReady(:final data) =>
        data.points.length >= SpendColumnsChart.minBuckets,
      _ => false,
    };
    return ReportSectionCard(
      icon: ReportIcons.trend,
      title: l10n.reportsTrendTitle,
      actions: [
        if (drawable)
          TableToggleButton(
            showingTable: _showTable,
            onPressed: () => setState(() => _showTable = !_showTable),
          ),
      ],
      child: switch (trend) {
        SectionEmpty() => ReportEmptyLine(l10n.reportsNoSpendingInPeriod),
        SectionInsufficient(:final reason) => InsufficientValue(reason),
        SectionReady() when !drawable => Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: ReportNote(l10n.reportsTrendTooShort),
        ),
        SectionReady(:final data) => _TrendBody(
          trend: data,
          showTable: _showTable,
        ),
      },
    );
  }
}

class _TrendBody extends StatelessWidget {
  const _TrendBody({required this.trend, required this.showTable});

  final SpendTrend trend;
  final bool showTable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final formatters = context.formatters;
    final colors = ChartColors.of(context);
    final points = trend.points;
    final buckets = ChartBucket.listFor(
      [for (final p in points) p.bucket],
      trend.granularity,
      formatters,
    );
    final fuel = [for (final p in points) p.fuel];
    final services = [for (final p in points) p.services];
    final money = formatters.moneyGrouped;

    final Widget body;
    if (showTable) {
      final fuelTotal = fuel.fold<double>(0, (a, b) => a + b);
      final servicesTotal = services.fold<double>(0, (a, b) => a + b);
      body = ChartTable(
        bucketHeader: trend.granularity.tableHeader(l10n),
        columns: [l10n.reportsFuel, l10n.reportsServices, l10n.reportsTotal],
        rows: [
          for (final (i, p) in points.indexed)
            [
              buckets[i].fullLabel,
              money(p.fuel),
              money(p.services),
              money(p.fuel + p.services),
            ],
        ],
        footer: [
          l10n.reportsTotal,
          money(fuelTotal),
          money(servicesTotal),
          money(fuelTotal + servicesTotal),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChartLegend(
            items: [
              ChartLegendItem(
                marker: SeriesSwatch(colors.series1),
                label: l10n.reportsFuel,
              ),
              ChartLegendItem(
                marker: SeriesSwatch(colors.series2),
                label: l10n.reportsServices,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SpendColumnsChart(
            buckets: buckets,
            series: [
              ChartBarSeries(
                name: l10n.reportsFuel,
                color: colors.series1,
                values: fuel,
              ),
              ChartBarSeries(
                name: l10n.reportsServices,
                color: colors.series2,
                values: services,
              ),
            ],
            formatValue: money,
            formatTick: (v) => _tick(formatters, v),
            semanticsLabel: trend.granularity.chartSemanticsLabel(l10n, [
              l10n.reportsFuel,
              l10n.reportsServices,
            ]),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            trend.granularity.caption(l10n),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        body,
      ],
    );
  }

  /// A y-axis tick in whole euro (`€200`, `€1.000`); a fractional step
  /// keeps one decimal.
  static String _tick(Formatters formatters, double value) =>
      value == value.roundToDouble()
      ? '$currencySymbol${formatters.count(value.round())}'
      : '$currencySymbol${formatters.decimal1(value)}';
}
