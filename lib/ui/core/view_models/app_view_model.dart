import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/models/app_theme_mode.dart';

/// App-wide state read by the app root: the chosen locale and theme mode.
///
/// On creation it applies the first-launch locale rule with
/// `systemLanguageCode` and then follows the settings stream, so a change
/// made in Settings rebuilds the app without a restart.
class AppViewModel extends ChangeNotifier {
  /// Creates the ViewModel and subscribes to [settingsRepository].
  AppViewModel({
    required SettingsRepository settingsRepository,
    required String systemLanguageCode,
  }) : _settings = settingsRepository.current {
    unawaited(settingsRepository.ensureLocale(systemLanguageCode));
    _subscription = settingsRepository.watch().listen((settings) {
      if (settings == _settings) return;
      _settings = settings;
      notifyListeners();
    });
  }

  late final StreamSubscription<AppSettings> _subscription;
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
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
