// Port of the Kotlin VehicleDaoTest plus the checks Step 1.6 adds.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/daos/vehicle_dao.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';

VehicleRow _vehicle({
  String id = 'v1',
  String plateNumber = 'AA000AA',
  String brand = 'Fiat',
  String model = '500',
}) => VehicleRow(
  id: id,
  plateNumber: plateNumber,
  brand: brand,
  model: model,
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
  color: '#4CAF50',
);

void main() {
  late AppDatabase db;
  late VehicleDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.vehicleDao;
  });

  tearDown(() => db.close());

  group('VehicleDao (Kotlin port)', () {
    test('create inserts a vehicle', () async {
      await dao.insert(_vehicle());

      expect(await dao.watchAll().first, hasLength(1));
    });

    test('read returns the inserted vehicle', () async {
      await dao.insert(_vehicle());

      final result = await dao.watchAll().first;
      expect(result[0].id, 'v1');
      expect(result[0].plateNumber, 'AA000AA');
    });

    test('update changes the vehicle', () async {
      await dao.insert(_vehicle());

      await dao.replace(_vehicle(brand: 'Alfa Romeo', model: 'Giulia'));

      final result = await dao.watchAll().first;
      expect(result[0].brand, 'Alfa Romeo');
      expect(result[0].model, 'Giulia');
    });

    test('delete removes the vehicle', () async {
      await dao.insert(_vehicle());

      await dao.deleteById('v1');

      expect(await dao.watchAll().first, isEmpty);
    });

    test('getById returns the vehicle when it exists', () async {
      await dao.insert(_vehicle());

      final result = await dao.getById('v1');
      expect(result?.id, 'v1');
    });

    test('getById returns null when not found', () async {
      expect(await dao.getById('unknown'), isNull);
    });
  });

  group('VehicleDao', () {
    test('insert keeps the default colour when none is given', () async {
      await dao.insert(
        VehiclesCompanion.insert(
          id: 'v1',
          plateNumber: 'AA000AA',
          brand: 'Fiat',
          model: '500',
          year: 2020,
          fuelType: FuelType.petrol,
          fuelUnit: FuelUnit.liters,
        ),
      );

      expect((await dao.getById('v1'))?.color, '#4CAF50');
    });

    test('inserting a duplicate plate throws and keeps the first', () async {
      await dao.insert(_vehicle());

      await expectLater(
        dao.insert(_vehicle(id: 'v2')),
        throwsA(isA<SqliteException>()),
      );
      expect(await dao.watchAll().first, hasLength(1));
    });

    test('inserting a duplicate id throws', () async {
      await dao.insert(_vehicle());

      await expectLater(
        dao.insert(_vehicle(plateNumber: 'BB111BB')),
        throwsA(isA<SqliteException>()),
      );
    });

    test('updating to a plate of another vehicle throws', () async {
      await dao.insert(_vehicle());
      await dao.insert(_vehicle(id: 'v2', plateNumber: 'BB111BB'));

      await expectLater(
        dao.replace(_vehicle(id: 'v2')),
        throwsA(isA<SqliteException>()),
      );
    });

    test('replace returns false for an unknown id', () async {
      expect(await dao.replace(_vehicle()), isFalse);
    });

    test('lists are ordered by brand, then model, then id', () async {
      await dao.insert(_vehicle(id: 'c', plateNumber: 'P1', brand: 'Fiat'));
      await dao.insert(
        _vehicle(id: 'a', plateNumber: 'P2', brand: 'Alfa Romeo'),
      );
      await dao.insert(
        _vehicle(id: 'd', plateNumber: 'P3', brand: 'Fiat', model: '124'),
      );
      await dao.insert(_vehicle(id: 'b', plateNumber: 'P4', brand: 'Fiat'));

      final ids = (await dao.watchAll().first).map((v) => v.id);
      expect(ids, ['a', 'd', 'b', 'c']);
    });

    test('watchPage returns at most limit rows, more as limit grows', () async {
      for (var i = 0; i < 5; i++) {
        await dao.insert(_vehicle(id: 'v$i', plateNumber: 'P$i'));
      }

      expect(await dao.watchPage(limit: 3).first, hasLength(3));
      final grown = await dao.watchPage(limit: 6).first;
      expect(grown.map((v) => v.id), ['v0', 'v1', 'v2', 'v3', 'v4']);
    });

    test('watchAll emits again after an insert', () async {
      final emissions = dao.watchAll().map((rows) => rows.length);
      final expectation = expectLater(emissions, emitsInOrder([0, 1]));
      await pumpEventQueue();

      await dao.insert(_vehicle());

      await expectation;
    });
  });
}
