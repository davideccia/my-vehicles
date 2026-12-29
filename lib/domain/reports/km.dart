/// Km driven and cost per km (`docs/06-reports.md` §4.3, §4.4).
library;

import '../models/report_results.dart';
import '../models/report_section.dart';
import '../models/vehicle.dart';
import 'odometer_readings.dart';
import 'ordering.dart';
import 'report_scope.dart';

/// The km of every vehicle in scope, by vehicle id (§3.3), in
/// `scope.vehicles` order.
Map<String, ReportSection<KmDriven>> kmByVehicle(ReportScope scope) => {
  for (final v in scope.vehicles)
    v.id: kmDriven(
      odometerReadings(v, scope.refuelsOf(v.id), scope.servicesOf(v.id)),
      scope.bounds,
    ),
};

/// Km driven (§4.3), from [kms] as [kmByVehicle] returns them.
///
/// A single vehicle with undefined km, or all vehicles when none has
/// defined km, is Insufficient with the (most common) reason; no vehicle in
/// scope is Empty.
ReportSection<KmReport> kmSection(
  ReportScope scope,
  Map<String, ReportSection<KmDriven>> kms,
) {
  if (scope.vehicles.isEmpty) return const SectionEmpty();
  final rows = [
    for (final v in scope.vehicles) VehicleKmRow(vehicle: v, km: kms[v.id]!),
  ];
  final defined = [
    for (final r in rows)
      if (r.km case SectionReady(:final data)) data,
  ];
  if (defined.isEmpty) {
    return SectionInsufficient(_dominantReason(rows.map((r) => r.km)));
  }
  rows.sort(
    (a, b) => _byValueDesc(
      a.vehicle,
      a.km.dataOrNull?.km,
      b.vehicle,
      b.km.dataOrNull?.km,
    ),
  );
  final perMonth = [
    for (final km in defined)
      if (km.kmPerMonth != null) km.kmPerMonth!,
  ];
  return SectionReady(
    KmReport(
      rows: rows,
      fleetKm: defined.fold(0, (sum, km) => sum + km.km),
      fleetKmPerMonth: perMonth.isEmpty
          ? null
          : perMonth.fold<double>(0, (sum, v) => sum + v),
    ),
  );
}

/// Cost per km (§4.4), from [kms] as [kmByVehicle] returns them.
///
/// The fleet value adds up only vehicles with km > 0. A single vehicle
/// without usable km, or all vehicles when none has, is Insufficient; no
/// vehicle in scope is Empty.
ReportSection<CostPerKmReport> costPerKmSection(
  ReportScope scope,
  Map<String, ReportSection<KmDriven>> kms,
) {
  if (scope.vehicles.isEmpty) return const SectionEmpty();
  final fuel = <String, double>{};
  final services = <String, double>{};
  for (final r in scope.refuelsInPeriod) {
    fuel[r.vehicleId] = (fuel[r.vehicleId] ?? 0) + r.totalPrice;
  }
  for (final s in scope.servicesInPeriod) {
    services[s.vehicleId] = (services[s.vehicleId] ?? 0) + s.amount;
  }
  var excluded = 0;
  var fleetKm = 0;
  var fleetFuel = 0.0;
  var fleetServices = 0.0;
  final rows = <VehicleCostPerKmRow>[];
  for (final v in scope.vehicles) {
    final ReportSection<CostPerKm> value = switch (kms[v.id]!) {
      SectionReady(:final data) when data.km > 0 => SectionReady(
        CostPerKm(
          km: data.km,
          fuel: fuel[v.id] ?? 0,
          services: services[v.id] ?? 0,
        ),
      ),
      SectionReady() => const SectionInsufficient(InsufficientReason.zeroKm),
      SectionInsufficient(:final reason) => SectionInsufficient(reason),
      SectionEmpty() => const SectionEmpty(),
    };
    if (value case SectionReady(:final data)) {
      fleetKm += data.km;
      fleetFuel += data.fuel;
      fleetServices += data.services;
    } else if (fuel.containsKey(v.id) || services.containsKey(v.id)) {
      excluded++;
    }
    rows.add(VehicleCostPerKmRow(vehicle: v, value: value));
  }
  if (fleetKm == 0) {
    return SectionInsufficient(_dominantReason(rows.map((r) => r.value)));
  }
  rows.sort(
    (a, b) => _byValueDesc(
      a.vehicle,
      a.value.dataOrNull?.runningPerKm,
      b.vehicle,
      b.value.dataOrNull?.runningPerKm,
    ),
  );
  return SectionReady(
    CostPerKmReport(
      fleet: CostPerKm(km: fleetKm, fuel: fleetFuel, services: fleetServices),
      rows: rows,
      excludedVehicleCount: excluded,
    ),
  );
}

/// Rows by value desc, then vehicle name; null values last.
int _byValueDesc(Vehicle a, num? aValue, Vehicle b, num? bValue) {
  if (aValue != null && bValue != null) {
    final c = bValue.compareTo(aValue);
    if (c != 0) return c;
  } else if (aValue != null) {
    return -1;
  } else if (bValue != null) {
    return 1;
  }
  return compareVehicleNames(a, b);
}

/// The most frequent Insufficient reason among [values] (ties: the first
/// in [InsufficientReason] order), [InsufficientReason.noReadingInPeriod]
/// when there is none.
InsufficientReason _dominantReason(Iterable<ReportSection<Object?>> values) {
  final counts = <InsufficientReason, int>{};
  for (final v in values) {
    if (v case SectionInsufficient(:final reason)) {
      counts[reason] = (counts[reason] ?? 0) + 1;
    }
  }
  var best = InsufficientReason.noReadingInPeriod;
  var bestCount = 0;
  for (final reason in InsufficientReason.values) {
    final count = counts[reason] ?? 0;
    if (count > bestCount) {
      best = reason;
      bestCount = count;
    }
  }
  return best;
}
