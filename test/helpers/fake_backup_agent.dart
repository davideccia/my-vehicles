// Test-only: a real HTTP server on loopback, so dart:io is fine here.
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// The five tables the backup agent stores, as in its `/backup/{table}`
/// paths.
const backupAgentTables = [
  'vehicles',
  'vehicle_refuels',
  'vehicle_services',
  'vehicle_service_types',
  'vehicle_service_reminders',
];

/// One request the [FakeBackupAgent] received.
typedef FakeAgentRequest = ({String method, String path, String? apiKey});

/// An in-memory backup agent (`docs/03-backup-settings-i18n.md` §1.2) on a
/// loopback [HttpServer] with an ephemeral port.
///
/// - `GET /ping?version=`: version gate only (409), the key is not checked.
/// - `GET /dashboard/stats?version=`: the row counts.
/// - `POST /backup/{table}` `{"version", "data"}`: full-table mirror, rows
///   upserted by `id`, every other row deleted; 201
///   `{"upserted_count", "deleted_count"}`. Unknown top-level keys, a
///   non-list `data` or a row without a string `id` → 400.
/// - `GET /backup/{table}?version=`: `{"version", "data"}`.
///
/// Every route but `/ping` answers 401 when `x-api-key` is not [apiKey];
/// then 409 `version_mismatch` when the request's version is not
/// [schemaVersion]. Unknown routes → 404.
class FakeBackupAgent {
  FakeBackupAgent._(this._server, this.apiKey, this.schemaVersion);

  /// Starts the agent on `127.0.0.1`, port 0.
  static Future<FakeBackupAgent> start({
    String apiKey = 'secret',
    String schemaVersion = '6',
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final agent = FakeBackupAgent._(server, apiKey, schemaVersion);
    server.listen(agent._handle);
    return agent;
  }

  final HttpServer _server;

  /// The key the protected routes accept.
  final String apiKey;

  /// The schema version the agent is configured with.
  final String schemaVersion;

  /// The stored tables: table name → id → row.
  final Map<String, Map<String, Map<String, Object?>>> tables = {
    for (final table in backupAgentTables) table: {},
  };

  /// Every request received, in order.
  final List<FakeAgentRequest> requests = [];

  /// The fixed `/ping` timestamp.
  static const timestamp = '2026-12-27T10:00:00.000Z';

  /// The base URL to enter in the app, e.g. `http://127.0.0.1:54321`.
  String get url => 'http://${_server.address.address}:${_server.port}';

  /// The rows of [table], in insertion order.
  List<Map<String, Object?>> rows(String table) => [...tables[table]!.values];

  /// Stops the server, closing open connections.
  Future<void> close() => _server.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    final segments = request.uri.pathSegments;
    requests.add((
      method: request.method,
      path: request.uri.path,
      apiKey: request.headers.value('x-api-key'),
    ));
    try {
      final body = await utf8.decoder.bind(request).join();
      final (status, json) = _route(request, segments, body);
      response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(json));
    } on Object catch (e) {
      response
        ..statusCode = 500
        ..write(jsonEncode({'error': 'internal_error', 'detail': '$e'}));
    }
    await response.close();
  }

  (int, Object?) _route(
    HttpRequest request,
    List<String> segments,
    String body,
  ) {
    final get = request.method == 'GET';
    final post = request.method == 'POST';
    final queryVersion = request.uri.queryParameters['version'];

    if (get && segments.join('/') == 'ping') {
      return _versionError(queryVersion) ??
          (
            200,
            {
              'status': 'ok',
              'schema_version': schemaVersion,
              'timestamp': timestamp,
            },
          );
    }

    final isStats = get && segments.join('/') == 'dashboard/stats';
    final table = switch (segments) {
      ['backup', final t] when backupAgentTables.contains(t) => t,
      _ => null,
    };
    if (!isStats && (table == null || !(get || post))) {
      return (404, {'error': 'not_found'});
    }
    if (request.headers.value('x-api-key') != apiKey) {
      return (401, {'error': 'unauthorized'});
    }

    if (isStats) {
      return _versionError(queryVersion) ??
          (
            200,
            {
              'data': {
                'vehicles': tables['vehicles']!.length,
                'refuels': tables['vehicle_refuels']!.length,
                'services': tables['vehicle_services']!.length,
                'service_types': tables['vehicle_service_types']!.length,
                'service_reminders':
                    tables['vehicle_service_reminders']!.length,
              },
            },
          );
    }
    if (get) {
      return _versionError(queryVersion) ??
          (200, {'version': schemaVersion, 'data': rows(table!)});
    }
    return _upload(table!, body);
  }

  (int, Object?) _upload(String table, String body) {
    final Object? json;
    try {
      json = jsonDecode(body);
    } on FormatException {
      return (400, {'error': 'invalid_body'});
    }
    if (json is! Map<String, Object?> ||
        json.keys.any((key) => key != 'version' && key != 'data')) {
      return (400, {'error': 'invalid_body'});
    }
    if (_versionError(json['version']) case final error?) return error;
    final data = json['data'];
    if (data is! List<Object?>) return (400, {'error': 'invalid_body'});
    final incoming = <String, Map<String, Object?>>{};
    for (final row in data) {
      if (row is! Map<String, Object?> || row['id'] is! String) {
        return (400, {'error': 'invalid_row'});
      }
      final id = row['id']! as String;
      if (incoming.containsKey(id)) return (400, {'error': 'duplicate_id'});
      incoming[id] = row;
    }
    final stored = tables[table]!;
    final deleted = stored.keys.where((id) => !incoming.containsKey(id));
    final deletedCount = deleted.length;
    stored
      ..clear()
      ..addAll(incoming);
    return (
      201,
      {'upserted_count': incoming.length, 'deleted_count': deletedCount},
    );
  }

  (int, Object?)? _versionError(Object? received) => received == schemaVersion
      ? null
      : (
          409,
          {
            'error': 'version_mismatch',
            'expected': schemaVersion,
            'received': received,
          },
        );
}

/// A real `dart:io` HTTP client, bypassing the `HttpOverrides` that
/// `TestWidgetsFlutterBinding` installs (it answers 400 to every request).
http.Client realHttpClient() {
  final overrides = HttpOverrides.current;
  HttpOverrides.global = null;
  try {
    return IOClient(HttpClient());
  } finally {
    HttpOverrides.global = overrides;
  }
}
