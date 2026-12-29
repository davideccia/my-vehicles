import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/typography.dart';
import '../../../core/vehicle_colors.dart';
import '../report_icons.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/report_figures.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';

/// Spese più alte (`docs/06-reports.md` §4.10, `docs/07-design-system.md`
/// §11.2–§11.3): the most expensive refuel, the highest price per litre
/// and the most expensive service, each with its date, vehicle and place
/// (the service with its type). A missing record shows "–" and "Nessun
/// record nel periodo".
///
/// Three rows; when the card spans the full width of the expanded layout
/// ([wide]) the three records are tiles in a row. Empty shows "Nessuna
/// spesa nel periodo".
class BiggestExpensesSection extends StatelessWidget {
  /// Creates the section for [expenses].
  const BiggestExpensesSection({
    required this.expenses,
    this.wide = false,
    super.key,
  });

  /// The period's biggest expenses.
  final ReportSection<BiggestExpenses> expenses;

  /// Whether the card is full width: tiles in a row instead of rows.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReportSectionCard(
      icon: ReportIcons.biggest,
      title: l10n.reportsBiggestTitle,
      child: switch (expenses) {
        SectionEmpty() => ReportEmptyLine(l10n.reportsNoSpendingInPeriod),
        SectionInsufficient(:final reason) => InsufficientValue(reason),
        SectionReady(:final data) => _Records(expenses: data, wide: wide),
      },
    );
  }
}

/// One record to show: its label, and its value and detail line (null
/// when there is no record).
typedef _Record = ({String label, String? value, String? detail});

class _Records extends StatelessWidget {
  const _Records({required this.expenses, required this.wide});

  final BiggestExpenses expenses;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formatters = context.formatters;
    String name(RefuelExpense e) =>
        vehicleLabel(l10n, e.vehicle, withPlate: false);
    String refuelDetail(RefuelExpense e) => [
      formatters.date(e.refuel.date),
      name(e),
      if (e.refuel.place?.trim() case final place? when place.isNotEmpty) place,
    ].join(' · ');

    final byTotal = expenses.topRefuelByTotal;
    final byUnit = expenses.topRefuelByUnitPrice;
    final service = expenses.topService;
    final records = <_Record>[
      (
        label: l10n.reportsTopRefuel,
        value: byTotal == null
            ? null
            : formatters.moneyGrouped(byTotal.refuel.totalPrice),
        detail: byTotal == null ? null : refuelDetail(byTotal),
      ),
      (
        label: l10n.reportsTopUnitPrice,
        value: byUnit == null
            ? null
            : formatters.pricePerUnit(
                byUnit.refuel.unitPrice,
                byUnit.vehicle.fuelUnit.physicalUnit,
              ),
        detail: byUnit == null ? null : refuelDetail(byUnit),
      ),
      (
        label: l10n.reportsTopService,
        value: service == null
            ? null
            : formatters.moneyGrouped(service.service.amount),
        detail: service == null
            ? null
            : [
                service.type?.label ?? l10n.reportsUnknownType,
                formatters.date(service.service.date),
                vehicleLabel(l10n, service.vehicle, withPlate: false),
                if (service.service.place?.trim() case final place?
                    when place.isNotEmpty)
                  place,
              ].join(' · '),
      ),
    ];

    if (wide) {
      return StatTileGrid(
        columns: 3,
        tiles: [
          for (final r in records)
            StatTile(
              label: r.label,
              value: r.value == null
                  ? InsufficientFigure(style: AppTextStyles.figureMedium)
                  : Text(r.value!, style: AppTextStyles.figureMedium),
              caption: r.detail ?? l10n.reportsNoRecordInPeriod,
            ),
        ],
      );
    }
    return ReportRowList(
      children: [
        for (final r in records)
          ReportRow(
            title: r.label,
            subtitle: Text(r.detail ?? l10n.reportsNoRecordInPeriod),
            value: r.value ?? InsufficientFigure.dash,
            valueStyle: AppTextStyles.figureMedium,
          ),
      ],
    );
  }
}
