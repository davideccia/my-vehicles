import '../../domain/models/app_settings.dart';
import '../../domain/models/app_theme_mode.dart';
import '../../utils/result.dart';

/// The single source of truth for the app settings.
abstract class SettingsRepository {
  /// The latest known settings: the defaults until [load] completes.
  AppSettings get current;

  /// The settings, live: the loaded value first, then one value per write.
  Stream<AppSettings> watch();

  /// Reads the stored settings once and returns them. Later calls return
  /// the same outcome; a failed load leaves [current] at the defaults.
  Future<Result<AppSettings>> load();

  /// Stores the first-launch locale when none is stored: `it` when
  /// [systemLanguageCode] is `it`, else `en`. A no-op once a locale is set.
  Future<Result<void>> ensureLocale(String systemLanguageCode);

  /// Stores the language tag, `it` or `en` (empty follows the system).
  Future<Result<void>> setLocale(String locale);

  /// Stores the theme choice.
  Future<Result<void>> setThemeMode(AppThemeMode themeMode);

  /// Stores the backup agent base URL.
  Future<Result<void>> setBackupAgentUrl(String url);

  /// Stores the backup agent API key.
  Future<Result<void>> setBackupApiKey(String apiKey);

  /// Stores whether overdue reminders raise daily notifications.
  ///
  /// Only stores the choice: asking the OS permission and scheduling are
  /// up to the caller.
  Future<Result<void>> setNotificationsEnabled(bool enabled);
}
