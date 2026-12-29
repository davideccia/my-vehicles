import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/settings/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late SharedPreferencesAsync preferences;
  late SettingsService service;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    preferences = SharedPreferencesAsync();
    service = SettingsService(preferences: preferences);
  });

  test('keys are the stored key names, which must not change', () {
    expect(SettingsService.keys, {
      'locale_key',
      'theme_mode_key',
      'backup_agent_url_key',
      'backup_api_key_key',
      'notifications_enabled_key',
    });
  });

  test('fetchAll is empty before anything is stored', () async {
    expect(await service.fetchAll(), isEmpty);
  });

  test('save stores strings that fetchAll returns', () async {
    await service.save(SettingsService.localeKey, 'it');
    await service.save(SettingsService.themeModeKey, 'DARK');

    expect(await service.fetchAll(), {
      'locale_key': 'it',
      'theme_mode_key': 'DARK',
    });
    expect(await preferences.getString('locale_key'), 'it');
  });

  test('fetchAll ignores other keys and non-String values', () async {
    await preferences.setString('other_key', 'x');
    await preferences.setInt(SettingsService.backupAgentUrlKey, 1);

    expect(await service.fetchAll(), isEmpty);
  });
}
