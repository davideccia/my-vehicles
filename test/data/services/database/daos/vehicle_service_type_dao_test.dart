// Port of the Kotlin VehicleServiceTypeDaoTest plus the checks Step 1.7 adds.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/daos/vehicle_service_type_dao.dart';

VehicleServiceTypeRow _serviceType({
  String id = 'st1',
  String icon = 'build',
  String label = 'Oil Change',
}) => VehicleServiceTypeRow(id: id, icon: icon, label: label);

void main() {
  late AppDatabase db;
  late VehicleServiceTypeDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.vehicleServiceTypeDao;
  });

  tearDown(() => db.close());

  group('VehicleServiceTypeDao (Kotlin port)', () {
    test('create inserts a service type', () async {
      await dao.insert(_serviceType());

      expect(await dao.watchAll().first, hasLength(1));
    });

    test('read returns the inserted service type', () async {
      await dao.insert(_serviceType());

      final result = await dao.watchAll().first;
      expect(result[0].id, 'st1');
      expect(result[0].label, 'Oil Change');
    });

    test('update changes the service type', () async {
      await dao.insert(_serviceType());

      await dao.replace(_serviceType(label: 'Engine Oil', icon: 'engineering'));

      final result = await dao.watchAll().first;
      expect(result[0].label, 'Engine Oil');
      expect(result[0].icon, 'engineering');
    });

    test('delete removes the service type', () async {
      await dao.insert(_serviceType());

      await dao.deleteById('st1');

      expect(await dao.watchAll().first, isEmpty);
    });
  });

  group('VehicleServiceTypeDao', () {
    test('watchAll is ordered by label, then id', () async {
      await dao.insert(_serviceType(id: 'c', label: 'Tagliando'));
      await dao.insert(_serviceType(id: 'b', label: 'Gomme'));
      await dao.insert(_serviceType(id: 'a', label: 'Tagliando'));

      final ids = (await dao.watchAll().first).map((t) => t.id);
      expect(ids, ['b', 'a', 'c']);
    });

    test('inserting a duplicate id throws', () async {
      await dao.insert(_serviceType());

      await expectLater(
        dao.insert(_serviceType(label: 'Other')),
        throwsA(isA<SqliteException>()),
      );
    });

    test('getById returns the type, or null when not found', () async {
      await dao.insert(_serviceType());

      expect((await dao.getById('st1'))?.label, 'Oil Change');
      expect(await dao.getById('unknown'), isNull);
    });

    test('watchAll emits again after an insert', () async {
      final emissions = dao.watchAll().map((rows) => rows.length);
      final expectation = expectLater(emissions, emitsInOrder([0, 1]));
      await pumpEventQueue();

      await dao.insert(_serviceType());

      await expectation;
    });
  });
}
