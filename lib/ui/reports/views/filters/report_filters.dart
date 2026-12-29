import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_period.dart';
import '../../../../domain/models/vehicle.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/widgets/vehicle_filter_chips.dart';
import 'report_period_selector.dart';

/// The Reports filter block (`docs/07-design-system.md` §11.1, §11.3): the
/// [ReportPeriodSelector] then the vehicle chips ("Tutti i veicoli" + one
/// per vehicle, single selection).
///
/// Below 840dp of width the two are stacked: the full-width period button
/// with the 16dp margin, then the chip row (scrolling on compact windows,
/// with the selected chip kept in view; wrapping from 600dp). From 840dp
/// they share one row: the period button (at least 300dp), then the
/// chips, wrapping.
class ReportFilters extends StatelessWidget {
  /// Creates the filters.
  const ReportFilters({
    required this.period,
    required this.bounds,
    required this.today,
    required this.onPeriodChanged,
    required this.vehicles,
    required this.selectedVehicleId,
    required this.onVehicleChanged,
    this.firstRecordDay,
    super.key,
  });

  /// Width from which the filters sit on one row.
  static const double rowBreakpoint = AppBreakpoints.expanded;

  /// The minimum width of the period button in the one-row layout.
  static const double periodMinWidth = 300;

  /// The maximum width of the period button in the one-row layout.
  static const double periodMaxWidth = 420;

  /// The selected period.
  final ReportPeriod period;

  /// The range the period button shows; see
  /// [ReportPeriodSelector.bounds].
  final PeriodBounds? bounds;

  /// The epoch day of the device's local calendar date.
  final int today;

  /// The epoch day of the earliest record; see
  /// [ReportPeriodSelector.firstRecordDay].
  final int? firstRecordDay;

  /// Called with the picked period.
  final ValueChanged<ReportPeriod> onPeriodChanged;

  /// Every vehicle, in display order.
  final List<Vehicle> vehicles;

  /// The selected vehicle id, null for all vehicles.
  final String? selectedVehicleId;

  /// Called with the chosen vehicle id, null for all vehicles.
  final ValueChanged<String?> onVehicleChanged;

  @override
  Widget build(BuildContext context) {
    final selector = ReportPeriodSelector(
      period: period,
      bounds: bounds,
      today: today,
      firstRecordDay: firstRecordDay,
      onChanged: onPeriodChanged,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= rowBreakpoint) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: periodMinWidth,
                    maxWidth: periodMaxWidth,
                  ),
                  child: IntrinsicWidth(child: selector),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: VehicleFilterChips(
                    vehicles: vehicles,
                    selectedVehicleId: selectedVehicleId,
                    onSelected: onVehicleChanged,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: selector,
            ),
            VehicleFilterChips(
              vehicles: vehicles,
              selectedVehicleId: selectedVehicleId,
              onSelected: onVehicleChanged,
            ),
          ],
        );
      },
    );
  }
}
