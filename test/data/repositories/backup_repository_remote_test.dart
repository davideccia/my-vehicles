import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_vehicles/data/repositories/backup_repository_remote.dart';
import 'package:my_vehicles/data/services/backup/backup_api.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/backup_store.dart';
import 'package:my_vehicles/domain/models/backup_endpoint.dart';
import 'package:my_vehicles/domain/models/backup_error.dart';
import 'package:my_vehicles/domain/models/dashboard_stats.dart';

import 'result_helpers.dart';

const _endpoint = BackupEndpoint(url: 'http://nas.local:3000', apiKey: 'k');

const _tables = [
  'vehicles',
  'vehicle_refuels',
  'vehicle_services',
  'vehicle_service_types',
  'vehicle_service_reminders',
];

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

/// One vehicle and everything it references, keyed by table name.
Map<String, List<Map<String, Object?>>> _dataset(String id, String plate) => {
  'vehicles': [_vehicle(id, plate)],
  'vehicle_refuels': [_refuel('r-$id', id), _refuel('r2-$id', id)],
  'vehicle_services': [_service('s-$id', id)],
  'vehicle_service_types': [_type('st1')],
  'vehicle_service_reminders': [_reminder('rem-$id', id)],
};

/// The backup agent as `MockClient` sees it: stores uploaded tables,
/// serves them back, and fails the paths listed in [failures].
class _FakeAgent {
  final tables = <String, List<Object?>>{};
  final requests = <http.Request>[];
  final failures = <String, int>{};

  late final client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    if (failures[path] case final status?) {
      return http.Response('{"error":"x"}', status);
    }
    switch ((request.method, request.url.pathSegments)) {
      case ('GET', ['ping']):
        return _json({'status': 'ok', 'timestamp': 't'});
      case ('GET', ['dashboard', 'stats']):
        return _json({
          'data': {
            'vehicles': 1,
            'refuels': 2,
            'services': 3,
            'service_types': 4,
            'service_reminders': 5,
          },
        });
      case ('POST', ['backup', final table]):
        final body = jsonDecode(request.body) as Map<String, Object?>;
        final rows = body['data']! as List<Object?>;
        tables[table] = rows;
        return _json({'upserted_count': rows.length, 'deleted_count': 0}, 201);
      case ('GET', ['backup', final table]):
        return _json({'version': '7', 'data': tables[table] ?? []});
    }
    return http.Response('', 404);
  });

  static http.Response _json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);

  List<String> get calls => [
    for (final r in requests) '${r.method} ${r.url.path}',
  ];
}

void main() {
  late AppDatabase db;
  late BackupStore store;
  late _FakeAgent agent;
  late BackupRepositoryRemote repository;

  Future<void> seedLocal(Map<String, List<Map<String, Object?>>> data) =>
      store.restoreAll({
        for (final table in BackupTable.values)
          table: data[table.tableName] ?? const [],
      });

  Future<Map<String, List<Map<String, Object?>>>> readLocal() async => {
    for (final MapEntry(:key, :value) in (await store.readAll()).entries)
      key.tableName: value,
  };

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = BackupStore(db);
    agent = _FakeAgent();
    repository = BackupRepositoryRemote(
      api: BackupApi(client: agent.client, schemaVersion: 7),
      store: store,
    );
  });

  tearDown(() => db.close());

  test('ping returns the server timestamp', () async {
    expect(okValue(await repository.ping(_endpoint)), 't');
    expect(agent.calls, ['GET /ping']);
  });

  test('dashboardStats returns the remote counts', () async {
    expect(
      okValue(await repository.dashboardStats(_endpoint)),
      const DashboardStats(
        vehicles: 1,
        refuels: 2,
        services: 3,
        serviceTypes: 4,
        serviceReminders: 5,
      ),
    );
  });

  group('backup', () {
    test('posts the five tables in order and sums upserted_count', () async {
      await seedLocal(_dataset('v1', 'AA123BB'));

      final count = okValue(await repository.backup(_endpoint));

      expect(count, 6);
      expect(agent.calls, [for (final t in _tables) 'POST /backup/$t']);
      expect(agent.tables, _dataset('v1', 'AA123BB'));
      for (final request in agent.requests) {
        expect(jsonDecode(request.body), containsPair('version', '7'));
      }
    });

    test('an empty table is sent as an empty data array', () async {
      final count = okValue(await repository.backup(_endpoint));

      expect(count, 0);
      expect(agent.tables, {for (final t in _tables) t: <Object?>[]});
    });

    test('stops at the first failing table', () async {
      await seedLocal(_dataset('v1', 'AA123BB'));
      agent.failures['/backup/vehicle_refuels'] = 500;

      final result = await repository.backup(_endpoint);

      expect(errorOf(result), const BackupServerError(500));
      expect(agent.calls, [
        'POST /backup/vehicles',
        'POST /backup/vehicle_refuels',
      ]);
    });
  });

  group('restore', () {
    test('downloads the five tables, then replaces the local data', () async {
      await seedLocal(_dataset('old', 'OLD000'));
      agent.tables.addAll(_dataset('new', 'NEW000'));

      final count = okValue(await repository.restore(_endpoint));

      expect(count, 6);
      expect(agent.calls, [for (final t in _tables) 'GET /backup/$t']);
      expect(await readLocal(), _dataset('new', 'NEW000'));
    });

    test('a download failure leaves the local data untouched', () async {
      await seedLocal(_dataset('old', 'OLD000'));
      agent.tables.addAll(_dataset('new', 'NEW000'));
      agent.failures['/backup/vehicle_service_reminders'] = 409;

      final result = await repository.restore(_endpoint);

      expect(errorOf(result), const BackupVersionMismatch());
      expect(await readLocal(), _dataset('old', 'OLD000'));
    });

    test('a database failure mid-way rolls everything back', () async {
      await seedLocal(_dataset('old', 'OLD000'));
      agent.tables.addAll(_dataset('new', 'NEW000'));
      await db.customStatement(
        'CREATE TRIGGER fail_insert BEFORE INSERT ON vehicle_services '
        "WHEN NEW.id = 's-new' BEGIN SELECT RAISE(ABORT, 'boom'); END",
      );

      final result = await repository.restore(_endpoint);

      expect(errorOf(result), isA<SqliteException>());
      expect(await readLocal(), _dataset('old', 'OLD000'));
    });

    test('an invalid remote row fails before any change', () async {
      await seedLocal(_dataset('old', 'OLD000'));
      agent.tables.addAll(_dataset('new', 'NEW000'));
      agent.tables['vehicles'] = [
        {..._vehicle('new', 'NEW000'), 'fuel_type': 'ELECTRIC'},
      ];

      final result = await repository.restore(_endpoint);

      expect(errorOf(result), isA<FormatException>());
      expect(await readLocal(), _dataset('old', 'OLD000'));
    });
  });
}
