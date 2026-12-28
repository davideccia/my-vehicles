import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../domain/models/backup_endpoint.dart';
import '../../../domain/models/backup_error.dart';
import '../../../utils/result.dart';
import 'backup_api_models.dart';

/// The HTTP client of the self-hosted backup agent
/// (`docs/03-backup-settings-i18n.md` §1), over an injected [http.Client].
///
/// Stateless: every call takes the [BackupEndpoint] read at call time. The
/// base URL gets a trailing `/` and the paths are resolved against it, so a
/// base path (`https://host/agent`) is kept. Every request sends the
/// `x-api-key` header; GETs send the schema version as `?version=`, POSTs
/// as the body's `version` field.
///
/// Failures (§1.4), as the error of the returned [Result]:
/// - 409 → [BackupVersionMismatch]; any other status outside 2xx →
///   [BackupServerError] with the code;
/// - a 2xx with an empty (or `null`) body → [BackupEmptyResponse];
/// - transport failures → [BackupUnreachable]: an [http.ClientException]
///   (what every `http` client throws for socket, DNS and TLS-level
///   failures, on every platform) with its message, or no complete answer
///   within [timeout] without one;
/// - a body that is not the expected JSON → [FormatException].
///
/// Timeout: the Kotlin app keeps OkHttp's 10 s connect/read/write
/// defaults. Portable `http` clients have no per-phase timeouts, so each
/// call gets one overall limit, default [defaultTimeout] (30 s): long
/// enough to upload or download a whole table on a slow LAN. On timeout
/// the request is aborted, closing its connection.
class BackupApi {
  /// Creates the API over the `client`, sending [schemaVersion] with every
  /// call.
  BackupApi({
    required this._client,
    required int schemaVersion,
    this.timeout = defaultTimeout,
  }) : _version = '$schemaVersion';

  /// The default per-call [timeout].
  static const defaultTimeout = Duration(seconds: 30);

  final http.Client _client;
  final String _version;

  /// The longest a call may take, from sending the request to reading the
  /// whole response.
  final Duration timeout;

  /// `GET /ping?version=`: connectivity and schema version check.
  Future<Result<PingResponse>> ping(BackupEndpoint endpoint) =>
      _get(endpoint, 'ping', PingResponse.fromJson);

  /// `GET /dashboard/stats?version=`: the remote row counts.
  Future<Result<DashboardStatsResponse>> dashboardStats(
    BackupEndpoint endpoint,
  ) => _get(endpoint, 'dashboard/stats', DashboardStatsResponse.fromJson);

  /// `POST /backup/<table>` with `{"version": ..., "data": rows}`: replaces
  /// the remote [table] with [rows] (an empty list wipes it).
  Future<Result<TableUploadResult>> postTable(
    BackupEndpoint endpoint,
    String table,
    BackupRows rows,
  ) => _send(
    endpoint,
    'POST',
    _resolve(endpoint, 'backup/$table'),
    body: {'version': _version, 'data': rows},
    parse: TableUploadResult.fromJson,
  );

  /// `GET /backup/<table>?version=`: every row of the remote [table].
  Future<Result<BackupRows>> getTable(BackupEndpoint endpoint, String table) =>
      _get(
        endpoint,
        'backup/$table',
        (json) => TableDownload.fromJson(json).rows,
      );

  Uri _resolve(BackupEndpoint endpoint, String path) {
    final base = endpoint.url.endsWith('/') ? endpoint.url : '${endpoint.url}/';
    return Uri.parse(base).resolve(path);
  }

  Future<Result<T>> _get<T>(
    BackupEndpoint endpoint,
    String path,
    T Function(Map<String, Object?> json) parse,
  ) => _send(
    endpoint,
    'GET',
    _resolve(endpoint, path).replace(queryParameters: {'version': _version}),
    parse: parse,
  );

  Future<Result<T>> _send<T>(
    BackupEndpoint endpoint,
    String method,
    Uri url, {
    Object? body,
    required T Function(Map<String, Object?> json) parse,
  }) async {
    final abort = Completer<void>();
    try {
      final request = http.AbortableRequest(
        method,
        url,
        abortTrigger: abort.future,
      )..headers['x-api-key'] = endpoint.apiKey;
      if (body != null) {
        request
          ..headers['content-type'] = 'application/json; charset=utf-8'
          ..body = jsonEncode(body);
      }
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(
            timeout,
            onTimeout: () {
              abort.complete();
              throw TimeoutException('No answer from $url', timeout);
            },
          );
      return Result.ok(parse(_decode(response)));
    } on BackupError catch (e) {
      return Result.error(e);
    } on http.ClientException catch (e) {
      return Result.error(BackupUnreachable(e.message));
    } on TimeoutException {
      return Result.error(const BackupUnreachable());
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  /// The JSON object of a successful [response], or the [BackupError] of
  /// its status.
  Map<String, Object?> _decode(http.Response response) {
    final status = response.statusCode;
    if (status == 409) throw const BackupVersionMismatch();
    if (status < 200 || status >= 300) throw BackupServerError(status);
    // The server sends UTF-8 JSON, with or without a charset parameter
    // (`Response.body` would fall back to Latin-1 without one).
    final text = utf8.decode(response.bodyBytes);
    if (text.trim().isEmpty) throw const BackupEmptyResponse();
    return switch (jsonDecode(text)) {
      null => throw const BackupEmptyResponse(),
      final Map<String, Object?> json => json,
      final other => throw FormatException(
        'Expected a JSON object, got ${other.runtimeType}',
      ),
    };
  }
}
