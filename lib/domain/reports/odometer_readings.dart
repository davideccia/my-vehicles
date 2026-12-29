/// Odometer readings of a vehicle and the km driven in a period
/// (`docs/06-reports.md` §3.3).
library;

import '../epoch_day.dart';
import '../models/odometer_reading.dart';
import '../models/report_period.dart';
import '../models/report_results.dart';
import '../models/report_section.dart';
import '../models/vehicle.dart';
import '../models/vehicle_refuel.dart';
import '../models/vehicle_service.dart';

export '../models/report_results.dart' show KmDriven;

/// The average number of days in a month, to turn km per day into km per
/// month.
const double daysPerMonth = 30.4375;

/// Every reading of [vehicle]: its refuels and services with an odometer
/// (records of other vehicles are skipped), plus its purchase when both
/// purchase date and odometer are set. Sorted by
/// [OdometerReading.compare].
List<OdometerReading> odometerReadings(
  Vehicle vehicle,
  Iterable<VehicleRefuel> refuels,
  Iterable<VehicleService> services,
) {
  final purchaseDate = vehicle.purchaseDate;
  final purchaseOdometer = vehicle.purchaseOdometer;
  return [
    for (final r in refuels)
      if (r.vehicleId == vehicle.id && r.odometer != null)
        OdometerReading(
          date: toEpochDay(r.date),
          odometer: r.odometer!,
          source: OdometerReadingSource.refuel,
          sourceId: r.id,
        ),
    for (final s in services)
      if (s.vehicleId == vehicle.id && s.odometer != null)
        OdometerReading(
          date: toEpochDay(s.date),
          odometer: s.odometer!,
          source: OdometerReadingSource.service,
          sourceId: s.id,
        ),
    if (purchaseDate != null && purchaseOdometer != null)
      OdometerReading(
        date: toEpochDay(purchaseDate),
        odometer: purchaseOdometer,
        source: OdometerReadingSource.purchase,
        sourceId: vehicle.id,
      ),
  ]..sort(OdometerReading.compare);
}

/// The km driven in [bounds] according to [readings] (sorted by
/// [OdometerReading.compare], as [odometerReadings] returns them).
///
/// End = the latest reading in the period; start = the latest reading
/// before it, or the earliest reading in it when there is none (or the
/// period is unbounded below). Insufficient with
/// [InsufficientReason.noReadingInPeriod],
/// [InsufficientReason.singleReading] or
/// [InsufficientReason.inconsistentOdometer].
ReportSection<KmDriven> kmDriven(
  List<OdometerReading> readings,
  PeriodBounds bounds,
) {
  final inPeriod = [
    for (final r in readings)
      if (bounds.contains(r.date)) r,
  ];
  if (inPeriod.isEmpty) {
    return const SectionInsufficient(InsufficientReason.noReadingInPeriod);
  }
  final end = inPeriod.last;
  final from = bounds.from;
  final before = from == null
      ? const <OdometerReading>[]
      : [
          for (final r in readings)
            if (r.date < from) r,
        ];
  final start = before.isEmpty ? inPeriod.first : before.last;
  if (identical(start, end)) {
    return const SectionInsufficient(InsufficientReason.singleReading);
  }
  final km = end.odometer - start.odometer;
  if (km < 0) {
    return const SectionInsufficient(InsufficientReason.inconsistentOdometer);
  }
  final days = end.date - start.date;
  return SectionReady(
    KmDriven(
      start: start,
      end: end,
      km: km,
      kmPerMonth: days == 0 ? null : km * daysPerMonth / days,
    ),
  );
}
