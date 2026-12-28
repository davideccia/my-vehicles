import '../../domain/models/backup_endpoint.dart';
import '../../domain/models/backup_error.dart';
import '../../domain/models/dashboard_stats.dart';
import '../../utils/result.dart';

/// The self-hosted backup agent, as the Settings screen needs it
/// (`docs/03-backup-settings-i18n.md` §1).
///
/// Every method takes the [BackupEndpoint] read from the settings at call
/// time and fails with a [BackupError] (or another `Exception` for
/// unexpected failures, shown as "Errore sconosciuto").
///
/// The app provides `BackupRepositoryRemote`, over the `BackupApi` HTTP
/// service and the local `BackupStore`:
///
/// - [ping]: `GET /ping?version=6`, the server `timestamp` verbatim.
/// - [dashboardStats]: `GET /dashboard/stats?version=6`.
/// - [backup]: the five `POST /backup/{table}` in upload order, fail-fast;
///   the sum of the `upserted_count`s (§1.5).
/// - [restore]: download the five tables first, then replace the local
///   data in one transaction (`BackupStore.restoreAll`); the number of rows
///   imported (§1.6).
///
/// Status mapping (§1.4): 409 → [BackupVersionMismatch], other non-2xx →
/// [BackupServerError], empty 2xx body → [BackupEmptyResponse], network or
/// timeout → [BackupUnreachable]; a malformed body or row →
/// [FormatException].
abstract class BackupRepository {
  /// Checks the connection and the schema version; returns the server's
  /// timestamp.
  Future<Result<String>> ping(BackupEndpoint endpoint);

  /// The row counts of the remote backup.
  Future<Result<DashboardStats>> dashboardStats(BackupEndpoint endpoint);

  /// Uploads every local table; returns the number of rows upserted.
  Future<Result<int>> backup(BackupEndpoint endpoint);

  /// Replaces the local data with the remote backup; returns the number of
  /// rows imported.
  Future<Result<int>> restore(BackupEndpoint endpoint);
}
