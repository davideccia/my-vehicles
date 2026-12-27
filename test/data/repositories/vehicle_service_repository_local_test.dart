// Port of the Kotlin VehicleServiceRepositoryTest, plus paging, the
// per-vehicle streams and the row <-> model mapping.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/service_type_last_service.dart';
import 'package:my_vehicles/domain/models/vehicle_count.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';

import 'result_helpers.dart';

VehicleService _service({
  String vehicleId = 'v1',
  DateTime? date,
  double amount = 89.5,
  int? odometer = 20000,
}) => VehicleService(
  id: '',
  vehicleId: vehicleId,
  vehicleServiceTypeId: 'st1',
  date: date ?? DateTime.utc(2024, 3, 10),
  amount: amount,
  odometer: odometer,
);

void main() {
  late AppDatabase db;
  late VehicleServiceRepositoryLocal repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VehicleServiceRepositoryLocal(database: db);
  });

  tearDown(() => db.close());

  Future<List<VehicleService>> all() => repo.watchPage(limit: 100).first;

  group('VehicleServiceRepository (Kotlin port)', () {
    test('create inserts a service', () async {
      okValue(await repo.add(_service()));

      expect(await all(), hasLength(1));
    });

    test('read: the count includes the inserted service', () async {
      okValue(await repo.add(_service()));

      expect(await repo.watchCountByVehicle().first, [
        const VehicleCount(vehicleId: 'v1', count: 1),
      ]);
    });

    test('update changes the service', () async {
      final added = okValue(await repo.add(_service()));

      okValue(await repo.update(added.copyWith(amount: 120)));

      expect((await all()).single.amount, 120);
    });

    test('delete removes the service', () async {
      final added = okValue(await repo.add(_service()));

      okValue(await repo.delete(added.id));

      expect(await all(), isEmpty);
    });

    test('getMaxOdometerForVehicle returns the highest odometer', () async {
      okValue(await repo.add(_service(odometer: 25000)));
      okValue(await repo.add(_service(odometer: 20000)));
      okValue(await repo.add(_service(vehicleId: 'v2', odometer: 90000)));

      expect(okValue(await repo.getMaxOdometerForVehicle('v1')), 25000);
    });

    test('getMaxOdometerForVehicle returns null when none is set', () async {
      expect(okValue(await repo.getMaxOdometerForVehicle('v1')), isNull);
    });
  });

  test('add stores the service under a new id, ignoring its own', () async {
    final added = okValue(await repo.add(_service().copyWith(id: 'mine')));

    expect(added.id, isNot(anyOf('', 'mine')));
    expect((await all()).single, added);
  });

  test('round-trips every field, nulls included', () async {
    final full = okValue(
      await repo.add(
        _service().copyWith(place: () => 'Officina', notes: () => 'Filtri'),
      ),
    );
    final bare = okValue(
      await repo.add(_service(date: DateTime.utc(2023), odometer: null)),
    );

    expect(await all(), [full, bare]);
    expect(bare.place, isNull);
  });

  test('watchPage filters by vehicle, newest first, up to limit', () async {
    okValue(await repo.add(_service(date: DateTime.utc(2024, 1, 1))));
    okValue(await repo.add(_service(date: DateTime.utc(2024, 3, 1))));
    okValue(await repo.add(_service(date: DateTime.utc(2024, 2, 1))));
    okValue(
      await repo.add(_service(vehicleId: 'v2', date: DateTime.utc(2025))),
    );

    final page = await repo.watchPage(vehicleId: 'v1', limit: 2).first;

    expect(
      [for (final s in page) s.date],
      [DateTime.utc(2024, 3, 1), DateTime.utc(2024, 2, 1)],
    );
  });

  test('watchMaxOdometerByVehicle reports each vehicle\'s maximum', () async {
    okValue(await repo.add(_service(odometer: 25000)));
    okValue(await repo.add(_service(vehicleId: 'v2', odometer: 5000)));

    expect(
      await repo.watchMaxOdometerByVehicle().first,
      unorderedEquals([
        const VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 25000),
        const VehicleMaxOdometer(vehicleId: 'v2', maxOdometer: 5000),
      ]),
    );
  });

  test('watchLastServiceByVehicleAndType reports the latest service', () async {
    okValue(await repo.add(_service(date: DateTime.utc(2023), amount: 50)));
    okValue(
      await repo.add(
        _service(
          date: DateTime.utc(2024, 3, 10),
          amount: 89.5,
          odometer: 20000,
        ),
      ),
    );

    expect(await repo.watchLastServiceByVehicleAndType().first, [
      ServiceTypeLastService(
        vehicleId: 'v1',
        vehicleServiceTypeId: 'st1',
        lastOdometer: 20000,
        lastDate: DateTime.utc(2024, 3, 10),
        lastAmount: 89.5,
      ),
    ]);
  });
}
