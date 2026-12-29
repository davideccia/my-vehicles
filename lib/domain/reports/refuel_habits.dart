/// Refuel habits (`docs/06-reports.md` §4.7).
library;

import '../epoch_day.dart';
import '../models/fuel_unit.dart';
import '../models/report_results.dart';
import '../models/report_section.dart';
import '../models/vehicle_refuel.dart';
import 'ordering.dart';
import 'report_scope.dart';

/// Per-vehicle refuel habits in the period (count desc, then name) and the
/// fleet count, average spend and quantity per [FuelUnit]. Empty when there
/// is no refuel in the period.
ReportSection<RefuelHabitsReport> refuelHabitsSection(ReportScope scope) {
  final refuels = scope.refuelsInPeriod;
  if (refuels.isEmpty) return const SectionEmpty();
  final byVehicle = <String, List<VehicleRefuel>>{};
  final litersByUnit = <FuelUnit, double>{};
  var totalPrice = 0.0;
  for (final r in refuels) {
    (byVehicle[r.vehicleId] ??= []).add(r);
    final unit = scope.vehicle(r.vehicleId).fuelUnit;
    litersByUnit[unit] = (litersByUnit[unit] ?? 0) + r.liters;
    totalPrice += r.totalPrice;
  }
  final rows =
      [
        for (final MapEntry(:key, :value) in byVehicle.entries)
          _habits(scope, key, value),
      ]..sort((a, b) {
        final byCount = b.count.compareTo(a.count);
        return byCount != 0
            ? byCount
            : compareVehicleNames(a.vehicle, b.vehicle);
      });
  return SectionReady(
    RefuelHabitsReport(
      rows: rows,
      count: refuels.length,
      totalPrice: totalPrice,
      litersByUnit: litersByUnit,
    ),
  );
}

/// [refuels] are chronological (the scope's order).
VehicleRefuelHabits _habits(
  ReportScope scope,
  String vehicleId,
  List<VehicleRefuel> refuels,
) {
  final count = refuels.length;
  final span = toEpochDay(refuels.last.date) - toEpochDay(refuels.first.date);
  return VehicleRefuelHabits(
    vehicle: scope.vehicle(vehicleId),
    count: count,
    liters: refuels.fold(0, (sum, r) => sum + r.liters),
    totalPrice: refuels.fold(0, (sum, r) => sum + r.totalPrice),
    avgDaysBetween: count < 2
        ? const SectionInsufficient(InsufficientReason.oneRefuel)
        : SectionReady(span / (count - 1)),
  );
}
