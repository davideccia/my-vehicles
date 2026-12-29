import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/reports_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_data.dart';

void main() {
  late AppDatabase db;
  late ReportsRepositoryLocal repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ReportsRepositoryLocal(database: db);
  });

  tearDown(() => db.close());

  Future<void> insertVehicle(String id) => db
      .into(db.vehicles)
      .insert(
        VehiclesCompanion.insert(
          id: id,
          plateNumber: 'P-$id',
          brand: 'Fiat',
          model: '500',
          year: 2020,
          fuelType: FuelType.petrol,
          fuelUnit: FuelUnit.liters,
          purchaseDate: const Value(20000),
          purchaseOdometer: const Value(100),
        ),
      );

  Future<void> insertRefuel(String id, int date) => db.vehicleRefuelDao.insert(
    VehicleRefuelRow(
      id: id,
      vehicleId: 'v1',
      date: date,
      unitPrice: 1.8,
      liters: 30,
      totalPrice: 54,
      tankStatus: 100,
      odometer: 1000,
    ),
  );

  Future<void> insertService(String id) => db.vehicleServiceDao.insert(
    VehicleServiceRow(
      id: id,
      vehicleId: 'v1',
      vehicleServiceTypeId: 't1',
      date: 20100,
      amount: 90,
    ),
  );

  Future<void> insertType(String id) => db.vehicleServiceTypeDao.insert(
    VehicleServiceTypeRow(id: id, icon: 'mdi-oil', label: 'Olio'),
  );

  Future<void> insertReminder(String id) => db.vehicleServiceReminderDao.insert(
    VehicleServiceReminderRow(
      id: id,
      vehicleId: 'v1',
      vehicleServiceTypeId: 't1',
      every: 10000,
      createdAt: 20000,
    ),
  );

  test('emits one snapshot of the five tables as domain models', () async {
    await insertVehicle('v1');
    await insertRefuel('r1', 20050);
    await insertService('s1');
    await insertType('t1');
    await insertReminder('m1');

    final data = await repo.watchReportData().first;

    expect(data.vehicles.single.id, 'v1');
    expect(data.vehicles.single.purchaseDate, DateTime.utc(2024, 10, 4));
    expect(data.refuels.single.date, DateTime.utc(2024, 11, 23));
    expect(data.refuels.single.tankStatus, 100);
    expect(data.services.single.amount, 90);
    expect(data.serviceTypes.single.label, 'Olio');
    expect(data.reminders.single.every, 10000);
  });

  test('refuels come in chronological order', () async {
    await insertVehicle('v1');
    await insertRefuel('b', 20050);
    await insertRefuel('a', 20060);
    await insertRefuel('c', 20040);

    final data = await repo.watchReportData().first;

    expect(data.refuels.map((r) => r.id), ['c', 'b', 'a']);
  });

  test('re-emits after an insert in any of the five tables', () async {
    final snapshots = <ReportData>[];
    final subscription = repo.watchReportData().listen(snapshots.add);
    addTearDown(subscription.cancel);

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await pumpEventQueue();
      }
    }

    await settle();
    expect(snapshots, isNotEmpty);
    expect(snapshots.last.vehicles, isEmpty);

    await insertVehicle('v1');
    await settle();
    expect(snapshots.last.vehicles, hasLength(1));

    await insertRefuel('r1', 20050);
    await settle();
    expect(snapshots.last.refuels, hasLength(1));

    await insertService('s1');
    await settle();
    expect(snapshots.last.services, hasLength(1));

    await insertType('t1');
    await settle();
    expect(snapshots.last.serviceTypes, hasLength(1));

    await insertReminder('m1');
    await settle();
    expect(snapshots.last.reminders, hasLength(1));
  });
}
