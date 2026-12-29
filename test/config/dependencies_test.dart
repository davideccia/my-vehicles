import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/config/dependencies.dart';
import 'package:my_vehicles/data/repositories/reminder_notification_repository.dart';
import 'package:my_vehicles/data/repositories/reports_repository.dart';
import 'package:my_vehicles/data/repositories/settings_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_reminder_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/notifications/notification_service.dart';
import 'package:my_vehicles/data/services/settings/settings_service.dart';
import 'package:my_vehicles/domain/use_cases/add_refuel_use_case.dart';
import 'package:my_vehicles/domain/use_cases/add_service_use_case.dart';
import 'package:my_vehicles/domain/use_cases/reminder_notification_scheduler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../helpers/fake_notifications.dart';

void main() {
  testWidgets('providersLocal resolves every dependency', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    late BuildContext captured;
    await tester.pumpWidget(
      MultiProvider(
        providers: providersLocal(
          database: AppDatabase(NativeDatabase.memory()),
          preferences: SharedPreferencesAsync(),
          notificationService: FakeNotificationService(),
        ),
        child: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(captured.read<AppDatabase>(), isA<AppDatabase>());
    expect(captured.read<SettingsService>(), isA<SettingsService>());
    expect(captured.read<SettingsRepository>(), isA<SettingsRepository>());
    expect(captured.read<VehicleRepository>(), isA<VehicleRepository>());
    expect(
      captured.read<VehicleRefuelRepository>(),
      isA<VehicleRefuelRepository>(),
    );
    expect(
      captured.read<VehicleServiceRepository>(),
      isA<VehicleServiceRepository>(),
    );
    expect(
      captured.read<VehicleServiceTypeRepository>(),
      isA<VehicleServiceTypeRepository>(),
    );
    expect(
      captured.read<VehicleServiceReminderRepository>(),
      isA<VehicleServiceReminderRepository>(),
    );
    expect(captured.read<ReportsRepository>(), isA<ReportsRepository>());
    expect(captured.read<AddRefuelUseCase>(), isA<AddRefuelUseCase>());
    expect(captured.read<AddServiceUseCase>(), isA<AddServiceUseCase>());
    expect(captured.read<NotificationService>(), isA<NotificationService>());
    expect(captured.read<ReminderNotificationRepository>().isSupported, isTrue);
    expect(
      captured.read<ReminderNotificationScheduler>(),
      isA<ReminderNotificationScheduler>(),
    );

    // Unmounting disposes the providers, closing the database.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('the notification scheduler starts with the app', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final service = FakeNotificationService();
    await tester.pumpWidget(
      MultiProvider(
        providers: providersLocal(
          database: AppDatabase(NativeDatabase.memory()),
          preferences: SharedPreferencesAsync(),
          notificationService: service,
        ),
        child: const SizedBox(),
      ),
    );
    // Nothing reads the scheduler: the plan inputs load, then the
    // debounce elapses and the disabled default cancels everything.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));

    expect(service.cancelAllCount, 1);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
