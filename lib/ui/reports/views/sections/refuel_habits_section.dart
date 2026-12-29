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

/// Rifornimenti (`docs/06-reports.md` §4.7, `docs/07-design-system.md`
/// §11.2): how often and how much fuel is bought.
///
/// One vehicle: a 2×2 grid (refuels, average interval, total quantity,
/// quantity and spend per refuel); a single refuel has no interval, so it
/// shows "–" and the reason. With [allVehicles]: refuel count and average
/// spend, the total quantity per fuel unit, then a row per vehicle.
class RefuelHabitsSection extends StatelessWidget {
  /// Creates the section for [section].
  const RefuelHabitsSection({
    required this.section,
    required this.allVehicles,
    super.key,
  });

  /// The refuel habits report.
  final ReportSection<RefuelHabitsReport> section;

  /// Whether the report covers every vehicle (rows per vehicle) or one.
  final bool allVehicles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReportSectionCard(
      icon: ReportIcons.refuels,
      title: l10n.reportsRefuelsTitle,
      child: switch (section) {
        SectionReady(:final data) when allVehicles => _FleetHabits(data),
        SectionReady(:final data) => _SingleHabits(data.rows.single),
        SectionInsufficient(:final reason) => InsufficientValue(reason),
        SectionEmpty() => ReportEmptyLine(l10n.reportsNoRefuelsInPeriod),
      },
    );
  }
}

class _SingleHabits extends StatelessWidget {
  const _SingleHabits(this.habits);

  final VehicleRefuelHabits habits;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = context.formatters;
    final unit = habits.unit.physicalUnit;
    final interval = habits.avgDaysBetween;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        StatTileGrid(
          tiles: [
            StatTile(
              label: l10n.reportsRefuelsTitle,
              value: KeyFigure(f.count(habits.count)),
            ),
            StatTile(
              label: l10n.reportsAvgInterval,
              value: switch (interval) {
                SectionReady(:final data) => KeyFigure(
                  l10n.reportsDays(f.days(data)),
                ),
                _ => const InsufficientFigure(),
              },
            ),
            StatTile(
              label: l10n.reportsTotalQuantity,
              value: Text(
                f.quantity(habits.liters, unit),
                style: AppTextStyles.figureMedium,
              ),
            ),
            StatTile(
              label: l10n.reportsPerRefuel,
              value: Text(
                f.quantity(habits.avgLitersPerRefuel, unit),
                style: AppTextStyles.figureMedium,
              ),
              caption: f.moneyGrouped(habits.avgSpendPerRefuel),
            ),
          ],
        ),
        if (interval case SectionInsufficient(:final reason)) ...[
          const SizedBox(height: AppSpacing.sm),
          ReportNote(reason.label(l10n)),
        ],
      ],
    );
  }
}

class _FleetHabits extends StatelessWidget {
  const _FleetHabits(this.data);

  final RefuelHabitsReport data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final f = context.formatters;
    final labels = VehicleFilterChips.labelsFor(l10n, [
      for (final r in data.rows) r.vehicle,
    ]);
    final totals = [
      for (final MapEntry(key: unit, value: liters)
          in data.litersByUnit.entries)
        f.quantity(liters, unit.physicalUnit),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        StatTileGrid(
          tiles: [
            StatTile(
              label: l10n.reportsRefuelsTitle,
              value: KeyFigure(f.count(data.count)),
            ),
            StatTile(
              label: l10n.reportsAvgSpend,
              value: KeyFigure(f.moneyGrouped(data.avgSpendPerRefuel)),
            ),
          ],
        ),
        if (totals.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.reportsQuantityInTotal(totals),
            style: AppTextStyles.tabular(theme.textTheme.bodySmall!)
                .copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
        ReportSubheading(l10n.reportsPerVehicle),
        ReportRowList(
          children: [
            for (final row in data.rows)
              ReportRow(
                leading: ColorDot(color: parseVehicleColor(row.vehicle.color)),
                title: labels[row.vehicle.id]!,
                subtitle: Text(
                  [
                    switch (row.avgDaysBetween) {
                      SectionReady(:final data) => l10n.reportsEveryDays(
                        f.days(data),
                      ),
                      SectionInsufficient(:final reason) => reason.label(l10n),
                      SectionEmpty() => InsufficientFigure.dash,
                    },
                    f.quantity(row.avgLitersPerRefuel, row.unit.physicalUnit),
                  ].join(' · '),
                ),
                value: f.count(row.count),
                valueDetail: f.moneyGrouped(row.avgSpendPerRefuel),
              ),
          ],
        ),
      ],
    );
  }
}
