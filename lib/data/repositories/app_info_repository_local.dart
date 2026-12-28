import '../../domain/models/app_info.dart';
import '../../utils/result.dart';
import '../services/app_info/app_info_service.dart';
import '../services/database/app_database.dart';
import 'app_info_repository.dart';

/// [AppInfoRepository] on the platform package info and
/// [kBackupSchemaVersion].
class AppInfoRepositoryLocal implements AppInfoRepository {
  /// Creates the repository on the `service` package info reader.
  AppInfoRepositoryLocal({required this._service});

  final AppInfoService _service;

  @override
  int get backupSchemaVersion => kBackupSchemaVersion;

  @override
  Future<Result<AppInfo>> load() async {
    String? version;
    try {
      version = await _service.fetchVersion();
    } on Exception {
      // package_info_plus failed (e.g. an unsupported platform): keep the
      // schema version, which needs no I/O.
      version = null;
    }
    return Result.ok(
      AppInfo(version: version, backupSchemaVersion: backupSchemaVersion),
    );
  }
}
