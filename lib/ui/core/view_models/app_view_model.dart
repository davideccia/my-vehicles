import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/models/app_theme_mode.dart';
import '../../../domain/use_cases/reminder_notification_scheduler.dart';

/// App-wide state read by the app root: the chosen locale and theme mode.
///
/// On creation it applies the first-launch locale rule with
/// `systemLanguageCode` and then follows the settings stream, so a change
/// made in Settings rebuilds the app without a restart.
///
/// When the app comes back to the foreground it refreshes the overdue
/// reminder notifications (a new day or time zone, a revoked permission).
class AppViewModel extends ChangeNotifier {
  /// Creates the ViewModel and subscribes to [settingsRepository].
  ///
  /// [notificationScheduler] is refreshed on every resume; tests that
  /// don't cover notifications leave it out.
  AppViewModel({
    required SettingsRepository settingsRepository,
    required String systemLanguageCode,
    ReminderNotificationScheduler? notificationScheduler,
  }) : _settings = settingsRepository.current {
    if (notificationScheduler != null) {
      _lifecycle = AppLifecycleListener(
        // Permission first, so a revoked one is not rescheduled.
        onResume: () => unawaited(
          notificationScheduler.checkPermissionOnResume().then(
            (_) => notificationScheduler.refresh(),
          ),
        ),
      );
    }
    unawaited(settingsRepository.ensureLocale(systemLanguageCode));
    _subscription = settingsRepository.watch().listen((settings) {
      if (settings == _settings) return;
      _settings = settings;
      notifyListeners();
    });
  }

  late final StreamSubscription<AppSettings> _subscription;
  AppLifecycleListener? _lifecycle;
  AppSettings _settings;

  /// The locale for `MaterialApp.locale`: null (follow the system) while
  /// none is stored.
  Locale? get locale =>
      _settings.locale.isEmpty ? null : Locale(_settings.locale);

  /// The theme mode for `MaterialApp.themeMode`.
  ThemeMode get themeMode => switch (_settings.themeMode) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };

  @override
  void dispose() {
    _lifecycle?.dispose();
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
