import 'dart:async';

import '../../domain/models/app_settings.dart';
import '../../domain/models/app_theme_mode.dart';
import '../../utils/result.dart';
import '../services/settings/settings_service.dart';
import 'guarded.dart';
import 'settings_repository.dart';

/// [SettingsRepository] on shared_preferences, through [SettingsService].
///
/// Caches the settings in memory after the first [load]; every write goes
/// to storage first and is broadcast to [watch] listeners only once stored.
class SettingsRepositoryLocal implements SettingsRepository {
  /// Creates the repository on the `service` settings store.
  SettingsRepositoryLocal({required this._service});

  final SettingsService _service;
  final _changes = StreamController<AppSettings>.broadcast();

  AppSettings _current = const AppSettings();
  Future<Result<AppSettings>>? _loading;

  @override
  AppSettings get current => _current;

  @override
  Stream<AppSettings> watch() => Stream.multi((controller) {
    StreamSubscription<AppSettings>? subscription;
    var cancelled = false;
    load().then((_) {
      if (cancelled) return;
      // Emit and subscribe in the same synchronous step, so no write is
      // missed in between.
      controller.add(_current);
      subscription = _changes.stream.listen(
        controller.add,
        onDone: controller.close,
      );
    });
    controller.onCancel = () {
      cancelled = true;
      return subscription?.cancel();
    };
  });

  @override
  Future<Result<AppSettings>> load() => _loading ??= guarded(() async {
    final stored = await _service.fetchAll();
    return _current = AppSettings(
      locale: stored[SettingsService.localeKey] ?? '',
      themeMode: AppThemeMode.fromWireName(
        stored[SettingsService.themeModeKey],
      ),
      backupAgentUrl: stored[SettingsService.backupAgentUrlKey] ?? '',
      backupApiKey: stored[SettingsService.backupApiKeyKey] ?? '',
      notificationsEnabled:
          stored[SettingsService.notificationsEnabledKey] == 'true',
    );
  });

  @override
  Future<Result<void>> ensureLocale(String systemLanguageCode) async {
    await load();
    if (_current.locale.isNotEmpty) return const Result.ok(null);
    return setLocale(AppSettings.firstLaunchLocale(systemLanguageCode));
  }

  @override
  Future<Result<void>> setLocale(String locale) => _write(
    SettingsService.localeKey,
    locale,
    (s) => s.copyWith(locale: locale),
  );

  @override
  Future<Result<void>> setThemeMode(AppThemeMode themeMode) => _write(
    SettingsService.themeModeKey,
    themeMode.wireName,
    (s) => s.copyWith(themeMode: themeMode),
  );

  @override
  Future<Result<void>> setBackupAgentUrl(String url) => _write(
    SettingsService.backupAgentUrlKey,
    url,
    (s) => s.copyWith(backupAgentUrl: url),
  );

  @override
  Future<Result<void>> setBackupApiKey(String apiKey) => _write(
    SettingsService.backupApiKeyKey,
    apiKey,
    (s) => s.copyWith(backupApiKey: apiKey),
  );

  @override
  Future<Result<void>> setNotificationsEnabled(bool enabled) => _write(
    SettingsService.notificationsEnabledKey,
    '$enabled',
    (s) => s.copyWith(notificationsEnabled: enabled),
  );

  /// Closes the [watch] streams.
  void dispose() => _changes.close();

  /// Stores [value] under [key], then applies [update] to [current] and
  /// broadcasts it. Loads first, so a later load cannot overwrite the write.
  Future<Result<void>> _write(
    String key,
    String value,
    AppSettings Function(AppSettings) update,
  ) async {
    await load();
    final result = await guarded(() => _service.save(key, value));
    if (result case Ok()) {
      _current = update(_current);
      _changes.add(_current);
    }
    return result;
  }
}
