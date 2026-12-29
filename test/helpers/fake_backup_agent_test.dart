// The fake agent must answer like the real backup agent (schema v7), or the
// end-to-end tests would pass against behaviour that doesn't exist. The
// expected messages are the server's, from docs/time-reminders (decision 15)
// and its src/validation/specs.rs.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'fake_backup_agent.dart';

Map<String, Object?> _reminder([Map<String, Object?> changes = const {}]) => {
  'id': 'rem1',
  'vehicle_id': 'v1',
  'vehicle_service_type_id': 'st1',
  'every': 10000,
  'interval_value': null,
  'interval_unit': null,
  'created_at': 20816,
  ...changes,
};

void main() {
  late FakeBackupAgent agent;
  late http.Client client;

  setUp(() async {
    agent = await FakeBackupAgent.start();
    client = realHttpClient();
  });

  tearDown(() async {
    client.close();
    await agent.close();
  });

  /// The status and decoded body of the answer, as a list (records compare
  /// their maps by identity).
  Future<List<Object?>> post(
    String table,
    List<Map<String, Object?>> rows, {
    String version = '7',
  }) async {
    final response = await client.post(
      Uri.parse('${agent.url}/backup/$table'),
      headers: {'x-api-key': 'secret', 'content-type': 'application/json'},
      body: jsonEncode({'version': version, 'data': rows}),
    );
    return [response.statusCode, jsonDecode(response.body)];
  }

  Future<List<Object?>> get(String table) async {
    final response = await client.get(
      Uri.parse('${agent.url}/backup/$table?version=7'),
      headers: {'x-api-key': 'secret'},
    );
    expect(response.statusCode, 200);
    return (jsonDecode(response.body) as Map<String, Object?>)['data']!
        as List<Object?>;
  }

  Future<void> expectRejected(
    List<Map<String, Object?>> rows,
    String message,
  ) async {
    expect(await post('vehicle_service_reminders', rows), [
      400,
      {'error': message},
    ]);
    expect(agent.rows('vehicle_service_reminders'), isEmpty);
  }

  test('defaults to schema version "7" and answers "6" with 409', () async {
    expect(agent.schemaVersion, '7');
    expect(await post('vehicles', const [], version: '6'), [
      409,
      {'error': 'version_mismatch', 'expected': '7', 'received': '6'},
    ]);
  });

  group('vehicle_service_reminders upload', () {
    test('accepts km-only, time-only and mixed rows', () async {
      final rows = [
        _reminder(),
        _reminder({
          'id': 'rem2',
          'every': null,
          'interval_value': 2,
          'interval_unit': 'YEARS',
        }),
        _reminder({'id': 'rem3', 'interval_value': 1, 'interval_unit': 'DAYS'}),
      ];

      expect(await post('vehicle_service_reminders', rows), [
        201,
        {'upserted_count': 3, 'deleted_count': 0},
      ]);
      expect(agent.rows('vehicle_service_reminders'), rows);
    });

    test('accepts values the app would refuse and a null created_at', () async {
      final row = _reminder({'every': -5, 'created_at': null});

      expect((await post('vehicle_service_reminders', [row])).first, 201);
    });

    test(
      'rejects an unknown field',
      () => expectRejected([
        _reminder({'bogus': 1}),
      ], 'data[0]: unknown field "bogus"'),
    );

    test(
      'rejects a missing required field',
      () => expectRejected([
        _reminder(),
        _reminder({'id': 'rem2', 'vehicle_id': null}),
      ], 'data[1]: "vehicle_id" is required'),
    );

    test(
      'rejects an unknown interval unit',
      () => expectRejected([
        _reminder({'interval_value': 1, 'interval_unit': 'WEEKS'}),
      ], 'data[0]: "interval_unit" must be one of [DAYS MONTHS YEARS]'),
    );

    test('rejects a half-set interval, even with every missing', () async {
      const message =
          'data[0]: "interval_value" and "interval_unit" must be both set or '
          'both null';
      await expectRejected([
        _reminder({'interval_value': 1}),
      ], message);
      await expectRejected([
        _reminder({'every': null, 'interval_unit': 'YEARS'}),
      ], message);
    });

    test('rejects a row with neither every nor an interval', () async {
      const message =
          'data[0]: "every" or "interval_value"/"interval_unit" is required';
      await expectRejected([
        _reminder({'every': null}),
      ], message);
      await expectRejected([
        {'id': 'rem1', 'vehicle_id': 'v1', 'vehicle_service_type_id': 'st1'},
      ], message);
    });
  });

  test(
    'GET always returns the four v7 reminder fields, nulls included',
    () async {
      agent.tables['vehicle_service_reminders']!['rem1'] = {
        'id': 'rem1',
        'vehicle_id': 'v1',
        'vehicle_service_type_id': 'st1',
        'every': 10000,
      };

      expect(await get('vehicle_service_reminders'), [
        {
          'id': 'rem1',
          'vehicle_id': 'v1',
          'vehicle_service_type_id': 'st1',
          'every': 10000,
          'interval_value': null,
          'interval_unit': null,
          'created_at': null,
        },
      ]);
    },
  );
}
