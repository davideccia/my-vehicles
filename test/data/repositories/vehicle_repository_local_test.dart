// Port of the Kotlin VehicleRepositoryTest, plus the delete guard and
// duplicate-plate mapping and the row <-> model mapping.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/delete_vehicle_error.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/save_vehicle_error.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';

import 'result_helpers.dart';

Vehicle _vehicle({
  String plateNumber = 'AA000AA',
  String brand = 'Fiat',
  String model = '500',
}) => Vehicle(
  id: '',
  plateNumber: plateNumber,
  brand: brand,
  model: model,
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
);

void main() {
  late AppDatabase db;
  late VehicleRepositoryLocal repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = VehicleRepositoryLocal(database: db);
  });

  tearDown(() => db.close());

  group('VehicleRepository (Kotlin port)', () {
    test('create inserts a vehicle', () async {
      okValue(await repo.add(_vehicle()));

      expect(await repo.watchAll().first, hasLength(1));
    });

    test('read returns the inserted vehicle', () async {
      final added = okValue(await repo.add(_vehicle()));

      final all = await repo.watchAll().first;
      expect(all, hasLength(1));
      expect(all.single.id, added.id);
    });

    test('update changes the vehicle', () async {
      final added = okValue(await repo.add(_vehicle()));

      okValue(await repo.update(added.copyWith(brand: 'Alfa Romeo')));

      expect((await repo.watchAll().first).single.brand, 'Alfa Romeo');
    });

    test('delete removes the vehicle', () async {
      final added = okValue(await repo.add(_vehicle()));

      okValue(await repo.delete(added.id));

      expect(await repo.watchAll().first, isEmpty);
    });

    test('getById returns the vehicle when it exists', () async {
      final added = okValue(await repo.add(_vehicle()));

      expect(okValue(await repo.getById(added.id)), added);
    });

    test('getById returns null when not found', () async {
      expect(okValue(await repo.getById('unknown')), isNull);
    });
  });

  group('add', () {
    test('stores the vehicle under a new UUID v4, ignoring its id', () async {
      final added = okValue(await repo.add(_vehicle().copyWith(id: 'mine')));

      expect(
        added.id,
        matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab]')),
      );
      expect(okValue(await repo.getById('mine')), isNull);
    });

    test('gives each vehicle a different id', () async {
      final a = okValue(await repo.add(_vehicle(plateNumber: 'A')));
      final b = okValue(await repo.add(_vehicle(plateNumber: 'B')));

      expect(a.id, isNot(b.id));
    });
  });

  group('mapping', () {
    test('round-trips every field, purchase date as a UTC day', () async {
      final vehicle = Vehicle(
        id: '',
        plateNumber: 'GG123GG',
        brand: 'Alfa Romeo',
        model: 'Giulia',
        year: 2019,
        fuelType: FuelType.diesel,
        fuelUnit: FuelUnit.liters,
        purchaseDate: DateTime.utc(2019, 6, 15),
        purchaseOdometer: 1200,
        color: '#2196F3',
      );

      final added = okValue(await repo.add(vehicle));

      expect(
        okValue(await repo.getById(added.id)),
        vehicle.copyWith(id: added.id),
      );
    });

    test('stores the purchase date as an epoch day', () async {
      final added = okValue(
        await repo.add(
          _vehicle().copyWith(purchaseDate: () => DateTime.utc(1970, 1, 11)),
        ),
      );

      expect((await db.vehicleDao.getById(added.id))!.purchaseDate, 10);
    });

    test('keeps null purchase date and odometer null', () async {
      final added = okValue(await repo.add(_vehicle()));

      final read = okValue(await repo.getById(added.id))!;
      expect(read.purchaseDate, isNull);
      expect(read.purchaseOdometer, isNull);
      expect(read.color, Vehicle.defaultColor);
    });
  });

  group('watchPage', () {
    test('returns the first limit vehicles by brand then model', () async {
      okValue(
        await repo.add(
          _vehicle(plateNumber: '1', brand: 'Fiat', model: 'Punto'),
        ),
      );
      okValue(
        await repo.add(
          _vehicle(plateNumber: '2', brand: 'Alfa', model: 'Giulia'),
        ),
      );
      okValue(
        await repo.add(_vehicle(plateNumber: '3', brand: 'Fiat', model: '500')),
      );

      final page = await repo.watchPage(limit: 2).first;

      expect([for (final v in page) v.plateNumber], ['2', '3']);
    });
  });

  group('save errors', () {
    test('add with a taken plate fails with DuplicatePlateError', () async {
      okValue(await repo.add(_vehicle()));

      final error = errorOf(await repo.add(_vehicle(brand: 'Other')));

      expect(error, isA<DuplicatePlateError>());
      expect(await repo.watchAll().first, hasLength(1));
    });

    test(
      'update to another vehicle\'s plate fails with DuplicatePlateError',
      () async {
        okValue(await repo.add(_vehicle(plateNumber: 'A')));
        final b = okValue(await repo.add(_vehicle(plateNumber: 'B')));

        final error = errorOf(await repo.update(b.copyWith(plateNumber: 'A')));

        expect(error, isA<DuplicatePlateError>());
      },
    );

    test('a duplicate plate from a background-isolate database is '
        'still DuplicatePlateError', () async {
      // The app's database runs in a background isolate, where drift wraps
      // the SqliteException in a DriftRemoteException. It is a second
      // database next to the setUp one, on purpose.
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(
        () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
      );
      final isolate = await DriftIsolate.spawn(NativeDatabase.memory);
      final remoteDb = AppDatabase(
        await isolate.connect(singleClientMode: true),
      );
      addTearDown(remoteDb.close);
      final remoteRepo = VehicleRepositoryLocal(database: remoteDb);
      okValue(await remoteRepo.add(_vehicle()));

      final error = errorOf(await remoteRepo.add(_vehicle()));

      expect(error, isA<DuplicatePlateError>());
    });

    test(
      'any other failure is UnknownSaveVehicleError with its cause',
      () async {
        final sameId = VehicleRepositoryLocal(database: db, newId: () => 'v1');
        okValue(await sameId.add(_vehicle(plateNumber: 'A')));

        final error = errorOf(await sameId.add(_vehicle(plateNumber: 'B')));

        expect(
          error,
          isA<UnknownSaveVehicleError>().having(
            (e) => e.cause,
            'cause',
            isA<SqliteException>(),
          ),
        );
      },
    );
  });

  group('delete guard', () {
    late String vehicleId;

    setUp(() async {
      vehicleId = okValue(await repo.add(_vehicle())).id;
    });

    Future<void> addRefuel() => db.vehicleRefuelDao.insert(
      VehicleRefuelRow(
        id: 'r1',
        vehicleId: vehicleId,
        date: 0,
        unitPrice: 1.8,
        liters: 40,
        totalPrice: 72,
      ),
    );
    Future<void> addService() => db.vehicleServiceDao.insert(
      VehicleServiceRow(
        id: 's1',
        vehicleId: vehicleId,
        vehicleServiceTypeId: 't1',
        date: 0,
        amount: 90,
      ),
    );
    Future<void> addReminder() => db.vehicleServiceReminderDao.insert(
      VehicleServiceReminderRow(
        id: 'm1',
        vehicleId: vehicleId,
        vehicleServiceTypeId: 't1',
        every: 10000,
        createdAt: 20000,
      ),
    );

    Future<void> expectBlocked(Matcher matcher) async {
      final error = errorOf(await repo.delete(vehicleId));
      expect(error, matcher);
      expect(okValue(await repo.getById(vehicleId)), isNotNull);
    }

    test('refuels block it first, even with services and reminders', () async {
      await addRefuel();
      await addService();
      await addReminder();

      await expectBlocked(isA<VehicleHasRefuelsError>());
    });

    test('services block it next, even with reminders', () async {
      await addService();
      await addReminder();

      await expectBlocked(isA<VehicleHasServicesError>());
    });

    test('reminders block it last', () async {
      await addReminder();

      await expectBlocked(isA<VehicleHasServiceRemindersError>());
    });

    test('records of another vehicle do not block it', () async {
      await db.vehicleRefuelDao.insert(
        const VehicleRefuelRow(
          id: 'r9',
          vehicleId: 'other',
          date: 0,
          unitPrice: 1,
          liters: 1,
          totalPrice: 1,
        ),
      );

      okValue(await repo.delete(vehicleId));

      expect(okValue(await repo.getById(vehicleId)), isNull);
    });
  });
}
