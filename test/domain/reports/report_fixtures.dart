// Builders for report tests: dates as (year, month, day), everything else
// defaulted so a test names only what it checks.
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_period.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';

/// The epoch day of [year]-[month]-[day].
int day(int year, int month, int day) =>
    toEpochDay(DateTime.utc(year, month, day));

/// Inclusive bounds from one date to another.
PeriodBounds period((int, int, int) from, (int, int, int) to) => PeriodBounds(
  from: day(from.$1, from.$2, from.$3),
  to: day(to.$1, to.$2, to.$3),
);

/// Unbounded (All time).
const allTime = PeriodBounds(from: null, to: null);

Vehicle vehicle(
  String id, {
  String brand = 'Fiat',
  String? model,
  FuelType fuelType = FuelType.petrol,
  (int, int, int)? purchase,
  int? purchaseOdometer,
}) => Vehicle(
  id: id,
  plateNumber: 'PLATE-$id',
  brand: brand,
  model: model ?? id,
  year: 2020,
  fuelType: fuelType,
  fuelUnit: FuelUnit.liters,
  purchaseDate: purchase == null
      ? null
      : DateTime.utc(purchase.$1, purchase.$2, purchase.$3),
  purchaseOdometer: purchaseOdometer,
);

VehicleRefuel refuel(
  String id,
  String vehicleId,
  (int, int, int) date, {
  int? odometer,
  double liters = 30,
  double? totalPrice,
  double unitPrice = 1.8,
  int? tankStatus,
  String? place,
}) => VehicleRefuel(
  id: id,
  vehicleId: vehicleId,
  date: DateTime.utc(date.$1, date.$2, date.$3),
  unitPrice: unitPrice,
  liters: liters,
  totalPrice: totalPrice ?? liters * unitPrice,
  tankStatus: tankStatus,
  place: place,
  odometer: odometer,
);

VehicleService service(
  String id,
  String vehicleId,
  (int, int, int) date, {
  int? odometer,
  double amount = 100,
  String typeId = 't1',
  String? place,
}) => VehicleService(
  id: id,
  vehicleId: vehicleId,
  vehicleServiceTypeId: typeId,
  date: DateTime.utc(date.$1, date.$2, date.$3),
  amount: amount,
  place: place,
  odometer: odometer,
);

VehicleServiceType serviceType(String id, String label) =>
    VehicleServiceType(id: id, icon: 'mdi-car-wrench', label: label);

/// A reminder every [every] km and/or every [interval] (value, unit),
/// created on [created].
VehicleServiceReminder reminder(
  String id,
  String vehicleId,
  String typeId,
  int? every, {
  (int, IntervalUnit)? interval,
  (int, int, int) created = (2025, 1, 1),
}) => VehicleServiceReminder(
  id: id,
  vehicleId: vehicleId,
  vehicleServiceTypeId: typeId,
  every: every,
  interval: interval == null
      ? null
      : ReminderInterval(value: interval.$1, unit: interval.$2),
  createdAt: DateTime.utc(created.$1, created.$2, created.$3),
);

// F3/F4 data.

/// Vehicle C: purchase 2025-06-01 at 8 000.
final vehicleC = vehicle('C', purchase: (2025, 6, 1), purchaseOdometer: 8000);

/// Vehicle C's refuels.
final refuelsC = [
  refuel('c-r1', 'C', (2026, 1, 5), odometer: 10800, totalPrice: 60),
  refuel('c-r2', 'C', (2026, 1, 28), odometer: 11500, totalPrice: 55),
  refuel('c-r3', 'C', (2026, 2, 3), odometer: 11900, totalPrice: 50),
];

/// Vehicle C's services.
final servicesC = [
  service('c-s1', 'C', (2025, 12, 28), odometer: 10000, amount: 90),
  service('c-s2', 'C', (2026, 1, 20), odometer: 11200, amount: 150),
];

/// Vehicle D: purchase 2026-01-12 at 500.
final vehicleD = vehicle('D', purchase: (2026, 1, 12), purchaseOdometer: 500);

/// Vehicle D's refuel.
final refuelD = refuel(
  'd-r1',
  'D',
  (2026, 1, 30),
  odometer: 900,
  totalPrice: 30,
);

/// Vehicle E: no purchase data.
final vehicleE = vehicle('E');

/// Vehicle E's refuel, without odometer.
final refuelE = refuel('e-r1', 'E', (2026, 1, 15), totalPrice: 20);

/// F3/F4 period: January 2026.
final january = period((2026, 1, 1), (2026, 1, 31));
