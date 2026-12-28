import 'app_theme_mode.dart';

/// The user's app settings.
///
/// The defaults are the values before anything is stored: an empty
/// [locale] (follow the system), [AppThemeMode.system], no backup agent.
class const AppSettings({
  /// The language tag, `it` or `en`; empty to follow the system.
  final String locale = '',

  /// The theme choice.
  final AppThemeMode themeMode = AppThemeMode.system,

  /// The base URL of the self-hosted backup agent; empty when not set.
  final String backupAgentUrl = '',

  /// The API key sent to the backup agent; empty when not set.
  final String backupApiKey = '',
}) {
  /// The locale to store on first launch for a device whose language is
  /// [systemLanguageCode]: `it` for Italian, `en` for anything else.
  static String firstLaunchLocale(String systemLanguageCode) =>
      systemLanguageCode.toLowerCase() == 'it' ? 'it' : 'en';

  /// Returns a copy of these settings with the given fields replaced.
  AppSettings copyWith({
    String? locale,
    AppThemeMode? themeMode,
    String? backupAgentUrl,
    String? backupApiKey,
  }) => AppSettings(
    locale: locale ?? this.locale,
    themeMode: themeMode ?? this.themeMode,
    backupAgentUrl: backupAgentUrl ?? this.backupAgentUrl,
    backupApiKey: backupApiKey ?? this.backupApiKey,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.locale == locale &&
      other.themeMode == themeMode &&
      other.backupAgentUrl == backupAgentUrl &&
      other.backupApiKey == backupApiKey;

  @override
  int get hashCode =>
      Object.hash(locale, themeMode, backupAgentUrl, backupApiKey);

  // The API key is a secret: never printed.
  @override
  String toString() =>
      'AppSettings(locale: $locale, themeMode: ${themeMode.name}, '
      'backupAgentUrl: $backupAgentUrl, '
      'backupApiKey: ${backupApiKey.isEmpty ? '' : '***'})';
}
