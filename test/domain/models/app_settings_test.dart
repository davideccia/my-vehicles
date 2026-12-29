import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/app_settings.dart';
import 'package:my_vehicles/domain/models/app_theme_mode.dart';

void main() {
  group('AppThemeMode.fromWireName', () {
    test('maps each wire name', () {
      expect(AppThemeMode.fromWireName('SYSTEM'), AppThemeMode.system);
      expect(AppThemeMode.fromWireName('LIGHT'), AppThemeMode.light);
      expect(AppThemeMode.fromWireName('DARK'), AppThemeMode.dark);
    });

    test('falls back to system for unknown or missing values', () {
      expect(AppThemeMode.fromWireName('PURPLE'), AppThemeMode.system);
      expect(AppThemeMode.fromWireName('light'), AppThemeMode.system);
      expect(AppThemeMode.fromWireName(null), AppThemeMode.system);
    });
  });

  group('AppSettings', () {
    test('defaults', () {
      const settings = AppSettings();
      expect(settings.locale, '');
      expect(settings.themeMode, AppThemeMode.system);
      expect(settings.backupAgentUrl, '');
      expect(settings.backupApiKey, '');
      expect(settings.notificationsEnabled, isFalse);
    });

    test('copyWith replaces only the given fields; == compares values', () {
      const settings = AppSettings();
      final changed = settings.copyWith(locale: 'it', backupApiKey: 'k');
      expect(changed, const AppSettings(locale: 'it', backupApiKey: 'k'));
      expect(
        changed.hashCode,
        const AppSettings(locale: 'it', backupApiKey: 'k').hashCode,
      );
      expect(changed, isNot(settings));
      expect(settings.copyWith(notificationsEnabled: true), isNot(settings));
    });

    test('toString hides the API key', () {
      expect(
        const AppSettings(backupApiKey: 'secret').toString(),
        isNot(contains('secret')),
      );
    });

    test('firstLaunchLocale is it for Italian, en otherwise', () {
      expect(AppSettings.firstLaunchLocale('it'), 'it');
      expect(AppSettings.firstLaunchLocale('de'), 'en');
      expect(AppSettings.firstLaunchLocale('en'), 'en');
    });
  });
}
