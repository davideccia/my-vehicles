/// The biggest single expenses (`docs/06-reports.md` §4.10).
library;

import '../models/report_results.dart';
import '../models/report_section.dart';
import '../models/vehicle_refuel.dart';
import 'ordering.dart';
import 'report_scope.dart';

/// The refuel with the highest total, the refuel with the highest unit
/// price and the service with the highest amount in the period; ties go to
/// the later date, then the higher id. Empty when all three are null.
ReportSection<BiggestExpenses> biggestExpensesSection(ReportScope scope) {
  final refuels = scope.refuelsInPeriod;
  final services = scope.servicesInPeriod;
  if (refuels.isEmpty && services.isEmpty) return const SectionEmpty();
  T? top<T>(
    List<T> items,
    double Function(T) value,
    int Function(T, T) tieBreak,
  ) {
    T? best;
    for (final item in items) {
      if (best == null) {
        best = item;
        continue;
      }
      final c = value(item).compareTo(value(best));
      if (c > 0 || (c == 0 && tieBreak(item, best) > 0)) best = item;
    }
    return best;
  }

  int refuelTie(VehicleRefuel a, VehicleRefuel b) =>
      compareTieBreak(a.date, a.id, b.date, b.id);
  RefuelExpense? refuelExpense(VehicleRefuel? r) => r == null
      ? null
      : RefuelExpense(refuel: r, vehicle: scope.vehicle(r.vehicleId));
  final service = top(
    services,
    (s) => s.amount,
    (a, b) => compareTieBreak(a.date, a.id, b.date, b.id),
  );
  return SectionReady(
    BiggestExpenses(
      topRefuelByTotal: refuelExpense(
        top(refuels, (r) => r.totalPrice, refuelTie),
      ),
      topRefuelByUnitPrice: refuelExpense(
        top(refuels, (r) => r.unitPrice, refuelTie),
      ),
      topService: service == null
          ? null
          : ServiceExpense(
              service: service,
              vehicle: scope.vehicle(service.vehicleId),
              type: scope.serviceType(service.vehicleServiceTypeId),
            ),
    ),
  );
}
