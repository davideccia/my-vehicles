// Port of the Kotlin VehicleServiceReminderDaoTest plus new checks.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/daos/vehicle_service_reminder_dao.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/interval_unit.dart';

VehicleServiceReminderRow _reminder({
  String id = 'rem1',
  String vehicleId = 'v1',
  int every = 10000,
}) => VehicleServiceReminderRow(
  id: id,
  vehicleId: vehicleId,
  vehicleServiceTypeId: 'st1',
  every: every,
  createdAt: 20000,
);

void main() {
  late AppDatabase db;
  late VehicleServiceReminderDao dao;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.vehicleServiceReminderDao;
    // Prerequisites of the Kotlin test (no foreign keys enforce them).
    await db.vehicleDao.insert(
      const VehicleRow(
        id: 'v1',
        plateNumber: 'AA000AA',
        brand: 'Fiat',
        model: '500',
        year: 2020,
        fuelType: FuelType.petrol,
        fuelUnit: FuelUnit.liters,
        color: '#4CAF50',
      ),
    );
    await db.vehicleServiceTypeDao.insert(
      const VehicleServiceTypeRow(
        id: 'st1',
        icon: 'build',
        label: 'Oil Change',
      ),
    );
  });

  tearDown(() => db.close());

  // Kotlin loads one refresh page of size 10 with no vehicle filter.
  Future<List<VehicleServiceReminderRow>> loadPage() =>
      dao.watchPage(limit: 10).first;

  group('VehicleServiceReminderDao (Kotlin port)', () {
    test('create inserts a reminder', () async {
      await dao.insert(_reminder());

      expect(await loadPage(), hasLength(1));
    });

    test('read returns the inserted reminder', () async {
      await dao.insert(_reminder());

      final result = await loadPage();
      expect(result[0].id, 'rem1');
      expect(result[0].every, 10000);
    });

    test('update changes the reminder', () async {
      await dao.insert(_reminder());

      await dao.replace(_reminder(every: 15000));

      expect((await loadPage())[0].every, 15000);
    });

    test('delete removes the reminder', () async {
      await dao.insert(_reminder());

      await dao.deleteById('rem1');

      expect(await loadPage(), isEmpty);
    });
  });

  group('cadences', () {
    for (final row in const [
      VehicleServiceReminderRow(
        id: 'km',
        vehicleId: 'v1',
        vehicleServiceTypeId: 'st1',
        every: 10000,
        createdAt: 20000,
      ),
      VehicleServiceReminderRow(
        id: 'time',
        vehicleId: 'v1',
        vehicleServiceTypeId: 'st1',
        intervalValue: 2,
        intervalUnit: IntervalUnit.years,
        createdAt: 20001,
      ),
      VehicleServiceReminderRow(
        id: 'both',
        vehicleId: 'v1',
        vehicleServiceTypeId: 'st1',
        every: 15000,
        intervalValue: 1,
        intervalUnit: IntervalUnit.years,
        createdAt: 20002,
      ),
    ]) {
      test('a ${row.id} reminder round-trips', () async {
        await dao.insert(row);

        expect(await loadPage(), [row]);
      });
    }

    test(
      'updateKeepingCreatedAt changes every column but created_at',
      () async {
        await dao.insert(_reminder());

        final updated = await dao.updateKeepingCreatedAt(
          const VehicleServiceReminderRow(
            id: 'rem1',
            vehicleId: 'v1',
            vehicleServiceTypeId: 'st2',
            intervalValue: 6,
            intervalUnit: IntervalUnit.months,
            createdAt: 99999,
          ),
        );

        expect(updated, isTrue);
        expect(await loadPage(), const [
          VehicleServiceReminderRow(
            id: 'rem1',
            vehicleId: 'v1',
            vehicleServiceTypeId: 'st2',
            intervalValue: 6,
            intervalUnit: IntervalUnit.months,
            createdAt: 20000,
          ),
        ]);
      },
    );

    test('updateKeepingCreatedAt of a missing id changes nothing', () async {
      expect(await dao.updateKeepingCreatedAt(_reminder()), isFalse);
      expect(await loadPage(), isEmpty);
    });
  });

  group('VehicleServiceReminderDao', () {
    setUp(() async {
      await dao.insert(_reminder(id: 'r3'));
      await dao.insert(_reminder(id: 'r1', vehicleId: 'v2'));
      await dao.insert(_reminder(id: 'r2'));
    });

    test('watchPage filters by vehicle, null meaning all', () async {
      final v1 = await dao.watchPage(vehicleId: 'v1', limit: 10).first;
      final v2 = await dao.watchPage(vehicleId: 'v2', limit: 10).first;

      expect(v1.map((r) => r.id), ['r2', 'r3']);
      expect(v2.map((r) => r.id), ['r1']);
      expect(await loadPage(), hasLength(3));
    });

    test('watchPage is ordered by id and grows with limit', () async {
      final first = await dao.watchPage(limit: 2).first;
      final grown = await dao.watchPage(limit: 3).first;

      expect(first.map((r) => r.id), ['r1', 'r2']);
      expect(grown.map((r) => r.id), ['r1', 'r2', 'r3']);
    });

    test('watchAll filters by vehicle', () async {
      expect(await dao.watchAll().first, hasLength(3));
      final v2 = await dao.watchAll(vehicleId: 'v2').first;
      expect(v2.map((r) => r.id), ['r1']);
    });

    test('countByVehicleId counts only that vehicle', () async {
      expect(await dao.countByVehicleId('v1'), 2);
      expect(await dao.countByVehicleId('v2'), 1);
      expect(await dao.countByVehicleId('none'), 0);
    });

    test('countByServiceTypeId counts only that type', () async {
      await dao.insert(
        const VehicleServiceReminderRow(
          id: 'r4',
          vehicleId: 'v1',
          vehicleServiceTypeId: 'st2',
          every: 5000,
          createdAt: 20000,
        ),
      );
      expect(await dao.countByServiceTypeId('st1'), 3);
      expect(await dao.countByServiceTypeId('st2'), 1);
      expect(await dao.countByServiceTypeId('none'), 0);
    });

    test('watchPage emits again after an insert', () async {
      final emissions = dao
          .watchPage(vehicleId: 'v2', limit: 10)
          .map((rows) => rows.length);
      final expectation = expectLater(emissions, emitsInOrder([1, 2]));
      await pumpEventQueue();

      await dao.insert(_reminder(id: 'r4', vehicleId: 'v2'));

      await expectation;
    });
  });
}
