import '../../domain/models/backup_endpoint.dart';
import '../../domain/models/backup_error.dart';
import '../../domain/models/dashboard_stats.dart';
import '../../utils/result.dart';
import 'backup_repository.dart';

/// The [BackupRepository] of builds without a backup client: every call
/// fails with [BackupUnavailable]. Replaced in roadmap phase 5.
class BackupRepositoryUnavailable implements BackupRepository {
  /// Creates the placeholder repository.
  const BackupRepositoryUnavailable();

  static const _unavailable = BackupUnavailable();

  @override
  Future<Result<String>> ping(BackupEndpoint endpoint) async =>
      const Result.error(_unavailable);

  @override
  Future<Result<DashboardStats>> dashboardStats(
    BackupEndpoint endpoint,
  ) async => const Result.error(_unavailable);

  @override
  Future<Result<int>> backup(BackupEndpoint endpoint) async =>
      const Result.error(_unavailable);

  @override
  Future<Result<int>> restore(BackupEndpoint endpoint) async =>
      const Result.error(_unavailable);
}
