import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/settings_repository_local.dart';
import 'package:my_vehicles/data/services/settings/settings_service.dart';
import 'package:my_vehicles/domain/models/app_settings.dart';
import 'package:my_vehicles/domain/models/app_theme_mode.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'result_helpers.dart';

void main() {
  late SharedPreferencesAsync preferences;
  late SettingsRepositoryLocal repo;

  SettingsRepositoryLocal newRepo() => SettingsRepositoryLocal(
    service: SettingsService(preferences: preferences),
  );

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    preferences = SharedPreferencesAsync();
    repo = newRepo();
  });

  tearDown(() => repo.dispose());

  test(
    'starts at the defaults and loads the defaults from empty storage',
    () async {
      expect(repo.current, const AppSettings());
      expect(okValue(await repo.load()), const AppSettings());
    },
  );

  test('load reads stored values', () async {
    await preferences.setString('locale_key', 'en');
    await preferences.setString('theme_mode_key', 'LIGHT');
    await preferences.setString('backup_agent_url_key', 'https://b.example');
    await preferences.setString('backup_api_key_key', 'k');

    expect(
      okValue(await repo.load()),
      const AppSettings(
        locale: 'en',
        themeMode: AppThemeMode.light,
        backupAgentUrl: 'https://b.example',
        backupApiKey: 'k',
      ),
    );
  });

  test('an unknown stored theme loads as system', () async {
    await preferences.setString('theme_mode_key', 'PURPLE');

    expect(okValue(await repo.load()).themeMode, AppThemeMode.system);
  });

  group('round trip through storage', () {
    Future<AppSettings> reloaded() async => okValue(await newRepo().load());

    test('locale', () async {
      okValue(await repo.setLocale('it'));
      expect(repo.current.locale, 'it');
      expect((await reloaded()).locale, 'it');
      expect(await preferences.getString('locale_key'), 'it');
    });

    test('theme mode, stored as its wire name', () async {
      okValue(await repo.setThemeMode(AppThemeMode.dark));
      expect(repo.current.themeMode, AppThemeMode.dark);
      expect((await reloaded()).themeMode, AppThemeMode.dark);
      expect(await preferences.getString('theme_mode_key'), 'DARK');
    });

    test('backup agent URL', () async {
      okValue(await repo.setBackupAgentUrl('https://b.example'));
      expect(repo.current.backupAgentUrl, 'https://b.example');
      expect((await reloaded()).backupAgentUrl, 'https://b.example');
    });

    test('backup API key', () async {
      okValue(await repo.setBackupApiKey('secret'));
      expect(repo.current.backupApiKey, 'secret');
      expect((await reloaded()).backupApiKey, 'secret');
    });

    test('notifications enabled, stored as true/false', () async {
      okValue(await repo.setNotificationsEnabled(true));
      expect(repo.current.notificationsEnabled, isTrue);
      expect((await reloaded()).notificationsEnabled, isTrue);
      expect(await preferences.getString('notifications_enabled_key'), 'true');

      okValue(await repo.setNotificationsEnabled(false));
      expect((await reloaded()).notificationsEnabled, isFalse);
      expect(await preferences.getString('notifications_enabled_key'), 'false');
    });
  });

  test('notifications are off by default and for an unknown value', () async {
    expect(const AppSettings().notificationsEnabled, isFalse);
    await preferences.setString('notifications_enabled_key', 'yes');

    expect(okValue(await repo.load()).notificationsEnabled, isFalse);
  });

  test(
    'watch starts with the loaded value, then emits on each write',
    () async {
      await preferences.setString('locale_key', 'en');
      final emitted = <AppSettings>[];
      final subscription = repo.watch().listen(emitted.add);
      await pumpEventQueue();

      okValue(await repo.setThemeMode(AppThemeMode.dark));
      okValue(await repo.setBackupApiKey('k'));
      await pumpEventQueue();
      await subscription.cancel();

      expect(emitted, const [
        AppSettings(locale: 'en'),
        AppSettings(locale: 'en', themeMode: AppThemeMode.dark),
        AppSettings(
          locale: 'en',
          themeMode: AppThemeMode.dark,
          backupApiKey: 'k',
        ),
      ]);
    },
  );

  group('ensureLocale (first launch)', () {
    test('stores it when the system language is it', () async {
      okValue(await repo.ensureLocale('it'));
      expect(repo.current.locale, 'it');
      expect(await preferences.getString('locale_key'), 'it');
    });

    test('stores en for any other system language', () async {
      okValue(await repo.ensureLocale('de'));
      expect(repo.current.locale, 'en');
      expect(await preferences.getString('locale_key'), 'en');
    });

    test('leaves an already stored locale unchanged', () async {
      await preferences.setString('locale_key', 'en');

      okValue(await repo.ensureLocale('it'));

      expect(repo.current.locale, 'en');
      expect(await preferences.getString('locale_key'), 'en');
    });
  });
}
