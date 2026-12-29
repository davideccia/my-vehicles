// Port of the Kotlin VehicleServiceDaoTest plus the Step 1.10 additions
// (docs/01-data-layer.md §1.8).
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/daos/vehicle_service_dao.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/service_type_last_service.dart';
import 'package:my_vehicles/domain/models/vehicle_count.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';

void main() {
  late AppDatabase db;
  late VehicleServiceDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.vehicleServiceDao;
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

  Future<void> insertPrerequisites() async {
    await insertVehicle('v1', 'AA000AA');
    await db
        .into(db.vehicleServiceTypes)
        .insert(
          VehicleServiceTypesCompanion.insert(
            id: 'st1',
            icon: 'build',
            label: 'Oil Change',
          ),
        );
  }

  /// Fixture s1: v1, st1, 2024-03-10 (epoch day 19792), 89.50 €.
  VehicleServiceRow service({
    String id = 's1',
    String vehicleId = 'v1',
    String typeId = 'st1',
    int date = 19792,
    double amount = 89.50,
    String? place,
    Value<int?> odometer = const Value(20000),
  }) => VehicleServiceRow(
    id: id,
    vehicleId: vehicleId,
    vehicleServiceTypeId: typeId,
    date: date,
    amount: amount,
    place: place,
    odometer: odometer.value,
  );

  Future<List<VehicleServiceRow>> loadPage({String? vehicleId}) =>
      dao.watchPage(vehicleId: vehicleId, limit: 10).first;

  group('ported from VehicleServiceDaoTest', () {
    test('insert adds a service', () async {
      await insertPrerequisites();
      await dao.insert(service());
      expect(await loadPage(), hasLength(1));
    });

    test('read returns the inserted service', () async {
      await insertPrerequisites();
      await dao.insert(service());
      final rows = await loadPage();
      expect(rows[0].id, 's1');
      expect(rows[0].amount, closeTo(89.50, 0.001));
    });

    test('update changes the service', () async {
      await insertPrerequisites();
      await dao.insert(service());
      await dao.replace(service(amount: 120.0, place: 'Officina Roma'));
      final rows = await loadPage();
      expect(rows[0].amount, closeTo(120.0, 0.001));
      expect(rows[0].place, 'Officina Roma');
    });

    test('delete removes the service', () async {
      await insertPrerequisites();
      final s = service();
      await dao.insert(s);
      await dao.deleteById(s.id);
      expect(await loadPage(), isEmpty);
    });

    test('getMaxOdometerForVehicle returns the max across services', () async {
      await insertPrerequisites();
      await dao.insert(service(id: 's1', odometer: const Value(20000)));
      await dao.insert(service(id: 's2', odometer: const Value(35000)));
      await dao.insert(service(id: 's3', odometer: const Value(28000)));
      expect(await dao.getMaxOdometerForVehicle('v1'), 35000);
    });

    test('getMaxOdometerForVehicle ignores other vehicles', () async {
      await insertPrerequisites();
      await insertVehicle('v2', 'BB111BB', year: 2021);
      await dao.insert(service(id: 's1', odometer: const Value(20000)));
      await dao.insert(
        service(id: 's2', vehicleId: 'v2', odometer: const Value(99000)),
      );
      expect(await dao.getMaxOdometerForVehicle('v1'), 20000);
    });

    test('getMaxOdometerForVehicle returns null when no data', () async {
      expect(await dao.getMaxOdometerForVehicle('v1'), isNull);
    });
  });

  group('insert', () {
    test('aborts on a duplicate id', () async {
      await dao.insert(service());
      await expectLater(dao.insert(service()), throwsA(isA<SqliteException>()));
    });
  });

  group('watchPage', () {
    test('filters by vehicleId, null meaning all', () async {
      await dao.insert(service(id: 's1'));
      await dao.insert(service(id: 's2', vehicleId: 'v2'));
      expect((await loadPage(vehicleId: 'v2')).map((s) => s.id), ['s2']);
      expect(await loadPage(), hasLength(2));
    });

    test('orders by date DESC, then id', () async {
      await dao.insert(service(id: 'b', date: 100));
      await dao.insert(service(id: 'c', date: 300));
      await dao.insert(service(id: 'a', date: 100));
      await dao.insert(service(id: 'd', date: 200));
      expect((await loadPage()).map((s) => s.id), ['c', 'd', 'a', 'b']);
    });

    test('returns at most limit rows, more as the limit grows', () async {
      for (var i = 0; i < 5; i++) {
        await dao.insert(service(id: 's$i', date: i));
      }
      final first = await dao.watchPage(limit: 2).first;
      expect(first.map((s) => s.id), ['s4', 's3']);
      final grown = await dao.watchPage(limit: 4).first;
      expect(grown.map((s) => s.id), ['s4', 's3', 's2', 's1']);
    });

    test('emits again after an insert', () async {
      final emissions = dao.watchPage(limit: 10).map((rows) => rows.length);
      final expectation = expectLater(emissions, emitsInOrder([0, 1]));
      await pumpEventQueue();
      await dao.insert(service());
      await expectation;
    });
  });

  group('counts', () {
    test('countByVehicleId counts only that vehicle', () async {
      await dao.insert(service(id: 's1'));
      await dao.insert(service(id: 's2'));
      await dao.insert(service(id: 's3', vehicleId: 'v2'));
      expect(await dao.countByVehicleId('v1'), 2);
      expect(await dao.countByVehicleId('v2'), 1);
      expect(await dao.countByVehicleId('v3'), 0);
    });

    test('countByServiceTypeId counts only that type', () async {
      await dao.insert(service(id: 's1'));
      await dao.insert(service(id: 's2'));
      await dao.insert(service(id: 's3', typeId: 'st2'));
      expect(await dao.countByServiceTypeId('st1'), 2);
      expect(await dao.countByServiceTypeId('st2'), 1);
      expect(await dao.countByServiceTypeId('none'), 0);
    });

    test('watchCountByVehicle groups by vehicle', () async {
      await dao.insert(service(id: 's1'));
      await dao.insert(service(id: 's2'));
      await dao.insert(service(id: 's3', vehicleId: 'v2'));
      expect(
        await dao.watchCountByVehicle().first,
        unorderedEquals([
          const VehicleCount(vehicleId: 'v1', count: 2),
          const VehicleCount(vehicleId: 'v2', count: 1),
        ]),
      );
    });
  });

  group('max odometer', () {
    test('watchMaxOdometerByVehicle groups and skips null odometers', () async {
      await dao.insert(service(id: 's1', odometer: const Value(20000)));
      await dao.insert(service(id: 's2', odometer: const Value(35000)));
      await dao.insert(
        service(id: 's3', vehicleId: 'v2', odometer: const Value(500)),
      );
      await dao.insert(
        service(id: 's4', vehicleId: 'v3', odometer: const Value(null)),
      );
      expect(
        await dao.watchMaxOdometerByVehicle().first,
        unorderedEquals([
          const VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 35000),
          const VehicleMaxOdometer(vehicleId: 'v2', maxOdometer: 500),
        ]),
      );
    });
  });

  group('last service by vehicle and type', () {
    test('picks the latest date per (vehicle, type)', () async {
      await dao.insert(
        service(id: 'old', date: 100, amount: 10, odometer: const Value(1000)),
      );
      await dao.insert(
        service(id: 'new', date: 300, amount: 30, odometer: const Value(3000)),
      );
      await dao.insert(
        service(id: 'mid', date: 200, amount: 20, odometer: const Value(9999)),
      );
      await dao.insert(
        service(
          id: 'other-type',
          typeId: 'st2',
          date: 50,
          amount: 5,
          odometer: const Value(500),
        ),
      );
      await dao.insert(
        service(
          id: 'other-vehicle',
          vehicleId: 'v2',
          date: 400,
          amount: 40,
          odometer: const Value(4000),
        ),
      );
      expect(
        await dao.getLastServiceByVehicleAndType(),
        unorderedEquals([
          ServiceTypeLastService(
            vehicleId: 'v1',
            vehicleServiceTypeId: 'st1',
            lastOdometer: 3000,
            lastDate: fromEpochDay(300),
            lastAmount: 30,
          ),
          ServiceTypeLastService(
            vehicleId: 'v1',
            vehicleServiceTypeId: 'st2',
            lastOdometer: 500,
            lastDate: fromEpochDay(50),
            lastAmount: 5,
          ),
          ServiceTypeLastService(
            vehicleId: 'v2',
            vehicleServiceTypeId: 'st1',
            lastOdometer: 4000,
            lastDate: fromEpochDay(400),
            lastAmount: 40,
          ),
        ]),
      );
    });

    test('reports a null odometer as 0', () async {
      await dao.insert(service(odometer: const Value(null)));
      final last = await dao.getLastServiceByVehicleAndType();
      expect(last.single.lastOdometer, 0);
    });

    test('returns one row per (vehicle, type) when dates tie', () async {
      await dao.insert(service(id: 's1', date: 100));
      await dao.insert(service(id: 's2', date: 100));
      expect(await dao.getLastServiceByVehicleAndType(), hasLength(1));
    });

    test('on a date tie, picks the highest odometer, then the highest id '
        '(reports order, docs/06-reports.md §3.2)', () async {
      await dao.insert(
        service(id: 'z', date: 100, amount: 20, odometer: const Value(2000)),
      );
      await dao.insert(
        service(id: 'a', date: 100, amount: 10, odometer: const Value(1000)),
      );
      await dao.insert(
        service(id: 'n', date: 100, amount: 5, odometer: const Value(null)),
      );
      final last = (await dao.getLastServiceByVehicleAndType()).single;
      expect(last.lastOdometer, 2000);
      expect(last.lastAmount, 20);

      await dao.insert(
        service(id: 'y', date: 100, amount: 30, odometer: const Value(2000)),
      );
      await dao.insert(
        service(id: 'zz', date: 100, amount: 40, odometer: const Value(2000)),
      );
      expect(
        (await dao.getLastServiceByVehicleAndType()).single.lastAmount,
        40,
      );
    });

    test('watch variant emits again after an insert', () async {
      final expectation = expectLater(
        dao.watchLastServiceByVehicleAndType().map((rows) => rows.length),
        emitsInOrder([0, 1]),
      );
      await pumpEventQueue();
      await dao.insert(service());
      await expectation;
    });
  });

  group('watchAllChronological (reports)', () {
    test('orders by vehicle, date, odometer (null first), then id', () async {
      await insertPrerequisites();
      await insertVehicle('v2', 'BB111BB');
      for (final row in [
        service(id: 'b', vehicleId: 'v2', date: 100),
        service(id: 'z', date: 200, odometer: const Value(500)),
        service(id: 'y', date: 200, odometer: const Value(400)),
        service(id: 'x', date: 200, odometer: const Value(null)),
        service(id: 'w', date: 200, odometer: const Value(400)),
        service(id: 'a', date: 300),
        service(id: 'c', date: 100),
      ]) {
        await dao.insert(row);
      }
      final rows = await dao.watchAllChronological().first;
      expect(rows.map((r) => r.id), ['c', 'x', 'w', 'y', 'z', 'a', 'b']);
    });

    test('re-emits after an insert', () async {
      await insertPrerequisites();
      await insertVehicle('v2', 'BB111BB');
      final emissions = dao.watchAllChronological().map((rows) => rows.length);
      final expectation = expectLater(emissions, emitsInOrder([0, 1]));
      await pumpEventQueue();
      await dao.insert(service());
      await expectation;
    });
  });
}
