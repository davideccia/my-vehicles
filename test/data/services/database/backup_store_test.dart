import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/backup_store.dart';

Map<BackupTable, BackupRows> _backup({
  BackupRows types = const [],
  BackupRows vehicles = const [],
  BackupRows refuels = const [],
  BackupRows services = const [],
  BackupRows reminders = const [],
}) => {
  BackupTable.vehicles: vehicles,
  BackupTable.vehicleRefuels: refuels,
  BackupTable.vehicleServices: services,
  BackupTable.vehicleServiceTypes: types,
  BackupTable.vehicleServiceReminders: reminders,
};

Map<String, Object?> _vehicle(String id, String plate) => {
  'id': id,
  'plate_number': plate,
  'brand': 'Fiat',
  'model': 'Punto',
  'year': 2019,
  'fuel_type': 'DIESEL',
  'fuel_unit': 'LITERS',
  'color': '#FF0000',
};

Map<String, Object?> _refuel(String id, String vehicleId) => {
  'id': id,
  'vehicle_id': vehicleId,
  'date': 19737,
  'unit_price': 1.85,
  'liters': 40.0,
  'total_price': 74.0,
  'tank_status': 100,
  'odometer': 10000,
};

Map<String, Object?> _type(String id) => {
  'id': id,
  'icon': 'mdi-car-wrench',
  'label': 'Tagliando',
};

Map<String, Object?> _service(String id, String vehicleId) => {
  'id': id,
  'vehicle_id': vehicleId,
  'vehicle_service_type_id': 'st1',
  'date': 19792,
  'amount': 150.0,
  'place': 'Officina',
};

Map<String, Object?> _reminder(String id, String vehicleId) => {
  'id': id,
  'vehicle_id': vehicleId,
  'vehicle_service_type_id': 'st1',
  'every': 10000,
  'interval_value': null,
  'interval_unit': null,
  'created_at': 20000,
};

const _today = 20816;

/// A complete backup of one vehicle and everything it references.
Map<BackupTable, BackupRows> _fullBackup(String vehicleId, String plate) =>
    _backup(
      types: [_type('st1')],
      vehicles: [_vehicle(vehicleId, plate)],
      refuels: [_refuel('r-$vehicleId', vehicleId)],
      services: [_service('s-$vehicleId', vehicleId)],
      reminders: [_reminder('rem-$vehicleId', vehicleId)],
    );

void main() {
  late AppDatabase db;
  late BackupStore store;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = BackupStore(db, today: () => _today);
  });

  tearDown(() => db.close());

  test('BackupTable lists the tables in upload order with SQL names', () {
    expect(BackupTable.values.map((t) => t.tableName), [
      'vehicles',
      'vehicle_refuels',
      'vehicle_services',
      'vehicle_service_types',
      'vehicle_service_reminders',
    ]);
  });

  test('readAll of an empty database has all five tables, empty', () async {
    expect(await store.readAll(), _backup());
  });

  test('restoreAll then readAll returns the same rows', () async {
    final backup = _fullBackup('v1', 'AA123BB');

    final count = await store.restoreAll(backup);

    expect(count, 5);
    expect(await store.readAll(), backup);
  });

  test('restoreAll round-trips time-only and mixed reminders', () async {
    final backup = _backup(
      reminders: [
        {
          ..._reminder('time', 'v1'),
          'every': null,
          'interval_value': 2,
          'interval_unit': 'YEARS',
        },
        {
          ..._reminder('mixed', 'v1'),
          'interval_value': 1,
          'interval_unit': 'YEARS',
        },
      ],
    );

    await store.restoreAll(backup);

    expect(await store.readAll(), backup);
  });

  test('restoreAll gives v6 reminders (no created_at) today', () async {
    await store.restoreAll(
      _backup(
        reminders: [
          {
            'id': 'rem',
            'vehicle_id': 'v1',
            'vehicle_service_type_id': 'st1',
            'every': 10000,
          },
        ],
      ),
    );

    final reminder =
        (await store.readAll())[BackupTable.vehicleServiceReminders]!.single;
    expect(reminder, {..._reminder('rem', 'v1'), 'created_at': _today});
  });

  test('restoreAll accepts Gson-style integer-valued doubles', () async {
    final backup = _backup(
      refuels: [
        {..._refuel('r1', 'v1'), 'liters': 40, 'total_price': 74},
      ],
    );

    await store.restoreAll(backup);

    final refuel = (await store.readAll())[BackupTable.vehicleRefuels]!.single;
    expect(refuel['liters'], 40.0);
    expect(refuel['total_price'], 74.0);
  });

  test('restoreAll wipes the previous rows of every table', () async {
    await store.restoreAll(_fullBackup('old', 'OLD000'));
    final backup = _backup(vehicles: [_vehicle('new', 'NEW000')]);

    final count = await store.restoreAll(backup);

    expect(count, 1);
    expect(await store.readAll(), backup);
  });

  test('restoreAll treats a missing table as empty', () async {
    await store.restoreAll(_fullBackup('old', 'OLD000'));

    final count = await store.restoreAll({
      BackupTable.vehicles: [_vehicle('new', 'NEW000')],
    });

    expect(count, 1);
    final after = await store.readAll();
    expect(after[BackupTable.vehicleRefuels], isEmpty);
    expect(after[BackupTable.vehicleServiceTypes], isEmpty);
  });

  test('restoreAll replaces duplicate ids within a backup (REPLACE)', () async {
    final count = await store.restoreAll(
      _backup(vehicles: [_vehicle('v1', 'AA111AA'), _vehicle('v1', 'BB222BB')]),
    );

    expect(count, 2);
    final vehicles = (await store.readAll())[BackupTable.vehicles]!;
    expect(vehicles, [_vehicle('v1', 'BB222BB')]);
  });

  test('a failing insert rolls everything back, old data kept', () async {
    final old = _fullBackup('old', 'OLD000');
    await store.restoreAll(old);
    // Make SQLite reject one insert, after the deletes and earlier inserts.
    await db.customStatement(
      'CREATE TRIGGER fail_insert BEFORE INSERT ON vehicle_services '
      "WHEN NEW.id = 'boom' BEGIN SELECT RAISE(ABORT, 'boom'); END",
    );

    final restore = store.restoreAll(
      _backup(
        types: [_type('st2')],
        vehicles: [_vehicle('new', 'NEW000')],
        services: [_service('boom', 'new')],
      ),
    );

    await expectLater(restore, throwsA(isA<SqliteException>()));
    expect(await store.readAll(), old);
  });

  test('an invalid row fails with FormatException before any change', () async {
    final old = _fullBackup('old', 'OLD000');
    await store.restoreAll(old);

    final restore = store.restoreAll(
      _backup(
        vehicles: [_vehicle('new', 'NEW000')],
        reminders: [
          {..._reminder('rem', 'new')}..remove('every'),
        ],
      ),
    );

    await expectLater(restore, throwsFormatException);
    expect(await store.readAll(), old);
  });
}
