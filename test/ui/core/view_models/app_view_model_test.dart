import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/use_cases/reminder_notification_scheduler.dart';
import 'package:my_vehicles/ui/core/view_models/app_view_model.dart';

import '../../settings/settings_fakes.dart';

/// Records the resume calls; nothing else is used by [AppViewModel].
class _FakeScheduler implements ReminderNotificationScheduler {
  int refreshes = 0;
  int permissionChecks = 0;

  @override
  void refresh() => refreshes++;

  @override
  Future<void> checkPermissionOnResume() async => permissionChecks++;

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('resuming the app refreshes the reminder notifications', () async {
    final binding = TestWidgetsFlutterBinding.instance
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final scheduler = _FakeScheduler();
    final viewModel = AppViewModel(
      settingsRepository: FakeSettingsRepository(),
      systemLanguageCode: 'it',
      notificationScheduler: scheduler,
    );
    addTearDown(viewModel.dispose);

    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(scheduler.refreshes, 0, reason: 'not yet resumed');
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpEventQueue();

    expect(scheduler.refreshes, 1);
    expect(scheduler.permissionChecks, 1);
  });

  test('stops listening once disposed', () async {
    final binding = TestWidgetsFlutterBinding.instance
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final scheduler = _FakeScheduler();
    AppViewModel(
      settingsRepository: FakeSettingsRepository(),
      systemLanguageCode: 'it',
      notificationScheduler: scheduler,
    ).dispose();

    binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpEventQueue();

    expect(scheduler.refreshes, 0);
  });
}
