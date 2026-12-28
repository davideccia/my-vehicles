import '../../domain/models/backup_endpoint.dart';
import '../../domain/models/dashboard_stats.dart';
import '../../utils/result.dart';
import '../services/backup/backup_api.dart';
import '../services/database/backup_store.dart';
import 'backup_repository.dart';
import 'guarded.dart';

/// The [BackupRepository] over the backup agent's HTTP API ([BackupApi])
/// and the local database ([BackupStore]).
class BackupRepositoryRemote implements BackupRepository {
  /// Creates the repository.
  BackupRepositoryRemote({required this._api, required this._store});

  final BackupApi _api;
  final BackupStore _store;

  @override
  Future<Result<String>> ping(BackupEndpoint endpoint) async =>
      switch (await _api.ping(endpoint)) {
        Ok(:final value) => Result.ok(value.timestamp),
        Error(:final error) => Result.error(error),
      };

  @override
  Future<Result<DashboardStats>> dashboardStats(
    BackupEndpoint endpoint,
  ) async => switch (await _api.dashboardStats(endpoint)) {
    Ok(:final value) => Result.ok(value.stats),
    Error(:final error) => Result.error(error),
  };

  /// Reads every local table as one snapshot, then uploads them one by one
  /// in [BackupTable] order (§1.5). Fail-fast: the first failure is
  /// returned and the tables already uploaded stay replaced on the server.
  @override
  Future<Result<int>> backup(BackupEndpoint endpoint) async {
    final Map<BackupTable, BackupRows> snapshot;
    switch (await guarded(_store.readAll)) {
      case Ok(:final value):
        snapshot = value;
      case Error(:final error):
        return Result.error(error);
    }
    var upserted = 0;
    for (final table in BackupTable.values) {
      final rows = snapshot[table] ?? const <Map<String, Object?>>[];
      switch (await _api.postTable(endpoint, table.tableName, rows)) {
        case Ok(:final value):
          upserted += value.upsertedCount;
        case Error(:final error):
          return Result.error(error);
      }
    }
    return Result.ok(upserted);
  }

  /// Downloads every table first, then replaces the local data in one
  /// transaction (§1.6). Any download, parsing or database failure leaves
  /// the local data as it was.
  @override
  Future<Result<int>> restore(BackupEndpoint endpoint) async {
    final backup = <BackupTable, BackupRows>{};
    for (final table in BackupTable.values) {
      switch (await _api.getTable(endpoint, table.tableName)) {
        case Ok(:final value):
          backup[table] = value;
        case Error(:final error):
          return Result.error(error);
      }
    }
    return guarded(() => _store.restoreAll(backup));
  }
}
