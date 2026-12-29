import 'dart:math';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/seeder.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/interval_unit.dart';
import 'package:my_vehicles/domain/models/vehicle_color_palette.dart';

void main() {
  late AppDatabase db;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<VehicleRow> vehicle(String plate) => (db.select(
    db.vehicles,
  )..where((v) => v.plateNumber.equals(plate))).getSingle();

  Future<List<VehicleRefuelRow>> refuelsOf(String vehicleId) =>
      (db.select(db.vehicleRefuels)
            ..where((r) => r.vehicleId.equals(vehicleId))
            ..orderBy([(r) => OrderingTerm(expression: r.date)]))
          .get();

  Future<VehicleServiceRow> serviceOf(String vehicleId) => (db.select(
    db.vehicleServices,
  )..where((s) => s.vehicleId.equals(vehicleId))).getSingle();

  Future<List<int>> counts() async => [
    for (final rows in await Future.wait<List<Object>>([
      db.select(db.vehicleServiceTypes).get(),
      db.select(db.vehicles).get(),
      db.select(db.vehicleServiceReminders).get(),
      db.select(db.vehicleRefuels).get(),
      db.select(db.vehicleServices).get(),
    ]))
      rows.length,
  ];

  int day(int year, int month, int day) =>
      toEpochDay(DateTime.utc(year, month, day));

  test(
    'inserts 3 types, 2 vehicles, 4 reminders, 16 refuels, 2 services',
    () async {
      await seedDatabase(db, now: DateTime(2026, 6, 20));

      expect(await counts(), [3, 2, 4, 16, 2]);
    },
  );

  Future<VehicleServiceTypeRow> type(String label) => (db.select(
    db.vehicleServiceTypes,
  )..where((t) => t.label.equals(label))).getSingle();

  Future<List<VehicleServiceReminderRow>> remindersOf(String plate) async {
    final id = (await vehicle(plate)).id;
    return (db.select(db.vehicleServiceReminders)
          ..where((r) => r.vehicleId.equals(id))
          ..orderBy([(r) => OrderingTerm(expression: r.every)]))
        .get();
  }

  test('service types', () async {
    await seedDatabase(db, now: DateTime(2026, 6, 20));

    expect((await type('Tagliando')).icon, 'mdi-car-wrench');
    expect((await type('Revisione')).icon, 'verified');
    expect((await type('Cambio pneumatici')).icon, 'tire_repair');
  });

  test('AA123BB: a km reminder (Tagliando every 10000 km) and a time one '
      '(Revisione every 2 years)', () async {
    await seedDatabase(db, now: DateTime(2026, 6, 20, 23, 30));
    final tagliando = (await type('Tagliando')).id;
    final revisione = (await type('Revisione')).id;
    final vehicleId = (await vehicle('AA123BB')).id;
    final reminders = await remindersOf('AA123BB');

    // Ordered by every: the time-only reminder (null) first.
    expect(reminders, [
      VehicleServiceReminderRow(
        id: reminders[0].id,
        vehicleId: vehicleId,
        vehicleServiceTypeId: revisione,
        intervalValue: 2,
        intervalUnit: IntervalUnit.years,
        createdAt: day(2026, 6, 20),
      ),
      VehicleServiceReminderRow(
        id: reminders[1].id,
        vehicleId: vehicleId,
        vehicleServiceTypeId: tagliando,
        every: 10000,
        createdAt: day(2026, 6, 20),
      ),
    ]);
  });

  test('CC456DD: a km reminder (Tagliando every 10000 km) and a mixed one '
      '(Cambio pneumatici every 20000 km or 3 years)', () async {
    await seedDatabase(db, now: DateTime(2026, 6, 20));
    final reminders = await remindersOf('CC456DD');

    // Ordered by every.
    expect(reminders, hasLength(2));
    expect(reminders[0].vehicleServiceTypeId, (await type('Tagliando')).id);
    expect(reminders[0].every, 10000);
    expect(reminders[0].intervalValue, isNull);
    expect(reminders[0].intervalUnit, isNull);
    expect(
      reminders[1].vehicleServiceTypeId,
      (await type('Cambio pneumatici')).id,
    );
    expect(reminders[1].every, 20000);
    expect(reminders[1].intervalValue, 3);
    expect(reminders[1].intervalUnit, IntervalUnit.years);
    for (final r in reminders) {
      expect(r.createdAt, day(2026, 6, 20));
    }
  });

  test('vehicles', () async {
    await seedDatabase(db, now: DateTime(2026, 6, 20));

    final punto = await vehicle('AA123BB');
    expect(
      (punto.brand, punto.model, punto.year, punto.fuelType, punto.fuelUnit),
      ('Fiat', 'Punto', 2019, FuelType.diesel, FuelUnit.liters),
    );
    expect(punto.purchaseDate, day(2019, 6, 1));
    expect(punto.purchaseOdometer, 0);
    expect(kVehicleColorPalette, contains(punto.color));

    final giulia = await vehicle('CC456DD');
    expect(
      (
        giulia.brand,
        giulia.model,
        giulia.year,
        giulia.fuelType,
        giulia.fuelUnit,
      ),
      ('Alfa Romeo', 'Giulia', 2021, FuelType.petrol, FuelUnit.liters),
    );
    expect(giulia.purchaseDate, day(2021, 3, 15));
    expect(giulia.purchaseOdometer, 0);
    expect(kVehicleColorPalette, contains(giulia.color));
  });

  test(
    'refuel series of AA123BB: dates two and one months before now',
    () async {
      await seedDatabase(db, now: DateTime(2026, 6, 20));

      final refuels = await refuelsOf((await vehicle('AA123BB')).id);
      expect(refuels.map((r) => r.date), [
        day(2026, 4, 10),
        day(2026, 4, 11),
        day(2026, 4, 12),
        day(2026, 5, 1),
        day(2026, 5, 2),
        day(2026, 5, 3),
        day(2026, 5, 4),
        day(2026, 5, 5),
      ]);
      expect(refuels.map((r) => r.odometer), [
        50000, 51200, 52500, 53800, 55000, 56300, 57500, 58700, //
      ]);
      expect(refuels.map((r) => r.liters), [
        40.0, 38.5, 42.0, 39.0, 41.5, 38.0, 40.0, 37.5, //
      ]);
      expect(refuels.map((r) => r.unitPrice), [
        1.82, 1.79, 1.85, 1.80, 1.83, 1.78, 1.86, 1.81, //
      ]);
      expect(refuels.map((r) => r.totalPrice), [
        72.80, 68.92, 77.70, 70.20, 75.95, 67.64, 74.40, 67.88, //
      ]);
      expect(refuels.map((r) => r.place), everyElement(isNull));
      expect(
        refuels.map((r) => r.tankStatus),
        everyElement(isIn([25, 50, 75, 100])),
      );
    },
  );

  test('refuel series of CC456DD', () async {
    await seedDatabase(db, now: DateTime(2026, 6, 20));

    final refuels = await refuelsOf((await vehicle('CC456DD')).id);
    expect(refuels.map((r) => r.odometer), [
      80000, 81500, 83200, 85000, 87000, 89000, 91000, 92500, //
    ]);
    expect(refuels.map((r) => r.liters), [
      45.0, 43.5, 46.0, 44.0, 47.5, 45.0, 46.5, 44.0, //
    ]);
    expect(refuels.map((r) => r.unitPrice), [
      1.82, 1.79, 1.85, 1.80, 1.83, 1.78, 1.86, 1.81, //
    ]);
    expect(refuels.map((r) => r.totalPrice), [
      81.90, 77.87, 85.10, 79.20, 86.93, 80.10, 86.49, 79.64, //
    ]);
  });

  test('services: day 10 and day 8 of the previous month', () async {
    await seedDatabase(db, now: DateTime(2026, 6, 20));
    final tagliando = await type('Tagliando');

    final punto = await serviceOf((await vehicle('AA123BB')).id);
    expect(punto.vehicleServiceTypeId, tagliando.id);
    expect(punto.date, day(2026, 5, 10));
    expect(punto.amount, 150.0);
    expect(punto.odometer, 50000);

    final giulia = await serviceOf((await vehicle('CC456DD')).id);
    expect(giulia.vehicleServiceTypeId, tagliando.id);
    expect(giulia.date, day(2026, 5, 8));
    expect(giulia.amount, 250.0);
    expect(giulia.odometer, 80000);
  });

  test(
    'in January, two months before is November of the previous year',
    () async {
      await seedDatabase(db, now: DateTime(2027, 1, 31, 23, 59));

      final id = (await vehicle('AA123BB')).id;
      final dates = (await refuelsOf(id)).map((r) => r.date);
      expect(dates.first, day(2026, 11, 10));
      expect(dates.last, day(2026, 12, 5));
      expect((await serviceOf(id)).date, day(2026, 12, 10));
    },
  );

  test('colours and tank status come from the injected Random', () async {
    await seedDatabase(db, now: DateTime(2026, 6, 20), random: Random(1));
    final first = [
      for (final v in await db.select(db.vehicles).get()) v.color,
      for (final r in await db.select(db.vehicleRefuels).get()) r.tankStatus,
    ];

    await seedDatabase(db, now: DateTime(2026, 6, 20), random: Random(1));
    final second = [
      for (final v in await db.select(db.vehicles).get()) v.color,
      for (final r in await db.select(db.vehicleRefuels).get()) r.tankStatus,
    ];

    expect(second, first);
  });

  test('ids are distinct UUID v4 strings', () async {
    await seedDatabase(db, now: DateTime(2026, 6, 20));
    final ids = [
      for (final r in await db.select(db.vehicleRefuels).get()) r.id,
      for (final v in await db.select(db.vehicles).get()) v.id,
    ];

    expect(ids.toSet(), hasLength(ids.length));
    expect(
      ids,
      everyElement(
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      ),
    );
  });

  test('clears existing rows first and is idempotent', () async {
    await db
        .into(db.vehicleServiceTypes)
        .insert(
          VehicleServiceTypesCompanion.insert(
            id: 'x',
            icon: 'build',
            label: 'X',
          ),
        );
    await seedDatabase(db, now: DateTime(2026, 6, 20));
    await seedDatabase(db, now: DateTime(2026, 6, 20));

    expect(await counts(), [3, 2, 4, 16, 2]);
    expect(
      (await db.select(db.vehicleServiceTypes).get()).map((t) => t.label),
      unorderedEquals(['Tagliando', 'Revisione', 'Cambio pneumatici']),
    );
  });
}
