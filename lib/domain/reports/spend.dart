/// Spend totals and spend over time (`docs/06-reports.md` §4.1, §4.2).
library;

import '../epoch_day.dart';
import '../models/report_results.dart';
import '../models/report_section.dart';
import 'ordering.dart';
import 'report_scope.dart';

/// Fuel and service spend in the period (§4.1); €0 when there are no
/// records.
SpendReport spendReport(ReportScope scope) {
  final byVehicle = <String, _Tally>{};
  var fuel = 0.0;
  var services = 0.0;
  for (final r in scope.refuelsInPeriod) {
    fuel += r.totalPrice;
    final tally = byVehicle[r.vehicleId] ??= _Tally();
    tally.fuel += r.totalPrice;
    tally.refuels++;
  }
  for (final s in scope.servicesInPeriod) {
    services += s.amount;
    final tally = byVehicle[s.vehicleId] ??= _Tally();
    tally.services += s.amount;
    tally.serviceCount++;
  }
  final rows = !scope.allVehicles
      ? <VehicleSpend>[]
      : [
          for (final MapEntry(:key, :value) in byVehicle.entries)
            VehicleSpend(
              vehicle: scope.vehicle(key),
              fuel: value.fuel,
              services: value.services,
              refuelCount: value.refuels,
              serviceCount: value.serviceCount,
            ),
        ];
  rows.sort((a, b) {
    final byTotal = b.total.compareTo(a.total);
    return byTotal != 0 ? byTotal : compareVehicleNames(a.vehicle, b.vehicle);
  });
  return SpendReport(
    fuel: fuel,
    services: services,
    refuelCount: scope.refuelsInPeriod.length,
    serviceCount: scope.servicesInPeriod.length,
    rows: rows,
  );
}

/// Spend per chart bucket (§4.2); empty when there are no buckets.
ReportSection<SpendTrend> spendTrend(ReportScope scope) {
  final plan = scope.buckets;
  if (plan.buckets.isEmpty) return const SectionEmpty();
  final n = plan.buckets.length;
  final fuel = List<double>.filled(n, 0);
  final services = List<double>.filled(n, 0);
  final byVehicle = <String, List<_Amounts>>{};
  List<_Amounts> vehicleSeries(String id) =>
      byVehicle[id] ??= List.generate(n, (_) => _Amounts());
  for (final r in scope.refuelsInPeriod) {
    final i = plan.indexOf(toEpochDay(r.date));
    if (i == null) continue;
    fuel[i] += r.totalPrice;
    if (scope.allVehicles) vehicleSeries(r.vehicleId)[i].fuel += r.totalPrice;
  }
  for (final s in scope.servicesInPeriod) {
    final i = plan.indexOf(toEpochDay(s.date));
    if (i == null) continue;
    services[i] += s.amount;
    if (scope.allVehicles) vehicleSeries(s.vehicleId)[i].services += s.amount;
  }
  return SectionReady(
    SpendTrend(
      granularity: plan.granularity,
      points: [
        for (var i = 0; i < n; i++)
          SpendTrendPoint(
            bucket: plan.buckets[i],
            fuel: fuel[i],
            services: services[i],
            byVehicle: !scope.allVehicles
                ? null
                : {
                    for (final MapEntry(:key, :value) in byVehicle.entries)
                      key: SpendAmounts(
                        fuel: value[i].fuel,
                        services: value[i].services,
                      ),
                  },
          ),
      ],
    ),
  );
}

class _Tally {
  double fuel = 0;
  double services = 0;
  int refuels = 0;
  int serviceCount = 0;
}

class _Amounts {
  double fuel = 0;
  double services = 0;
}
