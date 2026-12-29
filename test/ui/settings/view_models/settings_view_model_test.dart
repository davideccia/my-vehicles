import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/app_info.dart';
import 'package:my_vehicles/domain/models/app_settings.dart';
import 'package:my_vehicles/domain/models/app_theme_mode.dart';
import 'package:my_vehicles/domain/models/backup_endpoint.dart';
import 'package:my_vehicles/domain/models/backup_error.dart';
import 'package:my_vehicles/ui/settings/view_models/backup_states.dart';
import 'package:my_vehicles/ui/settings/view_models/settings_view_model.dart';
import 'package:my_vehicles/utils/result.dart';

import '../settings_fakes.dart';

const _configured = AppSettings(
  locale: 'it',
  themeMode: AppThemeMode.dark,
  backupAgentUrl: validUrl,
  backupApiKey: 'secret',
);

void main() {
  late SettingsFixture fixture;
  late SettingsViewModel viewModel;

  Future<void> create({AppSettings settings = _configured}) async {
    fixture = SettingsFixture(settings: settings);
    viewModel = fixture.viewModel();
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
  }

  group('settings', () {
    test('loads the stored values and the app info', () async {
      await create();

      expect(viewModel.loaded, isTrue);
      expect(viewModel.locale, 'it');
      expect(viewModel.themeMode, AppThemeMode.dark);
      expect(viewModel.backupUrl, validUrl);
      expect(viewModel.apiKey, 'secret');
      expect(viewModel.appInfo, FakeAppInfoRepository.appInfo);
    });

    test('an empty or unknown locale shows as Italian', () async {
      await create(settings: const AppSettings());
      expect(viewModel.locale, 'it');
    });

    test('locale and theme are stored and followed live', () async {
      await create();

      await viewModel.setLocale.execute('en');
      await viewModel.setThemeMode.execute(AppThemeMode.light);
      await pumpEventQueue();

      expect(fixture.settings.writes, ['locale=en', 'theme=light']);
      expect(viewModel.locale, 'en');
      expect(viewModel.themeMode, AppThemeMode.light);
    });

    test('URL and key edits are stored and validated at once', () async {
      await create(settings: const AppSettings());
      expect(viewModel.inputsValid, isFalse);

      viewModel.setBackupAgentUrl('ftp://x');
      expect(viewModel.urlValid, isFalse);
      viewModel.setBackupAgentUrl(validUrl);
      expect(viewModel.urlValid, isTrue);
      expect(viewModel.inputsValid, isFalse);
      viewModel.setBackupApiKey('k');
      expect(viewModel.inputsValid, isTrue);
      await pumpEventQueue();

      expect(fixture.settings.writes, [
        'url=ftp://x',
        'url=$validUrl',
        'key=k',
      ]);
    });

    test('a failed URL or key write raises saveFailed', () async {
      await create(settings: const AppSettings());
      fixture.settings.writeError = Exception('disk full');

      viewModel.setBackupAgentUrl(validUrl);
      await pumpEventQueue();

      expect(viewModel.saveFailed, isTrue);
      expect(viewModel.backupUrl, validUrl);
      viewModel.clearSaveFailed();
      expect(viewModel.saveFailed, isFalse);

      viewModel.setBackupApiKey('k');
      await pumpEventQueue();
      expect(viewModel.saveFailed, isTrue);
    });

    test('a failed locale or theme write raises saveFailed', () async {
      await create();
      fixture.settings.writeError = Exception('disk full');

      await viewModel.setLocale.execute('en');

      expect(viewModel.saveFailed, isTrue);
      expect(viewModel.setLocale.error, isTrue);
      expect(viewModel.locale, 'it');
      viewModel.clearSaveFailed();

      await viewModel.setThemeMode.execute(AppThemeMode.light);
      expect(viewModel.saveFailed, isTrue);
      expect(viewModel.themeMode, AppThemeMode.dark);
    });

    test('a stream error before the first value still fills the fields '
        'when the value arrives', () async {
      fixture = SettingsFixture();
      final stream = StreamController<AppSettings>();
      addTearDown(stream.close);
      fixture.settings.watchOverride = stream.stream;
      viewModel = fixture.viewModel();
      addTearDown(viewModel.dispose);

      stream.addError(Exception('read failed'));
      await pumpEventQueue();
      expect(viewModel.loaded, isTrue);
      expect(viewModel.backupUrl, isEmpty);

      stream.add(_configured);
      await pumpEventQueue();
      expect(viewModel.backupUrl, validUrl);
      expect(viewModel.apiKey, 'secret');
      expect(viewModel.themeMode, AppThemeMode.dark);

      stream.add(_configured.copyWith(backupAgentUrl: 'http://other'));
      await pumpEventQueue();
      expect(viewModel.backupUrl, validUrl);
    });

    test(
      'the schema version is known before and without the app version',
      () async {
        fixture = SettingsFixture(
          appInfoResult: Result.error(Exception('no package info')),
        );
        viewModel = fixture.viewModel();
        addTearDown(viewModel.dispose);
        expect(
          viewModel.appInfo,
          const AppInfo(version: null, backupSchemaVersion: 6),
        );
        await pumpEventQueue();
        expect(viewModel.appInfo.version, isNull);
        expect(viewModel.appInfo.backupSchemaVersion, 6);
      },
    );

    test(
      'field errors show only for a typed invalid URL or a missing key',
      () async {
        await create(settings: const AppSettings());
        expect(viewModel.showUrlError, isFalse);
        expect(viewModel.showApiKeyError, isFalse);

        viewModel.setBackupAgentUrl('nope');
        expect(viewModel.showUrlError, isTrue);
        expect(viewModel.showApiKeyError, isFalse);

        viewModel.setBackupAgentUrl(validUrl);
        expect(viewModel.showUrlError, isFalse);
        expect(viewModel.showApiKeyError, isTrue);

        viewModel.setBackupApiKey('k');
        expect(viewModel.showApiKeyError, isFalse);
      },
    );

    test('seedDemoData replaces the data', () async {
      await create();
      await viewModel.seedDemoData.execute();
      expect(fixture.demoData.seeded, 1);
    });
  });

  group('notifications', () {
    test('follow the stored switch and the platform support', () async {
      await create(settings: const AppSettings(notificationsEnabled: true));
      expect(viewModel.notificationsSupported, isTrue);
      expect(viewModel.notificationsEnabled, isTrue);

      fixture = SettingsFixture(notificationsSupported: false);
      final unsupported = fixture.viewModel();
      addTearDown(unsupported.dispose);
      expect(unsupported.notificationsSupported, isFalse);
    });

    test('turning on with the permission granted stores true', () async {
      await create();

      final result = await viewModel.setNotificationsEnabled.run(true);
      await pumpEventQueue();

      expect(result, isA<Ok<bool>>().having((r) => r.value, 'value', true));
      expect(fixture.notifications.calls, [true]);
      expect(viewModel.notificationsEnabled, isTrue);
      expect(viewModel.saveFailed, isFalse);
    });

    test('turning on with the permission denied stays off', () async {
      await create();
      fixture.notifications.grantOnRequest = false;

      final result = await viewModel.setNotificationsEnabled.run(true);
      await pumpEventQueue();

      expect(result, isA<Ok<bool>>().having((r) => r.value, 'value', false));
      expect(fixture.settings.writes, isEmpty);
      expect(viewModel.notificationsEnabled, isFalse);
      expect(viewModel.saveFailed, isFalse);
    });

    test('turning off stores false', () async {
      await create(settings: const AppSettings(notificationsEnabled: true));

      await viewModel.setNotificationsEnabled.execute(false);
      await pumpEventQueue();

      expect(fixture.settings.writes, ['notifications=false']);
      expect(viewModel.notificationsEnabled, isFalse);
    });

    test('a failure raises saveFailed and changes nothing', () async {
      await create();
      fixture.notifications.error = Exception('no channel');

      await viewModel.setNotificationsEnabled.execute(true);
      await pumpEventQueue();

      expect(viewModel.setNotificationsEnabled.error, isTrue);
      expect(viewModel.saveFailed, isTrue);
      expect(viewModel.notificationsEnabled, isFalse);
    });

    test('is running while the permission is asked', () async {
      await create();
      final gate = fixture.notifications.gate = Completer<void>();

      final run = viewModel.setNotificationsEnabled.execute(true);
      expect(viewModel.setNotificationsEnabled.running, isTrue);
      gate.complete();
      await run;
      expect(viewModel.setNotificationsEnabled.running, isFalse);
    });
  });

  group('ping', () {
    test('success shows the timestamp, then loads the stats', () async {
      await create();
      fixture.backup.gate = Completer();

      final done = viewModel.ping.execute();
      expect(viewModel.pingState, isA<PingLoading>());
      expect(viewModel.canPing, isFalse);
      fixture.backup.gate!.complete();
      await done;

      expect(
        viewModel.pingState,
        const PingSuccess('2026-12-27T10:00:00.000Z'),
      );
      expect(viewModel.statsState, const StatsSuccess(stats));
      expect(fixture.backup.calls, ['ping', 'stats']);
      expect(
        fixture.backup.lastEndpoint,
        const BackupEndpoint(url: validUrl, apiKey: 'secret'),
      );
    });

    test('failure keeps the error and skips the stats', () async {
      await create();
      fixture.backup.pingResult = const Result.error(BackupServerError(401));

      await viewModel.ping.execute();

      expect(viewModel.pingState, const PingFailure(BackupServerError(401)));
      expect(viewModel.statsState, isA<StatsIdle>());
      expect(fixture.backup.calls, ['ping']);
    });

    test('is a no-op while the inputs are invalid', () async {
      await create(settings: const AppSettings(backupAgentUrl: validUrl));

      await viewModel.ping.execute();

      expect(viewModel.pingState, isA<PingIdle>());
      expect(fixture.backup.calls, isEmpty);
    });

    test('an answer arriving after an edit is dropped', () async {
      await create();
      fixture.backup.gate = Completer();

      final done = viewModel.ping.execute();
      viewModel.setBackupApiKey('other');
      fixture.backup.gate!.complete();
      await done;

      expect(viewModel.pingState, isA<PingIdle>());
      expect(viewModel.statsState, isA<StatsIdle>());
    });
  });

  group('stats', () {
    test('a new ping sets the loaded stats back to idle', () async {
      await create();
      await viewModel.ping.execute();
      expect(viewModel.statsState, const StatsSuccess(stats));
      fixture.backup.gate = Completer();

      final done = viewModel.ping.execute();
      expect(viewModel.pingState, isA<PingLoading>());
      expect(viewModel.statsState, isA<StatsIdle>());
      fixture.backup.gate!.complete();
      await done;

      expect(viewModel.statsState, const StatsSuccess(stats));
    });

    test('reload goes through loading to success', () async {
      await create();
      fixture.backup.gate = Completer();

      final done = viewModel.reloadStats.execute();
      expect(viewModel.statsState, isA<StatsLoading>());
      expect(viewModel.canReloadStats, isFalse);
      fixture.backup.gate!.complete();
      await done;

      expect(viewModel.statsState, const StatsSuccess(stats));
      expect(fixture.backup.calls, ['stats']);
    });

    test('reload failure is kept', () async {
      await create();
      fixture.backup.statsResult = const Result.error(BackupEmptyResponse());

      await viewModel.reloadStats.execute();

      expect(viewModel.statsState, const StatsFailure(BackupEmptyResponse()));
    });
  });

  group('backup', () {
    test(
      'success: ping done, upload done with the count, stats reloaded',
      () async {
        await create();
        fixture.backup.gate = Completer();

        final done = viewModel.backup.execute();
        expect(
          viewModel.backupState,
          const OperationProgress([
            OperationStep(OperationStepKey.ping, OperationStepRunning()),
          ], isFinished: false),
        );
        expect(viewModel.canBackup, isFalse);
        fixture.backup.gate!.complete();
        await done;

        expect(
          viewModel.backupState,
          const OperationProgress([
            OperationStep(OperationStepKey.ping, OperationStepDone()),
            OperationStep(OperationStepKey.upload, OperationStepDone(87)),
          ], isFinished: true),
        );
        expect(fixture.backup.calls, ['ping', 'backup', 'stats']);
        expect(viewModel.canBackup, isFalse);

        viewModel.resetBackupState();
        expect(viewModel.backupState, isA<OperationIdle>());
        expect(viewModel.canBackup, isTrue);
      },
    );

    test('ping failure finishes on the ping step', () async {
      await create();
      fixture.backup.pingResult = const Result.error(BackupUnreachable());

      await viewModel.backup.execute();

      expect(
        viewModel.backupState,
        const OperationProgress([
          OperationStep(
            OperationStepKey.ping,
            OperationStepFailed(BackupUnreachable()),
          ),
        ], isFinished: true),
      );
      expect(fixture.backup.calls, ['ping']);
    });

    test('upload failure finishes on the upload step', () async {
      await create();
      fixture.backup.backupResult = const Result.error(BackupServerError(500));

      await viewModel.backup.execute();

      expect(
        viewModel.backupState,
        const OperationProgress([
          OperationStep(OperationStepKey.ping, OperationStepDone()),
          OperationStep(
            OperationStepKey.upload,
            OperationStepFailed(BackupServerError(500)),
          ),
        ], isFinished: true),
      );
      expect(fixture.backup.calls, ['ping', 'backup']);
    });
  });

  group('restore', () {
    test('ping failure finishes on the ping step', () async {
      await create();
      fixture.backup.pingResult = const Result.error(BackupVersionMismatch());

      await viewModel.restore.execute();

      expect(
        viewModel.restoreState,
        const OperationProgress([
          OperationStep(
            OperationStepKey.ping,
            OperationStepFailed(BackupVersionMismatch()),
          ),
        ], isFinished: true),
      );
      expect(fixture.backup.calls, ['ping']);
    });

    test('import failure finishes on the import step', () async {
      await create();
      fixture.backup.restoreResult = const Result.error(BackupEmptyResponse());
      fixture.backup.gate = Completer();

      final done = viewModel.restore.execute();
      expect(
        viewModel.restoreState,
        const OperationProgress([
          OperationStep(OperationStepKey.ping, OperationStepRunning()),
        ], isFinished: false),
      );
      expect(viewModel.canRestore, isFalse);
      fixture.backup.gate!.complete();
      await done;

      expect(
        viewModel.restoreState,
        const OperationProgress([
          OperationStep(OperationStepKey.ping, OperationStepDone()),
          OperationStep(
            OperationStepKey.import,
            OperationStepFailed(BackupEmptyResponse()),
          ),
        ], isFinished: true),
      );
      expect(fixture.backup.calls, ['ping', 'restore']);
    });

    test('success: import done with the count, no stats reload', () async {
      await create();

      await viewModel.restore.execute();

      expect(
        viewModel.restoreState,
        const OperationProgress([
          OperationStep(OperationStepKey.ping, OperationStepDone()),
          OperationStep(OperationStepKey.import, OperationStepDone(42)),
        ], isFinished: true),
      );
      expect(fixture.backup.calls, ['ping', 'restore']);
      viewModel.resetRestoreState();
      expect(viewModel.canRestore, isTrue);
    });
  });

  test('URL and key edits reset every backup state', () async {
    await create();
    await viewModel.ping.execute();
    await viewModel.backup.execute();
    await viewModel.restore.execute();

    viewModel.setBackupAgentUrl('http://nas.local');

    expect(viewModel.pingState, isA<PingIdle>());
    expect(viewModel.statsState, isA<StatsIdle>());
    expect(viewModel.backupState, isA<OperationIdle>());
    expect(viewModel.restoreState, isA<OperationIdle>());

    await viewModel.ping.execute();
    viewModel.setBackupApiKey('new');
    expect(viewModel.pingState, isA<PingIdle>());
    expect(viewModel.statsState, isA<StatsIdle>());
  });

  test('a key edit resets a finished backup and restore too', () async {
    await create();
    await viewModel.backup.execute();
    await viewModel.restore.execute();

    viewModel.setBackupApiKey('new');

    expect(viewModel.backupState, isA<OperationIdle>());
    expect(viewModel.restoreState, isA<OperationIdle>());
    expect(viewModel.statsState, isA<StatsIdle>());
  });

  test('stats, backup and restore are no-ops with a blank URL', () async {
    await create(settings: const AppSettings(backupApiKey: 'secret'));

    await viewModel.reloadStats.execute();
    await viewModel.backup.execute();
    await viewModel.restore.execute();

    expect(viewModel.statsState, isA<StatsIdle>());
    expect(viewModel.backupState, isA<OperationIdle>());
    expect(viewModel.restoreState, isA<OperationIdle>());
    expect(fixture.backup.calls, isEmpty);
  });
}
