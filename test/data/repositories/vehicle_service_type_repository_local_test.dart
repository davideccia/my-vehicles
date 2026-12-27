// Port of the Kotlin VehicleServiceTypeRepositoryTest, plus the unguarded
// delete kept from the Kotlin app (roadmap D4).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';

import 'result_helpers.dart';

const _type = VehicleServiceType(id: '', icon: 'build', label: 'Oil Change');

void main() {
  late AppDatabase db;
  late VehicleServiceTypeRepositoryLocal repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VehicleServiceTypeRepositoryLocal(database: db);
  });

  tearDown(() => db.close());

  group('VehicleServiceTypeRepository (Kotlin port)', () {
    test('create inserts a service type', () async {
      okValue(await repo.add(_type));

      expect(await repo.watchAll().first, hasLength(1));
    });

    test('read returns the inserted service type', () async {
      final added = okValue(await repo.add(_type));

      expect(await repo.watchAll().first, [added]);
      expect(added.label, 'Oil Change');
      expect(added.icon, 'build');
    });

    test('update changes the service type', () async {
      final added = okValue(await repo.add(_type));

      okValue(await repo.update(added.copyWith(label: 'Engine Oil')));

      expect((await repo.watchAll().first).single.label, 'Engine Oil');
    });

    test('delete removes the service type', () async {
      final added = okValue(await repo.add(_type));

      okValue(await repo.delete(added.id));

      expect(await repo.watchAll().first, isEmpty);
    });
  });

  test('add stores the type under a new id, ignoring its own', () async {
    final added = okValue(await repo.add(_type.copyWith(id: 'mine')));

    expect(added.id, isNot(anyOf('', 'mine')));
  });

  test('watchAll orders by label', () async {
    okValue(await repo.add(_type.copyWith(label: 'Tagliando')));
    okValue(await repo.add(_type.copyWith(label: 'Gomme')));

    expect(
      [for (final t in await repo.watchAll().first) t.label],
      ['Gomme', 'Tagliando'],
    );
  });

  test('delete is not guarded: a type used by a service is deleted', () async {
    final added = okValue(await repo.add(_type));
    await db.vehicleServiceDao.insert(
      VehicleServiceRow(
        id: 's1',
        vehicleId: 'v1',
        vehicleServiceTypeId: added.id,
        date: 0,
        amount: 10,
      ),
    );

    okValue(await repo.delete(added.id));

    expect(await repo.watchAll().first, isEmpty);
  });
}
