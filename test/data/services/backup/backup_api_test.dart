import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_vehicles/data/services/backup/backup_api.dart';
import 'package:my_vehicles/domain/models/backup_endpoint.dart';
import 'package:my_vehicles/domain/models/backup_error.dart';
import 'package:my_vehicles/domain/models/dashboard_stats.dart';

import '../../repositories/result_helpers.dart';

const _endpoint = BackupEndpoint(
  url: 'http://192.168.1.10:3000',
  apiKey: 'secret',
);

http.Response _json(Object? body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  late List<http.Request> requests;
  late Future<http.Response> Function(http.Request) respond;

  BackupApi api({Duration timeout = const Duration(seconds: 5)}) => BackupApi(
    client: MockClient((request) {
      requests.add(request);
      return respond(request);
    }),
    schemaVersion: 6,
    timeout: timeout,
  );

  setUp(() {
    requests = [];
    respond = (_) async => _json({});
  });

  group('requests', () {
    test('ping: GET /ping?version=6 with the API key', () async {
      respond = (_) async => _json({
        'status': 'ok',
        'schema_version': '6',
        'timestamp': '2026-12-27T10:00:00.000Z',
      });

      final ping = okValue(await api().ping(_endpoint));

      expect(ping.timestamp, '2026-12-27T10:00:00.000Z');
      final request = requests.single;
      expect(request.method, 'GET');
      expect(request.url.toString(), 'http://192.168.1.10:3000/ping?version=6');
      expect(request.headers['x-api-key'], 'secret');
    });

    test('a trailing slash or a base path is kept as Retrofit does', () async {
      respond = (_) async => _json({'status': 'ok', 'timestamp': 't'});

      await api().ping(
        const BackupEndpoint(url: 'http://nas.local/', apiKey: 'k'),
      );
      await api().ping(
        const BackupEndpoint(url: 'https://host.example/agent', apiKey: 'k'),
      );

      expect(requests.map((r) => r.url.toString()), [
        'http://nas.local/ping?version=6',
        'https://host.example/agent/ping?version=6',
      ]);
    });

    test('dashboardStats: GET /dashboard/stats?version=6', () async {
      respond = (_) async => _json({
        'data': {
          'vehicles': 1,
          'refuels': 2,
          'services': 3,
          'service_types': 4,
          'service_reminders': 5,
        },
      });

      final stats = okValue(await api().dashboardStats(_endpoint));

      expect(
        stats.stats,
        const DashboardStats(
          vehicles: 1,
          refuels: 2,
          services: 3,
          serviceTypes: 4,
          serviceReminders: 5,
        ),
      );
      final request = requests.single;
      expect(request.method, 'GET');
      expect(
        request.url.toString(),
        'http://192.168.1.10:3000/dashboard/stats?version=6',
      );
      expect(request.headers['x-api-key'], 'secret');
    });

    test('postTable: POST /backup/<table> with version and data', () async {
      respond = (_) async =>
          _json({'upserted_count': 2, 'deleted_count': 1}, 201);
      final rows = [
        {'id': 'a', 'icon': 'oil', 'label': 'Olio'},
        {'id': 'b', 'icon': 'tyre', 'label': 'Gomme'},
      ];

      final result = okValue(
        await api().postTable(_endpoint, 'vehicle_service_types', rows),
      );

      expect(result.upsertedCount, 2);
      expect(result.deletedCount, 1);
      final request = requests.single;
      expect(request.method, 'POST');
      expect(
        request.url.toString(),
        'http://192.168.1.10:3000/backup/vehicle_service_types',
      );
      expect(request.url.queryParameters, isEmpty);
      expect(request.headers['x-api-key'], 'secret');
      expect(request.headers['content-type'], startsWith('application/json'));
      expect(jsonDecode(request.body), {'version': '6', 'data': rows});
    });

    test('postTable with no rows sends an empty data array', () async {
      respond = (_) async => _json({'upserted_count': 0}, 201);

      await api().postTable(_endpoint, 'vehicles', const []);

      expect(jsonDecode(requests.single.body), {
        'version': '6',
        'data': <Object?>[],
      });
    });

    test('getTable: GET /backup/<table>?version=6', () async {
      respond = (_) async => _json({
        'version': '6',
        'data': [
          {'id': 'a', 'vehicle_id': 'v', 'vehicle_service_type_id': 't'},
        ],
      });

      final rows = okValue(
        await api().getTable(_endpoint, 'vehicle_service_reminders'),
      );

      expect(rows, [
        {'id': 'a', 'vehicle_id': 'v', 'vehicle_service_type_id': 't'},
      ]);
      final request = requests.single;
      expect(request.method, 'GET');
      expect(
        request.url.toString(),
        'http://192.168.1.10:3000/backup/vehicle_service_reminders?version=6',
      );
      expect(request.headers['x-api-key'], 'secret');
    });
  });

  group('responses', () {
    for (final status in [200, 201, 204, 299]) {
      test('$status with a body is a success', () async {
        respond = (_) async => _json({'upserted_count': 1}, status);

        final result = await api().postTable(_endpoint, 'vehicles', const []);

        expect(okValue(result).upsertedCount, 1);
      });
    }

    test('409 is a version mismatch', () async {
      respond = (_) async => _json({
        'error': 'version_mismatch',
        'expected': '6',
        'received': '5',
      }, 409);

      expect(
        errorOf(await api().ping(_endpoint)),
        const BackupVersionMismatch(),
      );
    });

    for (final status in [400, 401, 404, 500, 503]) {
      test('$status is a server error with that code', () async {
        respond = (_) async => _json({'error': 'x'}, status);

        expect(
          errorOf(await api().getTable(_endpoint, 'vehicles')),
          BackupServerError(status),
        );
      });
    }

    test('a 3xx left unfollowed by the client is a server error', () async {
      respond = (_) async => http.Response('', 302);

      expect(
        errorOf(await api().dashboardStats(_endpoint)),
        const BackupServerError(302),
      );
    });

    test('a 2xx with an empty or null body is an empty response', () async {
      respond = (_) async => http.Response('', 200);
      expect(errorOf(await api().ping(_endpoint)), const BackupEmptyResponse());

      respond = (_) async => http.Response('null', 201);
      expect(
        errorOf(await api().postTable(_endpoint, 'vehicles', const [])),
        const BackupEmptyResponse(),
      );
    });

    test('the body is read as UTF-8 even without a charset', () async {
      respond = (_) async => http.Response.bytes(
        utf8.encode('{"data":[{"id":"a","label":"Revisione città"}]}'),
        200,
        headers: {'content-type': 'application/json'},
      );

      final rows = okValue(await api().getTable(_endpoint, 'x'));

      expect(rows.single['label'], 'Revisione città');
    });

    test('a malformed body is a FormatException', () async {
      respond = (_) async => http.Response('<html>', 200);
      expect(errorOf(await api().ping(_endpoint)), isA<FormatException>());

      respond = (_) async => _json([1, 2]);
      expect(errorOf(await api().ping(_endpoint)), isA<FormatException>());

      respond = (_) async => _json({'status': 'ok'});
      expect(errorOf(await api().ping(_endpoint)), isA<FormatException>());
    });

    test('a transport failure is unreachable with its message', () async {
      respond = (request) async =>
          throw http.ClientException('Connection refused', request.url);

      expect(
        errorOf(await api().ping(_endpoint)),
        const BackupUnreachable('Connection refused'),
      );
    });

    test('no answer within the timeout is unreachable', () async {
      final never = Completer<http.Response>();
      respond = (_) => never.future;

      final result = await api(timeout: const Duration(milliseconds: 20))
          .getTable(_endpoint, 'vehicles');

      expect(errorOf(result), const BackupUnreachable());
    });
  });
}
