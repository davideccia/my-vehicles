/// Where service money goes and when each service was last done
/// (`docs/06-reports.md` §4.8, §4.9).
library;

import '../epoch_day.dart';
import '../models/report_results.dart';
import '../models/report_section.dart';
import 'ordering.dart';
import 'report_scope.dart';

/// Service spend in the period per service type, summed across vehicles,
/// by total desc then label (an unknown type sorts as an empty label).
/// Empty when there is no service in the period.
ReportSection<List<ServiceTypeSpend>> serviceTypesSection(ReportScope scope) {
  final services = scope.servicesInPeriod;
  if (services.isEmpty) return const SectionEmpty();
  final totals = <String, double>{};
  final counts = <String, int>{};
  var all = 0.0;
  for (final s in services) {
    final id = s.vehicleServiceTypeId;
    totals[id] = (totals[id] ?? 0) + s.amount;
    counts[id] = (counts[id] ?? 0) + 1;
    all += s.amount;
  }
  final rows = [
    for (final MapEntry(:key, :value) in totals.entries)
      ServiceTypeSpend(
        typeId: key,
        type: scope.serviceType(key),
        total: value,
        count: counts[key]!,
        share: all == 0 ? 0 : value / all,
      ),
  ];
  rows.sort((a, b) {
    final byTotal = b.total.compareTo(a.total);
    if (byTotal != 0) return byTotal;
    final byLabel = (a.type?.label ?? '').compareTo(b.type?.label ?? '');
    return byLabel != 0 ? byLabel : a.typeId.compareTo(b.typeId);
  });
  return SectionReady(rows);
}

/// The latest service per (vehicle, type), period ignored, by date desc;
/// with all vehicles grouped by vehicle name first. Empty when the scope
/// has no service.
ReportSection<List<LastServiceRow>> lastServicesSection(ReportScope scope) {
  final latest = scope.latestServiceByType.values;
  if (latest.isEmpty) return const SectionEmpty();
  final vehicleOrder = {for (final (i, v) in scope.vehicles.indexed) v.id: i};
  final sorted = latest.toList()
    ..sort((a, b) {
      final byVehicle = vehicleOrder[a.vehicleId]!.compareTo(
        vehicleOrder[b.vehicleId]!,
      );
      return byVehicle != 0 ? byVehicle : compareServices(b, a);
    });
  return SectionReady([
    for (final s in sorted)
      LastServiceRow(
        vehicle: scope.vehicle(s.vehicleId),
        service: s,
        type: scope.serviceType(s.vehicleServiceTypeId),
        daysSince: _nonNegative(scope.today - toEpochDay(s.date)),
        kmSince: switch (s.odometer) {
          final odometer?
              when scope.odometers.currentOdometerFor(s.vehicleId) >=
                  odometer =>
            scope.odometers.currentOdometerFor(s.vehicleId) - odometer,
          _ => null,
        },
      ),
  ]);
}

int _nonNegative(int value) => value < 0 ? 0 : value;
