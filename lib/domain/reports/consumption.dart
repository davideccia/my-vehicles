/// Real fuel consumption (`docs/06-reports.md` §4.5).
library;

import '../epoch_day.dart';
import '../models/report_period.dart';
import '../models/report_results.dart';
import '../models/report_section.dart';
import '../models/vehicle_refuel.dart';
import 'ordering.dart';
import 'report_scope.dart';

export '../models/report_results.dart'
    show Consumption, ConsumptionMethod, ConsumptionSample;

/// The `tank_status` of a refuel that filled the tank (level after it).
const int fullTank = 100;

/// The full-to-full segments of one vehicle's [refuels] (any order).
///
/// A segment runs between two full refuels with odometer and counts the
/// fuel of every refuel after the first, up to and including the second.
/// A segment of 0 km or less is discarded and the chain restarts at its
/// end.
List<ConsumptionSample> fullToFullSegments(Iterable<VehicleRefuel> refuels) {
  final segments = <ConsumptionSample>[];
  VehicleRefuel? anchor;
  var liters = 0.0;
  for (final r in refuels.toList()..sort(compareRefuels)) {
    if (anchor != null) liters += r.liters;
    final odometer = r.odometer;
    if (r.tankStatus == fullTank && odometer != null) {
      if (anchor != null) {
        final km = odometer - anchor.odometer!;
        if (km > 0) {
          segments.add(
            ConsumptionSample(
              endDate: toEpochDay(r.date),
              km: km,
              liters: liters,
            ),
          );
        }
      }
      anchor = r;
      liters = 0;
    }
  }
  return segments;
}

/// The naive pairs of one vehicle's [refuels] (any order): consecutive
/// refuels with odometer and a positive distance, each counting the second
/// refuel's fuel.
List<ConsumptionSample> naivePairs(Iterable<VehicleRefuel> refuels) {
  final withOdometer = [
    for (final r in refuels)
      if (r.odometer != null) r,
  ]..sort(compareRefuels);
  return [
    for (var i = 1; i < withOdometer.length; i++)
      if (withOdometer[i].odometer! - withOdometer[i - 1].odometer! > 0)
        ConsumptionSample(
          endDate: toEpochDay(withOdometer[i].date),
          km: withOdometer[i].odometer! - withOdometer[i - 1].odometer!,
          liters: withOdometer[i].liters,
        ),
  ];
}

/// The samples one vehicle's consumption in [bounds] is measured on:
/// full-to-full segments ending in [bounds] when there is at least one,
/// else naive pairs ending in it; null when there are neither.
///
/// [refuels] are all the vehicle's refuels, not only those in [bounds]:
/// earlier ones anchor the first sample.
({ConsumptionMethod method, List<ConsumptionSample> samples})?
consumptionSamples(Iterable<VehicleRefuel> refuels, PeriodBounds bounds) {
  final segments = [
    for (final s in fullToFullSegments(refuels))
      if (bounds.contains(s.endDate)) s,
  ];
  if (segments.isNotEmpty) {
    return (method: ConsumptionMethod.fullToFull, samples: segments);
  }
  final pairs = [
    for (final p in naivePairs(refuels))
      if (bounds.contains(p.endDate)) p,
  ];
  if (pairs.isNotEmpty) {
    return (method: ConsumptionMethod.naive, samples: pairs);
  }
  return null;
}

/// One vehicle's consumption in [bounds], from all its [refuels]; see
/// [consumptionSamples]. Insufficient with
/// [InsufficientReason.noConsumptionPair] when there is no sample.
ReportSection<Consumption> consumptionFor(
  Iterable<VehicleRefuel> refuels,
  PeriodBounds bounds,
) {
  final found = consumptionSamples(refuels, bounds);
  if (found == null) {
    return const SectionInsufficient(InsufficientReason.noConsumptionPair);
  }
  final consumption = _sum(found.method, found.samples);
  if (consumption.liters <= 0) {
    return const SectionInsufficient(InsufficientReason.noConsumptionPair);
  }
  return SectionReady(consumption);
}

Consumption _sum(ConsumptionMethod method, List<ConsumptionSample> samples) {
  var km = 0;
  var liters = 0.0;
  for (final s in samples) {
    km += s.km;
    liters += s.liters;
  }
  return Consumption(
    km: km,
    liters: liters,
    method: method,
    sampleCount: samples.length,
  );
}

/// The consumption section (§4.5): one row per vehicle with refuels in the
/// period (by name) and, for a single vehicle, a trend per chart bucket
/// using the period's method. Empty when the scope has no refuel in the
/// period; a single vehicle without a sample is Insufficient.
ReportSection<ConsumptionReport> consumptionSection(ReportScope scope) {
  final withRefuels = {for (final r in scope.refuelsInPeriod) r.vehicleId};
  if (withRefuels.isEmpty) return const SectionEmpty();
  final rows = [
    for (final v in scope.vehicles)
      if (withRefuels.contains(v.id))
        VehicleConsumptionRow(
          vehicle: v,
          consumption: consumptionFor(scope.refuelsOf(v.id), scope.bounds),
        ),
  ];
  if (scope.allVehicles) {
    return SectionReady(ConsumptionReport(rows: rows, trend: null));
  }
  final row = rows.single;
  if (row.consumption case SectionInsufficient(:final reason)) {
    return SectionInsufficient(reason);
  }
  final samples = consumptionSamples(
    scope.refuelsOf(row.vehicle.id),
    scope.bounds,
  )!.samples;
  final plan = scope.buckets;
  final km = List<int>.filled(plan.buckets.length, 0);
  final liters = List<double>.filled(plan.buckets.length, 0);
  for (final s in samples) {
    final i = plan.indexOf(s.endDate);
    if (i == null) continue;
    km[i] += s.km;
    liters[i] += s.liters;
  }
  return SectionReady(
    ConsumptionReport(
      rows: rows,
      trend: [
        for (var i = 0; i < km.length; i++)
          liters[i] > 0 ? km[i] / liters[i] : null,
      ],
    ),
  );
}
