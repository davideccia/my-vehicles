/// Deterministic ordering of report records (`docs/06-reports.md` §3.2).
library;

import '../models/vehicle.dart';
import '../models/vehicle_refuel.dart';
import '../models/vehicle_service.dart';

/// Chronological order of refuels: `(date, odometer ?? -1, id)` ascending.
int compareRefuels(VehicleRefuel a, VehicleRefuel b) =>
    _chronological(a.date, a.odometer, a.id, b.date, b.odometer, b.id);

/// Chronological order of services: `(date, odometer ?? -1, id)`
/// ascending.
int compareServices(VehicleService a, VehicleService b) =>
    _chronological(a.date, a.odometer, a.id, b.date, b.odometer, b.id);

int _chronological(
  DateTime aDate,
  int? aOdometer,
  String aId,
  DateTime bDate,
  int? bOdometer,
  String bId,
) {
  final byDate = aDate.compareTo(bDate);
  if (byDate != 0) return byDate;
  final byOdometer = (aOdometer ?? -1).compareTo(bOdometer ?? -1);
  if (byOdometer != 0) return byOdometer;
  return aId.compareTo(bId);
}

/// Tie-break for "top by value": the later date wins, then the higher id.
/// Returns a positive number when [aDate]/[aId] wins over [bDate]/[bId].
int compareTieBreak(DateTime aDate, String aId, DateTime bDate, String bId) {
  final byDate = aDate.compareTo(bDate);
  return byDate != 0 ? byDate : aId.compareTo(bId);
}

/// Display-name order of vehicles: brand, model, plate, then id (the
/// vehicle list order, with the plate before the id).
int compareVehicleNames(Vehicle a, Vehicle b) {
  for (final (x, y) in [
    (a.brand, b.brand),
    (a.model, b.model),
    (a.plateNumber, b.plateNumber),
    (a.id, b.id),
  ]) {
    final c = x.compareTo(y);
    if (c != 0) return c;
  }
  return 0;
}
