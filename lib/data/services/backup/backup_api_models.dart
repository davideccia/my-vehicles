/// Wire models of the backup agent API (`docs/03-backup-settings-i18n.md`
/// §1.2): the response bodies, with their snake_case keys mapped by hand.
///
/// Each `fromJson` validates the shape it needs and throws a
/// [FormatException] otherwise; keys it does not need are ignored.
library;

import '../../../domain/models/dashboard_stats.dart';

/// One table's rows as backup JSON objects: the wire format of
/// `backup/<table>`, produced and read by the database's `BackupStore`
/// (see `backup_mappers.dart`).
typedef BackupRows = List<Map<String, Object?>>;

/// The body of `GET /ping`.
class PingResponse {
  /// Creates a ping response.
  const PingResponse({required this.status, required this.timestamp});

  /// Reads `{"status": "ok", "timestamp": "..."}`.
  factory PingResponse.fromJson(Map<String, Object?> json) => switch (json) {
    {'status': final String status, 'timestamp': final String timestamp} =>
      PingResponse(status: status, timestamp: timestamp),
    _ => throw FormatException('Invalid ping response: $json'),
  };

  /// The server status, `ok`.
  final String status;

  /// The server time, shown verbatim (UTC ISO with milliseconds).
  final String timestamp;
}

/// The body of `GET /dashboard/stats`: the remote row counts under `data`.
class DashboardStatsResponse {
  /// Creates a stats response holding [stats].
  const DashboardStatsResponse(this.stats);

  /// Reads `{"data": {"vehicles": 1, "refuels": 2, "services": 3,
  /// "service_types": 4, "service_reminders": 5}}`.
  factory DashboardStatsResponse.fromJson(Map<String, Object?> json) =>
      switch (json) {
        {
          'data': {
            'vehicles': final int vehicles,
            'refuels': final int refuels,
            'services': final int services,
            'service_types': final int serviceTypes,
            'service_reminders': final int serviceReminders,
          },
        } =>
          DashboardStatsResponse(
            DashboardStats(
              vehicles: vehicles,
              refuels: refuels,
              services: services,
              serviceTypes: serviceTypes,
              serviceReminders: serviceReminders,
            ),
          ),
        _ => throw FormatException('Invalid dashboard stats: $json'),
      };

  /// The counts.
  final DashboardStats stats;
}

/// The body of `POST /backup/{table}` (201).
class TableUploadResult {
  /// Creates an upload result.
  const TableUploadResult({required this.upsertedCount, this.deletedCount = 0});

  /// Reads `{"upserted_count": N, "deleted_count": M}`; a missing
  /// `deleted_count` is 0.
  factory TableUploadResult.fromJson(Map<String, Object?> json) =>
      switch (json) {
        {'upserted_count': final int upserted} => TableUploadResult(
          upsertedCount: upserted,
          deletedCount: switch (json['deleted_count']) {
            final int deleted => deleted,
            null => 0,
            final other => throw FormatException(
              'Invalid deleted_count: $other',
            ),
          },
        ),
        _ => throw FormatException('Invalid upload result: $json'),
      };

  /// Rows inserted or updated on the server.
  final int upsertedCount;

  /// Server rows deleted because they were not in the upload.
  final int deletedCount;
}

/// The body of `GET /backup/{table}`: `{"version": "6", "data": [...]}`.
class TableDownload {
  /// Creates a download holding [rows].
  const TableDownload(this.rows);

  /// Reads the rows under `data`; a missing or null `data` is an empty
  /// table (as the Kotlin app reads it).
  factory TableDownload.fromJson(Map<String, Object?> json) =>
      switch (json['data']) {
        null => const TableDownload([]),
        final List<Object?> data => TableDownload([
          for (final row in data)
            if (row is Map<String, Object?>)
              row
            else
              throw FormatException('Invalid backup row: $row'),
        ]),
        final other => throw FormatException('Invalid backup data: $other'),
      };

  /// The table's rows as backup JSON objects.
  final BackupRows rows;
}
