// Port of the Kotlin VehicleServiceTypeRepositoryTest, plus the delete guard
// that deliberately deviates from the Kotlin app (roadmap D4).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/delete_service_type_error.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/utils/result.dart';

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

  group('D4 deviation: delete is guarded (Kotlin deletes unconditionally)', () {
    late VehicleServiceType type;

    Future<void> addService() => db.vehicleServiceDao.insert(
      VehicleServiceRow(
        id: 's1',
        vehicleId: 'v1',
        vehicleServiceTypeId: type.id,
        date: 0,
        amount: 10,
      ),
    );

    Future<void> addReminder() => db.vehicleServiceReminderDao.insert(
      VehicleServiceReminderRow(
        id: 'r1',
        vehicleId: 'v1',
        vehicleServiceTypeId: type.id,
        every: 10000,
      ),
    );

    Future<DeleteServiceTypeError> deleteError() async {
      final result = await repo.delete(type.id);
      expect(result, isA<Error<void>>());
      return (result as Error<void>).error as DeleteServiceTypeError;
    }

    setUp(() async => type = okValue(await repo.add(_type)));

    test('D4 deviation: a type used by a service is not deleted', () async {
      await addService();

      expect(await deleteError(), isA<ServiceTypeHasServicesError>());
      expect(await repo.watchAll().first, [type]);
    });

    test('D4 deviation: a type used by a reminder is not deleted', () async {
      await addReminder();

      expect(await deleteError(), isA<ServiceTypeHasServiceRemindersError>());
      expect(await repo.watchAll().first, [type]);
    });

    test('D4 deviation: services are reported before reminders', () async {
      await addService();
      await addReminder();

      expect(await deleteError(), isA<ServiceTypeHasServicesError>());
    });

    test('D4 deviation: records of other types do not block', () async {
      final other = okValue(await repo.add(_type.copyWith(label: 'Gomme')));
      await addService();
      await addReminder();

      okValue(await repo.delete(other.id));

      expect(await repo.watchAll().first, [type]);
    });
  });
}
