// Guards the v7 layout: the v6 layout of the Kotlin app plus the time-based
// columns of `vehicle_service_reminders`. Table and column names are the keys
// of the backup JSON, so any drift change that renames, retypes or drops one
// must fail here.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/interval_unit.dart';

/// One column as `PRAGMA table_info` reports it.
typedef Col = ({String type, bool notNull, bool pk, String? dflt});

Col _req(String type, {bool pk = false}) =>
    (type: type, notNull: true, pk: pk, dflt: null);
Col _opt(String type) => (type: type, notNull: false, pk: false, dflt: null);

/// The v7 layout, column order included.
final Map<String, Map<String, Col>> _v7 = {
  'vehicles': {
    'id': _req('TEXT', pk: true),
    'plate_number': _req('TEXT'),
    'brand': _req('TEXT'),
    'model': _req('TEXT'),
    'year': _req('INTEGER'),
    'fuel_type': _req('TEXT'),
    'fuel_unit': _req('TEXT'),
    'purchase_date': _opt('INTEGER'),
    'purchase_odometer': _opt('INTEGER'),
    'color': (type: 'TEXT', notNull: true, pk: false, dflt: "'#4CAF50'"),
  },
  'vehicle_refuels': {
    'id': _req('TEXT', pk: true),
    'vehicle_id': _req('TEXT'),
    'date': _req('INTEGER'),
    'unit_price': _req('REAL'),
    'liters': _req('REAL'),
    'total_price': _req('REAL'),
    'tank_status': _opt('INTEGER'),
    'place': _opt('TEXT'),
    'odometer': _opt('INTEGER'),
  },
  'vehicle_service_types': {
    'id': _req('TEXT', pk: true),
    'icon': _req('TEXT'),
    'label': _req('TEXT'),
  },
  'vehicle_services': {
    'id': _req('TEXT', pk: true),
    'vehicle_id': _req('TEXT'),
    'vehicle_service_type_id': _req('TEXT'),
    'date': _req('INTEGER'),
    'amount': _req('REAL'),
    'place': _opt('TEXT'),
    'notes': _opt('TEXT'),
    'odometer': _opt('INTEGER'),
  },
  'vehicle_service_reminders': {
    'id': _req('TEXT', pk: true),
    'vehicle_id': _req('TEXT'),
    'vehicle_service_type_id': _req('TEXT'),
    'every': _opt('INTEGER'),
    'interval_value': _opt('INTEGER'),
    'interval_unit': _opt('TEXT'),
    'created_at': _req('INTEGER'),
  },
};

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<List<QueryRow>> query(String sql) => db.customSelect(sql).get();

  test('backup schema version is 7, drift schema is 2', () {
    expect(kBackupSchemaVersion, 7);
    expect(db.schemaVersion, 2);
  });

  test('creates exactly the five v7 tables', () async {
    final rows = await query(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' ORDER BY name",
    );
    expect(rows.map((r) => r.read<String>('name')), unorderedEquals(_v7.keys));
  });

  for (final MapEntry(key: table, value: columns) in _v7.entries) {
    test('$table has the v7 columns', () async {
      final rows = await query('PRAGMA table_info($table)');
      final actual = {
        for (final r in rows)
          r.read<String>('name'): (
            type: r.read<String>('type'),
            notNull: r.read<int>('notnull') == 1,
            pk: r.read<int>('pk') > 0,
            dflt: r.readNullable<String>('dflt_value'),
          ),
      };
      expect(actual.keys.toList(), columns.keys.toList());
      expect(actual, columns);
    });

    test('$table has no foreign keys', () async {
      expect(await query('PRAGMA foreign_key_list($table)'), isEmpty);
    });
  }

  test('the only explicit index is the unique plate number index', () async {
    final rows = await query(
      "SELECT name, tbl_name FROM sqlite_master WHERE type = 'index' "
      "AND name NOT LIKE 'sqlite_autoindex_%'",
    );
    expect(
      rows.map((r) => (r.read<String>('name'), r.read<String>('tbl_name'))),
      [('index_vehicles_plate_number', 'vehicles')],
    );

    final info = await query('PRAGMA index_list(vehicles)');
    final plate = info.singleWhere(
      (r) => r.read<String>('name') == 'index_vehicles_plate_number',
    );
    expect(plate.read<int>('unique'), 1);

    final cols = await query('PRAGMA index_info(index_vehicles_plate_number)');
    expect(cols.map((r) => r.read<String>('name')), ['plate_number']);
  });

  test('enums are stored as their wire names', () async {
    await db
        .into(db.vehicles)
        .insert(
          VehiclesCompanion.insert(
            id: 'v1',
            plateNumber: 'AA123BB',
            brand: 'Fiat',
            model: 'Panda',
            year: 2020,
            fuelType: FuelType.diesel,
            fuelUnit: FuelUnit.liters,
          ),
        );
    final row = (await query(
      'SELECT fuel_type, fuel_unit, color FROM vehicles',
    )).single;
    expect(row.read<String>('fuel_type'), 'DIESEL');
    expect(row.read<String>('fuel_unit'), 'LITERS');
    expect(row.read<String>('color'), '#4CAF50');

    final vehicle = await db.select(db.vehicles).getSingle();
    expect(vehicle.fuelType, FuelType.diesel);
    expect(vehicle.toJson(), containsPair('fuel_type', 'DIESEL'));
    expect(vehicle.toJson(), containsPair('plate_number', 'AA123BB'));
  });

  test('the reminder interval unit is stored as its wire name', () async {
    await db
        .into(db.vehicleServiceReminders)
        .insert(
          VehicleServiceRemindersCompanion.insert(
            id: 'rem1',
            vehicleId: 'v1',
            vehicleServiceTypeId: 'st1',
            intervalValue: const Value(2),
            intervalUnit: const Value(IntervalUnit.years),
            createdAt: 20816,
          ),
        );
    final row = (await query(
      'SELECT every, interval_value, interval_unit, created_at '
      'FROM vehicle_service_reminders',
    )).single;
    expect(row.readNullable<int>('every'), isNull);
    expect(row.read<int>('interval_value'), 2);
    expect(row.read<String>('interval_unit'), 'YEARS');
    expect(row.read<int>('created_at'), 20816);

    final reminder = await db.select(db.vehicleServiceReminders).getSingle();
    expect(reminder.intervalUnit, IntervalUnit.years);
  });

  test('a duplicate plate number is rejected', () async {
    VehiclesCompanion vehicle(String id) => VehiclesCompanion.insert(
      id: id,
      plateNumber: 'AA123BB',
      brand: 'Fiat',
      model: 'Panda',
      year: 2020,
      fuelType: FuelType.petrol,
      fuelUnit: FuelUnit.liters,
    );
    await db.into(db.vehicles).insert(vehicle('v1'));
    await expectLater(
      db.into(db.vehicles).insert(vehicle('v2')),
      throwsA(isA<SqliteException>()),
    );
  });

  test('every DAO is reachable from the database', () {
    expect(db.vehicleDao.vehicles, same(db.vehicles));
    expect(db.vehicleRefuelDao.vehicleRefuels, same(db.vehicleRefuels));
    expect(db.vehicleRefuelDao.vehicles, same(db.vehicles));
    expect(db.vehicleServiceDao.vehicleServices, same(db.vehicleServices));
    expect(
      db.vehicleServiceTypeDao.vehicleServiceTypes,
      same(db.vehicleServiceTypes),
    );
    expect(
      db.vehicleServiceReminderDao.vehicleServiceReminders,
      same(db.vehicleServiceReminders),
    );
  });
}
