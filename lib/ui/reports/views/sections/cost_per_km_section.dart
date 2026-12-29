import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../../../core/vehicle_colors.dart';
import '../../../core/widgets/color_dot.dart';
import '../../../core/widgets/vehicle_filter_chips.dart';
import '../report_icons.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/report_figures.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';

/// Costo per km (`docs/06-reports.md` §4.4, `docs/07-design-system.md`
/// §11.2): two stat tiles, "Solo carburante" and "Carburante +
/// manutenzioni" (`€0,112/km`).
///
/// A single vehicle ([allVehicles] false) adds the basis line "Su 11.237
/// km percorsi nel periodo". All vehicles add the excluded-vehicles
/// footnote (when any) and "Per veicolo" rows in the domain's order
/// (running €/km desc, undefined last): an undefined row shows its reason
/// as subtitle and "–" as value, and the tiles show "–" when no vehicle has
/// usable km. Insufficient (a single vehicle) shows "–" in both tiles and
/// the reason line under them (§11.6).
class CostPerKmSection extends StatelessWidget {
  /// Creates the section for [costPerKm].
  const CostPerKmSection({
    required this.costPerKm,
    required this.allVehicles,
    super.key,
  });

  /// The cost per km of the period.
  final ReportSection<CostPerKmReport> costPerKm;

  /// Whether the report covers all vehicles (the fleet view).
  final bool allVehicles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReportSectionCard(
      icon: ReportIcons.costPerKm,
      title: l10n.reportsCostPerKmTitle,
      child: switch (costPerKm) {
        SectionEmpty() => ReportEmptyLine(l10n.reportsNoSpendingInPeriod),
        SectionInsufficient(:final reason) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Tiles(value: null),
            const SizedBox(height: AppSpacing.sm),
            ReportNote(reason.label(l10n)),
          ],
        ),
        SectionReady(:final data) => _ReadyBody(
          report: data,
          allVehicles: allVehicles,
        ),
      },
    );
  }
}

/// The two tiles; [value] null shows "–" in both.
class _Tiles extends StatelessWidget {
  const _Tiles({required this.value});

  final CostPerKm? value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formatters = context.formatters;
    Widget figure(double Function(CostPerKm) pick) => switch (value) {
      final value? => KeyFigure(formatters.costPerKm(pick(value))),
      null => const InsufficientFigure(),
    };
    return StatTileGrid(
      tiles: [
        StatTile(
          label: l10n.reportsFuelOnly,
          value: figure((v) => v.fuelPerKm),
        ),
        StatTile(
          label: l10n.reportsFuelAndServices,
          value: figure((v) => v.runningPerKm),
        ),
      ],
    );
  }
}

class _ReadyBody extends StatelessWidget {
  const _ReadyBody({required this.report, required this.allVehicles});

  final CostPerKmReport report;
  final bool allVehicles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final formatters = context.formatters;
    final caption = AppTextStyles.tabular(theme.textTheme.bodySmall!)
        .copyWith(color: theme.colorScheme.onSurfaceVariant);
    final labels = VehicleFilterChips.labelsFor(l10n, [
      for (final row in report.rows) row.vehicle,
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Tiles(value: report.fleet),
        if (!allVehicles)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              l10n.reportsCostPerKmBasis(formatters.km(report.fleet!.km)),
              style: caption,
            ),
          )
        else ...[
          if (report.excludedVehicleCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: ReportNote(
                l10n.reportsExcludedVehicles(report.excludedVehicleCount),
              ),
            ),
          ReportSubheading(l10n.reportsPerVehicle),
          ReportRowList(
            children: [
              for (final row in report.rows)
                ReportRow(
                  leading: ColorDot(
                    color: parseVehicleColor(row.vehicle.color),
                  ),
                  title: labels[row.vehicle.id]!,
                  subtitle: switch (row.value) {
                    SectionReady(:final data) => Text(
                      l10n.reportsFuelOnlyValue(
                        formatters.costPerKm(data.fuelPerKm),
                      ),
                    ),
                    SectionInsufficient(:final reason) => Text(
                      reason.label(l10n),
                    ),
                    SectionEmpty() => null,
                  },
                  value: switch (row.value) {
                    SectionReady(:final data) => formatters.costPerKm(
                      data.runningPerKm,
                    ),
                    _ => InsufficientFigure.dash,
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}
