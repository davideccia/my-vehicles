import 'dart:async';

import 'package:my_vehicles/data/repositories/app_info_repository.dart';
import 'package:my_vehicles/data/repositories/backup_repository.dart';
import 'package:my_vehicles/data/repositories/demo_data_repository.dart';
import 'package:my_vehicles/data/repositories/settings_repository.dart';
import 'package:my_vehicles/domain/models/app_info.dart';
import 'package:my_vehicles/domain/models/app_settings.dart';
import 'package:my_vehicles/domain/models/app_theme_mode.dart';
import 'package:my_vehicles/domain/models/backup_endpoint.dart';
import 'package:my_vehicles/domain/models/dashboard_stats.dart';
import 'package:my_vehicles/domain/use_cases/reminder_notification_scheduler.dart';
import 'package:my_vehicles/ui/settings/view_models/settings_view_model.dart';
import 'package:my_vehicles/utils/result.dart';

const validUrl = 'http://192.168.1.10:3000';
const stats = DashboardStats(
  vehicles: 3,
  refuels: 63,
  services: 12,
  serviceTypes: 6,
  serviceReminders: 2,
);

/// In-memory [SettingsRepository] that records writes.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this._current = const AppSettings()]);

  AppSettings _current;
  final _changes = StreamController<AppSettings>.broadcast();
  final writes = <String>[];

  /// When set, every write fails with it (and changes nothing).
  Exception? writeError;

  /// When set, [watch] returns it instead of the stored value + changes.
  Stream<AppSettings>? watchOverride;

  @override
  AppSettings get current => _current;

  @override
  Stream<AppSettings> watch() async* {
    if (watchOverride case final stream?) {
      yield* stream;
      return;
    }
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<Result<AppSettings>> load() async => Result.ok(_current);

  @override
  Future<Result<void>> ensureLocale(String systemLanguageCode) async =>
      const Result.ok(null);

  Future<Result<void>> _write(String what, AppSettings next) async {
    writes.add(what);
    if (writeError case final error?) return Result.error(error);
    _current = next;
    _changes.add(next);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> setLocale(String locale) =>
      _write('locale=$locale', _current.copyWith(locale: locale));

  @override
  Future<Result<void>> setThemeMode(AppThemeMode themeMode) => _write(
    'theme=${themeMode.name}',
    _current.copyWith(themeMode: themeMode),
  );

  @override
  Future<Result<void>> setBackupAgentUrl(String url) =>
      _write('url=$url', _current.copyWith(backupAgentUrl: url));

  @override
  Future<Result<void>> setBackupApiKey(String apiKey) =>
      _write('key=$apiKey', _current.copyWith(backupApiKey: apiKey));

  @override
  Future<Result<void>> setNotificationsEnabled(bool enabled) => _write(
    'notifications=$enabled',
    _current.copyWith(notificationsEnabled: enabled),
  );
}

/// [BackupRepository] whose answers are set per test. Each call waits for
/// [gate] when it is set, so tests can observe the in-between states.
class FakeBackupRepository implements BackupRepository {
  Result<String> pingResult = const Result.ok('2026-12-27T10:00:00.000Z');
  Result<DashboardStats> statsResult = const Result.ok(stats);
  Result<int> backupResult = const Result.ok(87);
  Result<int> restoreResult = const Result.ok(42);
  Completer<void>? gate;
  final calls = <String>[];
  BackupEndpoint? lastEndpoint;

  Future<T> _answer<T>(String call, BackupEndpoint endpoint, T result) async {
    calls.add(call);
    lastEndpoint = endpoint;
    await gate?.future;
    return result;
  }

  @override
  Future<Result<String>> ping(BackupEndpoint endpoint) =>
      _answer('ping', endpoint, pingResult);

  @override
  Future<Result<DashboardStats>> dashboardStats(BackupEndpoint endpoint) =>
      _answer('stats', endpoint, statsResult);

  @override
  Future<Result<int>> backup(BackupEndpoint endpoint) =>
      _answer('backup', endpoint, backupResult);

  @override
  Future<Result<int>> restore(BackupEndpoint endpoint) =>
      _answer('restore', endpoint, restoreResult);
}

class FakeAppInfoRepository implements AppInfoRepository {
  FakeAppInfoRepository([this.result = const Result.ok(appInfo)]);

  static const appInfo = AppInfo(version: '1.0.0', backupSchemaVersion: 6);

  final Result<AppInfo> result;

  @override
  int get backupSchemaVersion => 6;

  @override
  Future<Result<AppInfo>> load() async => result;
}

class FakeDemoDataRepository implements DemoDataRepository {
  int seeded = 0;

  @override
  Future<Result<void>> replaceWithDemoData() async {
    seeded++;
    return const Result.ok(null);
  }
}

/// [ReminderNotificationToggle] over a [FakeSettingsRepository]: turning
/// it on stores `true` only when [grantOnRequest]; [error] makes every
/// call fail.
class FakeNotificationToggle implements ReminderNotificationToggle {
  FakeNotificationToggle(this._settings, {this.isSupported = true});

  final FakeSettingsRepository _settings;

  @override
  final bool isSupported;

  /// Whether the user grants the permission when asked.
  bool grantOnRequest = true;

  /// When set, every call fails with it (and changes nothing).
  Exception? error;

  /// When set, each call waits for it, so tests can see the running state.
  Completer<void>? gate;

  /// The values passed to [setEnabled], in order.
  final calls = <bool>[];

  @override
  Future<Result<bool>> setEnabled(bool enabled) async {
    calls.add(enabled);
    await gate?.future;
    if (error case final error?) return Result.error(error);
    if (enabled && !grantOnRequest) return const Result.ok(false);
    return switch (await _settings.setNotificationsEnabled(enabled)) {
      Ok() => Result.ok(enabled),
      Error(:final error) => Result.error(error),
    };
  }
}

/// The fakes of one test and a [SettingsViewModel] over them.
class SettingsFixture {
  SettingsFixture({
    AppSettings settings = const AppSettings(),
    this.appInfoResult = const Result.ok(FakeAppInfoRepository.appInfo),
    bool notificationsSupported = true,
  }) : settings = FakeSettingsRepository(settings) {
    notifications = FakeNotificationToggle(
      this.settings,
      isSupported: notificationsSupported,
    );
  }

  final FakeSettingsRepository settings;
  late final FakeNotificationToggle notifications;
  final Result<AppInfo> appInfoResult;
  final backup = FakeBackupRepository();
  final demoData = FakeDemoDataRepository();

  SettingsViewModel viewModel() => SettingsViewModel(
    settingsRepository: settings,
    backupRepository: backup,
    appInfoRepository: FakeAppInfoRepository(appInfoResult),
    demoDataRepository: demoData,
    notificationToggle: notifications,
  );
}
