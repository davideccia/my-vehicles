// The five tables of the Kotlin Room schema v6, with the exact table and
// column names, plus the time-based reminder columns of backup schema v7: the
// backup JSON uses the names as keys, so a rename breaks restore compatibility
// (guarded by test/data/services/database/schema_test.dart).
//
// Ids are app-generated UUID v4 strings. Dates are epoch-day integers (see
// lib/domain/epoch_day.dart). There are no foreign keys: integrity between
// tables is enforced by the app.
import 'package:drift/drift.dart';

import 'converters.dart';

/// `vehicles`; plate numbers are unique.
@DataClassName('VehicleRow')
@TableIndex(
  name: 'index_vehicles_plate_number',
  columns: {#plateNumber},
  unique: true,
)
class Vehicles extends Table {
  TextColumn get id => text()();
  TextColumn get plateNumber => text()();
  TextColumn get brand => text()();
  TextColumn get model => text()();
  IntColumn get year => integer()();
  TextColumn get fuelType => text().map(const FuelTypeConverter())();
  TextColumn get fuelUnit => text().map(const FuelUnitConverter())();

  /// Epoch day.
  IntColumn get purchaseDate => integer().nullable()();

  /// Kilometres.
  IntColumn get purchaseOdometer => integer().nullable()();

  /// `#RRGGBB`.
  TextColumn get color => text().withDefault(const Constant('#4CAF50'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `vehicle_refuels`.
@DataClassName('VehicleRefuelRow')
class VehicleRefuels extends Table {
  TextColumn get id => text()();
  TextColumn get vehicleId => text()();

  /// Epoch day.
  IntColumn get date => integer()();

  /// Euro per unit of fuel.
  RealColumn get unitPrice => real()();
  RealColumn get liters => real()();

  /// Euro, stored as entered (not computed by the database).
  RealColumn get totalPrice => real()();

  /// Tank fill level after refuelling, 0..100 %.
  IntColumn get tankStatus => integer().nullable()();
  TextColumn get place => text().nullable()();

  /// Kilometres.
  IntColumn get odometer => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `vehicle_service_types`.
@DataClassName('VehicleServiceTypeRow')
class VehicleServiceTypes extends Table {
  TextColumn get id => text()();

  /// Icon key, e.g. `mdi-car-wrench`.
  TextColumn get icon => text()();
  TextColumn get label => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `vehicle_services`.
@DataClassName('VehicleServiceRow')
class VehicleServices extends Table {
  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  TextColumn get vehicleServiceTypeId => text()();

  /// Epoch day.
  IntColumn get date => integer()();

  /// Euro.
  RealColumn get amount => real()();
  TextColumn get place => text().nullable()();
  TextColumn get notes => text().nullable()();

  /// Kilometres.
  IntColumn get odometer => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// `vehicle_service_reminders`: a km interval ([every]), a calendar interval
/// ([intervalValue] and [intervalUnit], both set or both null), or both.
///
/// The app enforces that at least one interval is set.
@DataClassName('VehicleServiceReminderRow')
class VehicleServiceReminders extends Table {
  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  TextColumn get vehicleServiceTypeId => text()();

  /// Reminder interval in kilometres; null for a time-only reminder.
  IntColumn get every => integer().nullable()();

  /// How many [intervalUnit]s between two services.
  IntColumn get intervalValue => integer().nullable()();

  /// `DAYS`, `MONTHS` or `YEARS`.
  TextColumn get intervalUnit =>
      text().nullable().map(const IntervalUnitConverter())();

  /// Epoch day the reminder was created.
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
