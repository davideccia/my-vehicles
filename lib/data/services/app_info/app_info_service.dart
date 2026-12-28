import 'package:package_info_plus/package_info_plus.dart';

/// Reads the app's build metadata from the platform (`package_info_plus`).
class AppInfoService {
  /// Creates the service.
  const AppInfoService();

  /// The version name (Android `versionName`, iOS
  /// `CFBundleShortVersionString`, pubspec `version` on other platforms).
  Future<String> fetchVersion() async =>
      (await PackageInfo.fromPlatform()).version;
}
