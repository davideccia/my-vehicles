// Port of the Kotlin VehicleRefuelRepositoryTest, plus paging and the
// row <-> model mapping.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/vehicle_count.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';

import 'result_helpers.dart';

VehicleRefuel _refuel({
  String vehicleId = 'v1',
  DateTime? date,
  int? odometer = 10000,
}) => VehicleRefuel(
  id: '',
  vehicleId: vehicleId,
  date: date ?? DateTime.utc(2024, 1, 15),
  unitPrice: 1.85,
  liters: 40,
  totalPrice: 74,
  tankStatus: 100,
  odometer: odometer,
);

void main() {
  late AppDatabase db;
  late VehicleRefuelRepositoryLocal repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VehicleRefuelRepositoryLocal(database: db);
  });

  tearDown(() => db.close());

  Future<List<VehicleRefuel>> all() => repo.watchPage(limit: 100).first;

  group('VehicleRefuelRepository (Kotlin port)', () {
    test('create inserts a refuel', () async {
      okValue(await repo.add(_refuel()));

      expect(await all(), hasLength(1));
    });

    test('read: the count includes the inserted refuel', () async {
      okValue(await repo.add(_refuel()));

      expect(await repo.watchCountByVehicle().first, [
        const VehicleCount(vehicleId: 'v1', count: 1),
      ]);
    });

    test('update changes the refuel', () async {
      final added = okValue(await repo.add(_refuel()));

      okValue(await repo.update(added.copyWith(liters: 55)));

      expect((await all()).single.liters, 55);
    });

    test('delete removes the refuel', () async {
      final added = okValue(await repo.add(_refuel()));

      okValue(await repo.delete(added.id));

      expect(await all(), isEmpty);
    });

    test('getMaxOdometerForVehicle returns the highest odometer', () async {
      okValue(await repo.add(_refuel(odometer: 12000)));
      okValue(await repo.add(_refuel(odometer: 11000)));
      okValue(await repo.add(_refuel(odometer: null)));
      okValue(await repo.add(_refuel(vehicleId: 'v2', odometer: 99000)));

      expect(okValue(await repo.getMaxOdometerForVehicle('v1')), 12000);
    });

    test('getMaxOdometerForVehicle returns null when none is set', () async {
      okValue(await repo.add(_refuel(odometer: null)));

      expect(okValue(await repo.getMaxOdometerForVehicle('v1')), isNull);
    });
  });

  test('add stores the refuel under a new id, ignoring its own', () async {
    final added = okValue(await repo.add(_refuel().copyWith(id: 'mine')));

    expect(added.id, isNot(anyOf('', 'mine')));
    expect((await all()).single, added);
  });

  test('round-trips every field, date as a UTC day', () async {
    final added = okValue(
      await repo.add(_refuel().copyWith(place: () => 'Eni')),
    );

    final read = (await all()).single;
    expect(read, added);
    expect(read.date, DateTime.utc(2024, 1, 15));
    expect(read.place, 'Eni');
  });

  test('keeps null tank status, place and odometer null', () async {
    final refuel = VehicleRefuel(
      id: '',
      vehicleId: 'v1',
      date: DateTime.utc(2024, 2, 29),
      unitPrice: 1.7,
      liters: 30,
      totalPrice: 51,
    );
    final added = okValue(await repo.add(refuel));

    expect((await all()).single, added);
  });

  test('watchPage filters by vehicle, newest first, up to limit', () async {
    okValue(await repo.add(_refuel(date: DateTime.utc(2024, 1, 1))));
    okValue(await repo.add(_refuel(date: DateTime.utc(2024, 3, 1))));
    okValue(await repo.add(_refuel(date: DateTime.utc(2024, 2, 1))));
    okValue(await repo.add(_refuel(vehicleId: 'v2', date: DateTime.utc(2025))));

    final page = await repo.watchPage(vehicleId: 'v1', limit: 2).first;

    expect(
      [for (final r in page) r.date],
      [DateTime.utc(2024, 3, 1), DateTime.utc(2024, 2, 1)],
    );
  });

  test('watchMaxOdometerByVehicle reports each vehicle\'s maximum', () async {
    okValue(await repo.add(_refuel(odometer: 12000)));
    okValue(await repo.add(_refuel(vehicleId: 'v2', odometer: 5000)));

    expect(
      await repo.watchMaxOdometerByVehicle().first,
      unorderedEquals([
        const VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 12000),
        const VehicleMaxOdometer(vehicleId: 'v2', maxOdometer: 5000),
      ]),
    );
  });
}
