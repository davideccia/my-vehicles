import '../../domain/models/app_info.dart';
import '../../utils/result.dart';

/// The app's version and backup schema version.
abstract class AppInfoRepository {
  /// Reads the app info once.
  Future<Result<AppInfo>> load();
}
