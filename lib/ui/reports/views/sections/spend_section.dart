import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_results.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../../../core/vehicle_colors.dart';
import '../../../core/widgets/color_dot.dart';
import '../../../core/widgets/vehicle_filter_chips.dart';
import '../report_icons.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/meter_bars.dart';
import '../widgets/report_figures.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';
import '../widgets/series_keys.dart';

/// Spesa (`docs/06-reports.md` §4.1, `docs/07-design-system.md` §11.2):
/// the period total as the screen's hero figure, a thin segmented bar fuel
/// vs services, two legend rows (swatch · name · count · amount · share)
/// and, with all vehicles, "Per veicolo" meter rows stacked fuel +
/// services on one shared scale.
///
/// Never empty: no records shows `€0,00`, "0 rifornimenti" and shares
/// "–" (D-R11).
class SpendSection extends StatelessWidget {
  /// Creates the section for [spend].
  const SpendSection({required this.spend, super.key});

  /// The period's spend.
  final SpendReport spend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final formatters = context.formatters;
    final colors = ChartColors.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final total = spend.total;
    String share(double part) =>
        total > 0 ? formatters.percent(part / total) : InsufficientFigure.dash;

    return ReportSectionCard(
      icon: ReportIcons.spend,
      title: l10n.reportsSpendTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.reportsSpendTotal,
            style: theme.textTheme.labelLarge?.copyWith(color: muted),
          ),
          HeroFigure(formatters.moneyGrouped(total)),
          if (total > 0)
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.md,
                bottom: AppSpacing.xs,
              ),
              child: SegmentedBar(
                segments: [
                  MeterSegment(value: spend.fuel, color: colors.series1),
                  MeterSegment(value: spend.services, color: colors.series2),
                ],
                semanticsLabel: l10n.reportsSpendBarSemantics(
                  formatters.moneyGrouped(spend.fuel),
                  share(spend.fuel),
                  formatters.moneyGrouped(spend.services),
                  share(spend.services),
                ),
              ),
            ),
          ReportRowList(
            children: [
              ReportRow(
                leading: SeriesSwatch(colors.series1),
                title: l10n.reportsFuel,
                subtitle: Text(l10n.reportsRefuelCount(spend.refuelCount)),
                value: formatters.moneyGrouped(spend.fuel),
                valueDetail: share(spend.fuel),
                valueStyle: AppTextStyles.figureMedium,
              ),
              ReportRow(
                leading: SeriesSwatch(colors.series2),
                title: l10n.reportsServices,
                subtitle: Text(l10n.reportsServiceCount(spend.serviceCount)),
                value: formatters.moneyGrouped(spend.services),
                valueDetail: share(spend.services),
                valueStyle: AppTextStyles.figureMedium,
              ),
            ],
          ),
          if (spend.rows.isNotEmpty) ...[
            ReportSubheading(l10n.reportsPerVehicle),
            _VehicleRows(rows: spend.rows, total: total, colors: colors),
          ],
        ],
      ),
    );
  }
}

/// One meter row per vehicle, its bar fuel + services on a scale shared by
/// every row (the largest total fills the width).
class _VehicleRows extends StatelessWidget {
  const _VehicleRows({
    required this.rows,
    required this.total,
    required this.colors,
  });

  final List<VehicleSpend> rows;

  /// The period total, for each vehicle's share.
  final double total;
  final ChartColors colors;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formatters = context.formatters;
    final labels = VehicleFilterChips.labelsFor(l10n, [
      for (final row in rows) row.vehicle,
    ]);
    final scaleMax = rows.map((r) => r.total).fold<double>(0, math.max);
    return ReportRowList(
      children: [
        for (final row in rows)
          Builder(
            builder: (context) {
              final name = labels[row.vehicle.id]!;
              final amounts = l10n.reportsFuelAndServicesAmounts(
                formatters.moneyGrouped(row.fuel),
                formatters.moneyGrouped(row.services),
              );
              return MeterRow(
                leading: ColorDot(color: parseVehicleColor(row.vehicle.color)),
                label: name,
                value: formatters.moneyGrouped(row.total),
                segments: [
                  MeterSegment(value: row.fuel, color: colors.series1),
                  MeterSegment(value: row.services, color: colors.series2),
                ],
                scaleMax: scaleMax,
                caption: amounts,
                semanticsLabel: l10n.reportsVehicleSpendSemantics(
                  name,
                  formatters.moneyGrouped(row.total),
                  total > 0
                      ? formatters.percent(row.total / total)
                      : InsufficientFigure.dash,
                  formatters.moneyGrouped(row.fuel),
                  formatters.moneyGrouped(row.services),
                ),
              );
            },
          ),
      ],
    );
  }
}
