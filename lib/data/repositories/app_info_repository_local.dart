import '../../domain/models/app_info.dart';
import '../../utils/result.dart';
import '../services/app_info/app_info_service.dart';
import '../services/database/app_database.dart';
import 'app_info_repository.dart';
import 'guarded.dart';

/// [AppInfoRepository] on the platform package info and
/// [kBackupSchemaVersion].
class AppInfoRepositoryLocal implements AppInfoRepository {
  /// Creates the repository on the `service` package info reader.
  AppInfoRepositoryLocal({required this._service});

  final AppInfoService _service;

  @override
  Future<Result<AppInfo>> load() => guarded(
    () async => AppInfo(
      version: await _service.fetchVersion(),
      backupSchemaVersion: kBackupSchemaVersion,
    ),
  );
}
