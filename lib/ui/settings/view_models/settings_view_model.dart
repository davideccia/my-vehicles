import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/app_info_repository.dart';
import '../../../data/repositories/backup_repository.dart';
import '../../../data/repositories/demo_data_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../domain/backup_url.dart';
import '../../../domain/models/app_info.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/models/app_theme_mode.dart';
import '../../../domain/models/backup_endpoint.dart';
import '../../../domain/use_cases/reminder_notification_scheduler.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import 'backup_states.dart';

/// State and actions of the Settings screen.
///
/// Language, theme and the notifications switch come live from the
/// [SettingsRepository]. The backup
/// URL and API key are read once from the stored settings, then owned
/// here while the screen is open: each edit updates them at once (for
/// validation) and is persisted in the background.
///
/// The backup section runs the four state machines ([pingState],
/// [statsState], [backupState], [restoreState]) against the
/// [BackupRepository]. Every edit of the URL or the key resets all four
/// and discards the answers of calls started before it.
/// Backup actions are no-ops while [inputsValid] is false.
///
/// A failed write of any setting raises [saveFailed] until the view
/// reports it and calls [clearSaveFailed].
class SettingsViewModel extends ChangeNotifier {
  /// Creates the ViewModel, subscribes to the settings and reads the app
  /// info.
  SettingsViewModel({
    required this._settingsRepository,
    required this._backupRepository,
    required AppInfoRepository appInfoRepository,
    required DemoDataRepository demoDataRepository,
    required ReminderNotificationToggle notificationToggle,
  }) : notificationsSupported = notificationToggle.isSupported,
       _appInfo = AppInfo(
         version: null,
         backupSchemaVersion: appInfoRepository.backupSchemaVersion,
       ) {
    setLocale = Command1(
      (locale) => _save(_settingsRepository.setLocale(locale)),
    );
    setThemeMode = Command1(
      (mode) => _save(_settingsRepository.setThemeMode(mode)),
    );
    setNotificationsEnabled = Command1(
      (enabled) => _save(notificationToggle.setEnabled(enabled)),
    );
    ping = Command0(_ping);
    reloadStats = Command0(_loadStats);
    backup = Command0(_backup);
    restore = Command0(_restore);
    seedDemoData = Command0(demoDataRepository.replaceWithDemoData);
    _subscription = _settingsRepository.watch().listen(
      _onSettings,
      // Show the screen (with empty fields) rather than spin forever; a
      // value arriving later still fills the fields (see _onSettings).
      onError: (Object _) {
        if (_loaded) return;
        _loaded = true;
        notifyListeners();
      },
    );
    unawaited(_loadAppInfo(appInfoRepository));
  }

  final SettingsRepository _settingsRepository;
  final BackupRepository _backupRepository;
  late final StreamSubscription<AppSettings> _subscription;
  bool _disposed = false;

  /// Bumped by every URL/key edit; answers of older calls are dropped.
  int _generation = 0;

  bool _loaded = false;

  /// Whether the stored settings have been read (or could not be); the
  /// backup fields start from them.
  bool get loaded => _loaded;

  /// Whether the backup fields hold the stored values or a user edit, so
  /// later settings values no longer overwrite them.
  bool _fieldsSet = false;

  bool _saveFailed = false;

  /// Whether a setting could not be stored; the view shows it once, then
  /// calls [clearSaveFailed].
  bool get saveFailed => _saveFailed;

  String _locale = '';

  /// The language shown as selected: `en`, or `it` for Italian, an empty
  /// or an unknown stored value.
  String get locale => _locale == 'en' ? 'en' : 'it';

  AppThemeMode _themeMode = AppThemeMode.system;

  /// The theme choice.
  AppThemeMode get themeMode => _themeMode;

  /// Whether this platform can show the overdue reminder notifications;
  /// the Notifiche section is shown only then.
  final bool notificationsSupported;

  bool _notificationsEnabled = false;

  /// Whether the overdue reminder notifications are on (stored, so with
  /// the permission granted).
  bool get notificationsEnabled => _notificationsEnabled;

  String _backupUrl = '';

  /// The backup agent URL as typed.
  String get backupUrl => _backupUrl;

  String _apiKey = '';

  /// The API key as typed.
  String get apiKey => _apiKey;

  AppInfo _appInfo;

  /// The app version and backup schema. The schema is known at once; the
  /// version is `null` until read, or when the platform cannot tell.
  AppInfo get appInfo => _appInfo;

  /// Whether the URL is an http(s) URL with a host.
  bool get urlValid => isValidBackupUrl(_backupUrl);

  /// Whether an API key is set.
  bool get apiKeyValid => _apiKey.trim().isNotEmpty;

  /// Whether the backup actions can run: valid URL and an API key.
  bool get inputsValid => urlValid && apiKeyValid;

  /// Whether the URL field shows its error: something is typed and it is
  /// not a valid URL.
  bool get showUrlError => _backupUrl.trim().isNotEmpty && !urlValid;

  /// Whether the API key field shows its error: the URL is valid (the
  /// field is enabled) and the key is blank.
  bool get showApiKeyError => urlValid && !apiKeyValid;

  PingState _pingState = const PingIdle();

  /// The connection test.
  PingState get pingState => _pingState;

  DashboardStatsState _statsState = const StatsIdle();

  /// The remote row counts.
  DashboardStatsState get statsState => _statsState;

  OperationState _backupState = const OperationIdle();

  /// The backup in progress or just finished.
  OperationState get backupState => _backupState;

  OperationState _restoreState = const OperationIdle();

  /// The restore in progress or just finished.
  OperationState get restoreState => _restoreState;

  /// Whether "Testa connessione" is enabled.
  bool get canPing => inputsValid && _pingState is! PingLoading;

  /// Whether the stats reload button is enabled.
  bool get canReloadStats => inputsValid && _statsState is! StatsLoading;

  /// Whether "Esegui backup" is enabled.
  bool get canBackup => inputsValid && _backupState is OperationIdle;

  /// Whether "Ripristina dati" is enabled.
  bool get canRestore => inputsValid && _restoreState is OperationIdle;

  /// Stores the language, `it` or `en`.
  late final Command1<void, String> setLocale;

  /// Stores the theme choice.
  late final Command1<void, AppThemeMode> setThemeMode;

  /// Turns the overdue reminder notifications on or off; the value says
  /// whether they are on.
  ///
  /// Turning them on asks the OS permission: `false` means it was denied
  /// and nothing changed. A failure raises [saveFailed].
  late final Command1<bool, bool> setNotificationsEnabled;

  /// Tests the connection, then loads the stats on success.
  late final Command0<void> ping;

  /// Reloads the remote row counts.
  late final Command0<void> reloadStats;

  /// Pings, then uploads every table; reloads the stats on success.
  late final Command0<void> backup;

  /// Pings, then replaces the local data with the remote backup. The view
  /// asks for confirmation first.
  late final Command0<void> restore;

  /// Replaces all data with the demo set (hidden gesture, after
  /// confirmation).
  late final Command0<void> seedDemoData;

  /// Updates and stores the backup agent URL; resets the backup states.
  void setBackupAgentUrl(String url) {
    if (url == _backupUrl) return;
    _backupUrl = url;
    _fieldsSet = true;
    _resetBackupStates();
    unawaited(_save(_settingsRepository.setBackupAgentUrl(url)));
  }

  /// Updates and stores the API key; resets the backup states.
  void setBackupApiKey(String apiKey) {
    if (apiKey == _apiKey) return;
    _apiKey = apiKey;
    _fieldsSet = true;
    _resetBackupStates();
    unawaited(_save(_settingsRepository.setBackupApiKey(apiKey)));
  }

  /// Clears [saveFailed] once the view has reported it.
  void clearSaveFailed() {
    _saveFailed = false;
  }

  /// Awaits a settings write and raises [saveFailed] if it failed.
  Future<Result<T>> _save<T>(Future<Result<T>> write) async {
    final result = await write;
    switch (result) {
      case Ok():
        break;
      case Error():
        if (!_disposed) _set(() => _saveFailed = true);
    }
    return result;
  }

  /// Clears a finished backup (the dialog's OK).
  void resetBackupState() {
    _backupState = const OperationIdle();
    notifyListeners();
  }

  /// Clears a finished restore (the dialog's OK).
  void resetRestoreState() {
    _restoreState = const OperationIdle();
    notifyListeners();
  }

  void _resetBackupStates() {
    _generation++;
    _pingState = const PingIdle();
    _statsState = const StatsIdle();
    _backupState = const OperationIdle();
    _restoreState = const OperationIdle();
    notifyListeners();
  }

  void _onSettings(AppSettings settings) {
    _locale = settings.locale;
    _themeMode = settings.themeMode;
    _notificationsEnabled = settings.notificationsEnabled;
    if (!_fieldsSet) {
      _backupUrl = settings.backupAgentUrl;
      _apiKey = settings.backupApiKey;
      _fieldsSet = true;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _loadAppInfo(AppInfoRepository repository) async {
    final result = await repository.load();
    if (_disposed) return;
    if (result case Ok(:final value)) {
      _appInfo = value;
      notifyListeners();
    }
  }

  BackupEndpoint? get _endpoint => inputsValid
      ? BackupEndpoint(url: _backupUrl.trim(), apiKey: _apiKey.trim())
      : null;

  /// Whether an answer to a call started at [generation] must be dropped.
  bool _stale(int generation) => _disposed || generation != _generation;

  void _set(void Function() update) {
    update();
    notifyListeners();
  }

  Future<Result<void>> _ping() async {
    final endpoint = _endpoint;
    if (endpoint == null) return const Result.ok(null);
    final generation = _generation;
    _set(() {
      _pingState = const PingLoading();
      _statsState = const StatsIdle();
    });
    final result = await _backupRepository.ping(endpoint);
    if (_stale(generation)) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        _set(() => _pingState = PingSuccess(value));
        await _loadStats();
        return const Result.ok(null);
      case Error(:final error):
        _set(() => _pingState = PingFailure(error));
        return Result.error(error);
    }
  }

  Future<Result<void>> _loadStats() async {
    final endpoint = _endpoint;
    if (endpoint == null) return const Result.ok(null);
    final generation = _generation;
    _set(() => _statsState = const StatsLoading());
    final result = await _backupRepository.dashboardStats(endpoint);
    if (_stale(generation)) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        _set(() => _statsState = StatsSuccess(value));
        return const Result.ok(null);
      case Error(:final error):
        _set(() => _statsState = StatsFailure(error));
        return Result.error(error);
    }
  }

  Future<Result<void>> _backup() => _runOperation(
    lastStep: OperationStepKey.upload,
    run: _backupRepository.backup,
    update: (state) => _backupState = state,
    onSuccess: _loadStats,
  );

  Future<Result<void>> _restore() => _runOperation(
    lastStep: OperationStepKey.import,
    run: _backupRepository.restore,
    update: (state) => _restoreState = state,
  );

  /// Ping, then [run] as [lastStep], publishing each transition through
  /// [update].
  Future<Result<void>> _runOperation({
    required OperationStepKey lastStep,
    required Future<Result<int>> Function(BackupEndpoint) run,
    required void Function(OperationState) update,
    Future<Result<void>> Function()? onSuccess,
  }) async {
    final endpoint = _endpoint;
    if (endpoint == null) return const Result.ok(null);
    final generation = _generation;
    const ping = OperationStepKey.ping;
    void publish(List<OperationStep> steps, {required bool isFinished}) =>
        _set(() => update(OperationProgress(steps, isFinished: isFinished)));

    publish([
      const OperationStep(ping, OperationStepRunning()),
    ], isFinished: false);
    final pinged = await _backupRepository.ping(endpoint);
    if (_stale(generation)) return const Result.ok(null);
    if (pinged case Error(:final error)) {
      publish([
        OperationStep(ping, OperationStepFailed(error)),
      ], isFinished: true);
      return Result.error(error);
    }

    publish([
      const OperationStep(ping, OperationStepDone()),
      OperationStep(lastStep, const OperationStepRunning()),
    ], isFinished: false);
    final result = await run(endpoint);
    if (_stale(generation)) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        publish([
          const OperationStep(ping, OperationStepDone()),
          OperationStep(lastStep, OperationStepDone(value)),
        ], isFinished: true);
        await onSuccess?.call();
        return const Result.ok(null);
      case Error(:final error):
        publish([
          const OperationStep(ping, OperationStepDone()),
          OperationStep(lastStep, OperationStepFailed(error)),
        ], isFinished: true);
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    for (final command in [
      setLocale,
      setThemeMode,
      setNotificationsEnabled,
      ping,
      reloadStats,
      backup,
      restore,
      seedDemoData,
    ]) {
      command.dispose();
    }
    super.dispose();
  }
}
