import 'package:shared_preferences/shared_preferences.dart';

/// Reads and writes the raw settings strings in shared_preferences.
///
/// Stateless wrapper over [SharedPreferencesAsync]; the
/// `SettingsRepository` maps the values to `AppSettings`. Every value is a
/// String. The key names are part of the stored data and must not change.
class SettingsService {
  /// Creates the service on [preferences], a default
  /// [SharedPreferencesAsync] when omitted.
  SettingsService({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  /// The key of the language tag.
  static const localeKey = 'locale_key';

  /// The key of the theme wire name.
  static const themeModeKey = 'theme_mode_key';

  /// The key of the backup agent URL.
  static const backupAgentUrlKey = 'backup_agent_url_key';

  /// The key of the backup agent API key.
  static const backupApiKeyKey = 'backup_api_key_key';

  /// The key of the overdue reminder notifications switch, `true` or
  /// `false`.
  static const notificationsEnabledKey = 'notifications_enabled_key';

  /// Every settings key.
  static const keys = {
    localeKey,
    themeModeKey,
    backupAgentUrlKey,
    backupApiKeyKey,
    notificationsEnabledKey,
  };

  /// The stored settings values by key; a key that was never written, or
  /// holds a non-String value, is absent.
  Future<Map<String, String>> fetchAll() async {
    final all = await _preferences.getAll(allowList: keys);
    return {
      for (final MapEntry(:key, :value) in all.entries)
        if (value is String) key: value,
    };
  }

  /// Stores [value] under [key], one of [keys].
  Future<void> save(String key, String value) {
    assert(keys.contains(key), 'Unknown settings key: $key');
    return _preferences.setString(key, value);
  }
}
