// Port of the Kotlin VehicleRefuelDaoTest plus the Step 1.8 additions
// (docs/01-data-layer.md §1.8).
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/daos/vehicle_refuel_dao.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle_count.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';

void main() {
  late AppDatabase db;
  late VehicleRefuelDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.vehicleRefuelDao;
  });

  tearDown(() => db.close());

  Future<void> insertVehicle(String id, String plate, {int year = 2020}) => db
      .into(db.vehicles)
      .insert(
        VehiclesCompanion.insert(
          id: id,
          plateNumber: plate,
          brand: 'Fiat',
          model: '500',
          year: year,
          fuelType: FuelType.petrol,
          fuelUnit: FuelUnit.liters,
        ),
      );

  Future<void> insertV1() => insertVehicle('v1', 'AA000AA');
  Future<void> insertV2() => insertVehicle('v2', 'BB111BB', year: 2021);

  /// Fixture r1: v1, 2024-01-15 (epoch day 19737), 40 L at 1.85.
  VehicleRefuelRow refuel({
    String id = 'r1',
    String vehicleId = 'v1',
    int date = 19737,
    double liters = 40.0,
    double totalPrice = 74.0,
    Value<int?> odometer = const Value(10000),
  }) => VehicleRefuelRow(
    id: id,
    vehicleId: vehicleId,
    date: date,
    unitPrice: 1.85,
    liters: liters,
    totalPrice: totalPrice,
    tankStatus: 100,
    odometer: odometer.value,
  );

  Future<List<VehicleRefuelRow>> loadPage({String? vehicleId}) =>
      dao.watchPage(vehicleId: vehicleId, limit: 10).first;

  group('ported from VehicleRefuelDaoTest', () {
    test('insert adds a refuel', () async {
      await insertV1();
      await dao.insert(refuel());
      expect(await loadPage(), hasLength(1));
    });

    test('read returns the inserted refuel', () async {
      await insertV1();
      await dao.insert(refuel());
      final rows = await loadPage();
      expect(rows[0].id, 'r1');
      expect(rows[0].liters, closeTo(40.0, 0.001));
    });

    test('update changes the refuel', () async {
      await insertV1();
      await dao.insert(refuel());
      await dao.replace(refuel(liters: 55.0, totalPrice: 101.75));
      final rows = await loadPage();
      expect(rows[0].liters, closeTo(55.0, 0.001));
      expect(rows[0].totalPrice, closeTo(101.75, 0.001));
    });

    test('delete removes the refuel', () async {
      await insertV1();
      final r = refuel();
      await dao.insert(r);
      await dao.deleteById(r.id);
      expect(await loadPage(), isEmpty);
    });

    test('getMaxOdometerForVehicle returns the max across refuels', () async {
      await insertV1();
      await dao.insert(refuel(id: 'r1', odometer: const Value(10000)));
      await dao.insert(refuel(id: 'r2', odometer: const Value(15000)));
      await dao.insert(refuel(id: 'r3', odometer: const Value(12000)));
      expect(await dao.getMaxOdometerForVehicle('v1'), 15000);
    });

    test('getMaxOdometerForVehicle ignores other vehicles', () async {
      await insertV1();
      await insertV2();
      await dao.insert(refuel(id: 'r1', odometer: const Value(10000)));
      await dao.insert(
        refuel(id: 'r2', vehicleId: 'v2', odometer: const Value(99000)),
      );
      expect(await dao.getMaxOdometerForVehicle('v1'), 10000);
    });

    test('getMaxOdometerForVehicle returns null when no data', () async {
      expect(await dao.getMaxOdometerForVehicle('v1'), isNull);
    });
  });

  group('insert', () {
    test('aborts on a duplicate id', () async {
      await dao.insert(refuel());
      await expectLater(dao.insert(refuel()), throwsA(isA<SqliteException>()));
    });
  });

  group('watchPage', () {
    test('filters by vehicleId, null meaning all', () async {
      await dao.insert(refuel(id: 'r1'));
      await dao.insert(refuel(id: 'r2', vehicleId: 'v2'));
      expect((await loadPage(vehicleId: 'v2')).map((r) => r.id), ['r2']);
      expect(await loadPage(), hasLength(2));
    });

    test('orders by date DESC, then id', () async {
      await dao.insert(refuel(id: 'b', date: 100));
      await dao.insert(refuel(id: 'c', date: 300));
      await dao.insert(refuel(id: 'a', date: 100));
      await dao.insert(refuel(id: 'd', date: 200));
      expect((await loadPage()).map((r) => r.id), ['c', 'd', 'a', 'b']);
    });

    test('returns at most limit rows, more as the limit grows', () async {
      for (var i = 0; i < 5; i++) {
        await dao.insert(refuel(id: 'r$i', date: i));
      }
      final first = await dao.watchPage(limit: 2).first;
      expect(first.map((r) => r.id), ['r4', 'r3']);
      final grown = await dao.watchPage(limit: 4).first;
      expect(grown.map((r) => r.id), ['r4', 'r3', 'r2', 'r1']);
    });

    test('emits again after an insert', () async {
      final emissions = dao.watchPage(limit: 10).map((rows) => rows.length);
      final expectation = expectLater(emissions, emitsInOrder([0, 1]));
      await pumpEventQueue();
      await dao.insert(refuel());
      await expectation;
    });
  });

  group('counts', () {
    test('countByVehicleId counts only that vehicle', () async {
      await dao.insert(refuel(id: 'r1'));
      await dao.insert(refuel(id: 'r2'));
      await dao.insert(refuel(id: 'r3', vehicleId: 'v2'));
      expect(await dao.countByVehicleId('v1'), 2);
      expect(await dao.countByVehicleId('v2'), 1);
      expect(await dao.countByVehicleId('v3'), 0);
    });

    test('watchCountByVehicle groups by vehicle', () async {
      await dao.insert(refuel(id: 'r1'));
      await dao.insert(refuel(id: 'r2'));
      await dao.insert(refuel(id: 'r3', vehicleId: 'v2'));
      expect(
        await dao.watchCountByVehicle().first,
        unorderedEquals([
          const VehicleCount(vehicleId: 'v1', count: 2),
          const VehicleCount(vehicleId: 'v2', count: 1),
        ]),
      );
    });

    test('watchCountByVehicle emits again after an insert', () async {
      final expectation = expectLater(
        dao.watchCountByVehicle(),
        emitsInOrder([
          isEmpty,
          [const VehicleCount(vehicleId: 'v1', count: 1)],
        ]),
      );
      await pumpEventQueue();
      await dao.insert(refuel());
      await expectation;
    });
  });

  group('max odometer', () {
    test('watchMaxOdometerByVehicle groups and skips null odometers', () async {
      await dao.insert(refuel(id: 'r1', odometer: const Value(10000)));
      await dao.insert(refuel(id: 'r2', odometer: const Value(15000)));
      await dao.insert(
        refuel(id: 'r3', vehicleId: 'v2', odometer: const Value(500)),
      );
      await dao.insert(
        refuel(id: 'r4', vehicleId: 'v3', odometer: const Value(null)),
      );
      expect(
        await dao.watchMaxOdometerByVehicle().first,
        unorderedEquals([
          const VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 15000),
          const VehicleMaxOdometer(vehicleId: 'v2', maxOdometer: 500),
        ]),
      );
    });

    test('getMaxOdometerForVehicle skips null odometers', () async {
      await dao.insert(refuel(id: 'r1', odometer: const Value(null)));
      expect(await dao.getMaxOdometerForVehicle('v1'), isNull);
      await dao.insert(refuel(id: 'r2', odometer: const Value(7000)));
      expect(await dao.getMaxOdometerForVehicle('v1'), 7000);
    });
  });

  group('watchAllChronological (reports)', () {
    test('orders by vehicle, date, odometer (null first), then id', () async {
      await insertV1();
      await insertV2();
      for (final row in [
        refuel(id: 'b', vehicleId: 'v2', date: 100),
        refuel(id: 'z', date: 200, odometer: const Value(500)),
        refuel(id: 'y', date: 200, odometer: const Value(400)),
        refuel(id: 'x', date: 200, odometer: const Value(null)),
        refuel(id: 'w', date: 200, odometer: const Value(400)),
        refuel(id: 'a', date: 300),
        refuel(id: 'c', date: 100),
      ]) {
        await dao.insert(row);
      }
      final rows = await dao.watchAllChronological().first;
      expect(rows.map((r) => r.id), ['c', 'x', 'w', 'y', 'z', 'a', 'b']);
    });

    test('re-emits after an insert', () async {
      await insertV1();
      await insertV2();
      final emissions = dao.watchAllChronological().map((rows) => rows.length);
      final expectation = expectLater(emissions, emitsInOrder([0, 1]));
      await pumpEventQueue();
      await dao.insert(refuel());
      await expectation;
    });
  });
}
