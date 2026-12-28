import '../../domain/models/app_info.dart';
import '../../utils/result.dart';

/// The app's version and backup schema version.
abstract class AppInfoRepository {
  /// The schema version sent to the backup agent, known without I/O.
  int get backupSchemaVersion;

  /// Reads the app info once. A version the platform cannot tell is
  /// `null`, so the schema version is always there.
  Future<Result<AppInfo>> load();
}
