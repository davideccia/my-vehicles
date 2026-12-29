// Upgrades a database created by drift schema 1 (the v6 layout of the
// Kotlin app) to schema 2 (v7: time-based reminders).
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/interval_unit.dart';

/// The tables drift schema 1 created, verbatim, as one SQL script.
const _schema1 =
    'CREATE TABLE "vehicles" ("id" TEXT NOT NULL, "plate_number" TEXT NOT NULL, '
    '"brand" TEXT NOT NULL, "model" TEXT NOT NULL, "year" INTEGER NOT NULL, '
    '"fuel_type" TEXT NOT NULL, "fuel_unit" TEXT NOT NULL, '
    '"purchase_date" INTEGER NULL, "purchase_odometer" INTEGER NULL, '
    '"color" TEXT NOT NULL DEFAULT \'#4CAF50\', PRIMARY KEY ("id")); '
    'CREATE TABLE "vehicle_refuels" ("id" TEXT NOT NULL, '
    '"vehicle_id" TEXT NOT NULL, "date" INTEGER NOT NULL, '
    '"unit_price" REAL NOT NULL, "liters" REAL NOT NULL, '
    '"total_price" REAL NOT NULL, "tank_status" INTEGER NULL, '
    '"place" TEXT NULL, "odometer" INTEGER NULL, PRIMARY KEY ("id")); '
    'CREATE TABLE "vehicle_service_types" ("id" TEXT NOT NULL, '
    '"icon" TEXT NOT NULL, "label" TEXT NOT NULL, PRIMARY KEY ("id")); '
    'CREATE TABLE "vehicle_services" ("id" TEXT NOT NULL, '
    '"vehicle_id" TEXT NOT NULL, "vehicle_service_type_id" TEXT NOT NULL, '
    '"date" INTEGER NOT NULL, "amount" REAL NOT NULL, "place" TEXT NULL, '
    '"notes" TEXT NULL, "odometer" INTEGER NULL, PRIMARY KEY ("id")); '
    'CREATE TABLE "vehicle_service_reminders" ("id" TEXT NOT NULL, '
    '"vehicle_id" TEXT NOT NULL, "vehicle_service_type_id" TEXT NOT NULL, '
    '"every" INTEGER NOT NULL, PRIMARY KEY ("id")); '
    'CREATE UNIQUE INDEX index_vehicles_plate_number ON vehicles (plate_number);';

const _today = 20816; // 2026-12-29

/// An in-memory database at drift schema 1 holding a vehicle and two
/// km-only reminders.
QueryExecutor _schema1Database() => NativeDatabase.memory(
  setup: (raw) {
    if (raw.userVersion != 0) return;
    raw.execute(_schema1);
    raw
      ..execute(
        'INSERT INTO vehicles (id, plate_number, brand, model, year, '
        "fuel_type, fuel_unit) VALUES ('v1', 'AA123BB', 'Fiat', 'Punto', "
        "2019, 'DIESEL', 'LITERS')",
      )
      ..execute(
        'INSERT INTO vehicle_service_reminders VALUES '
        "('rem1', 'v1', 'st1', 10000), ('rem2', 'v1', 'st2', 30000)",
      )
      ..userVersion = 1;
  },
);

void main() {
  late AppDatabase db;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => db = AppDatabase(_schema1Database(), () => _today));
  tearDown(() => db.close());

  test('existing reminders keep every, get no interval and today as '
      'created_at', () async {
    final reminders = await (db.select(
      db.vehicleServiceReminders,
    )..orderBy([(r) => OrderingTerm.asc(r.id)])).get();

    expect(reminders, const [
      VehicleServiceReminderRow(
        id: 'rem1',
        vehicleId: 'v1',
        vehicleServiceTypeId: 'st1',
        every: 10000,
        createdAt: _today,
      ),
      VehicleServiceReminderRow(
        id: 'rem2',
        vehicleId: 'v1',
        vehicleServiceTypeId: 'st2',
        every: 30000,
        createdAt: _today,
      ),
    ]);
  });

  test('the other tables keep their rows', () async {
    final vehicle = await db.select(db.vehicles).getSingle();

    expect(vehicle.plateNumber, 'AA123BB');
  });

  test('every becomes nullable: a time-only reminder can be stored', () async {
    const timeOnly = VehicleServiceReminderRow(
      id: 'rem3',
      vehicleId: 'v1',
      vehicleServiceTypeId: 'st3',
      intervalValue: 2,
      intervalUnit: IntervalUnit.years,
      createdAt: 20000,
    );

    await db.vehicleServiceReminderDao.insert(timeOnly);

    final stored = await (db.select(
      db.vehicleServiceReminders,
    )..where((r) => r.id.equals('rem3'))).getSingle();
    expect(stored, timeOnly);
  });

  test('the database ends at user_version 2', () async {
    final row = await db.customSelect('PRAGMA user_version').getSingle();

    expect(row.read<int>('user_version'), 2);
  });
}
