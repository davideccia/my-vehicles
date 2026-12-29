import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/app_info_repository.dart';
import '../data/repositories/app_info_repository_local.dart';
import '../data/repositories/backup_repository.dart';
import '../data/repositories/backup_repository_remote.dart';
import '../data/repositories/demo_data_repository.dart';
import '../data/repositories/demo_data_repository_local.dart';
import '../data/repositories/reminder_notification_repository.dart';
import '../data/repositories/reminder_notification_repository_local.dart';
import '../data/repositories/reports_repository.dart';
import '../data/repositories/reports_repository_local.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/settings_repository_local.dart';
import '../data/repositories/vehicle_refuel_repository.dart';
import '../data/repositories/vehicle_refuel_repository_local.dart';
import '../data/repositories/vehicle_repository.dart';
import '../data/repositories/vehicle_repository_local.dart';
import '../data/repositories/vehicle_service_reminder_repository.dart';
import '../data/repositories/vehicle_service_reminder_repository_local.dart';
import '../data/repositories/vehicle_service_repository.dart';
import '../data/repositories/vehicle_service_repository_local.dart';
import '../data/repositories/vehicle_service_type_repository.dart';
import '../data/repositories/vehicle_service_type_repository_local.dart';
import '../data/services/app_info/app_info_service.dart';
import '../data/services/backup/backup_api.dart';
import '../data/services/database/app_database.dart';
import '../data/services/database/backup_store.dart';
import '../data/services/notifications/notification_service.dart';
import '../data/services/notifications/notification_service_factory.dart';
import '../data/services/settings/settings_service.dart';
import '../domain/use_cases/add_refuel_use_case.dart';
import '../domain/use_cases/add_service_use_case.dart';
import '../domain/use_cases/reminder_notification_scheduler.dart';
import '../routing/routes.dart';

/// The app's services, repositories and use cases, to put above
/// `MaterialApp.router` in a `MultiProvider`.
///
/// Repositories are exposed by their interface type, so ViewModels read
/// `context.read<VehicleRepository>()` and tests can swap in fakes.
/// [database] defaults to the on-device drift database; tests pass an
/// in-memory one. The database is closed when the providers are disposed.
/// [preferences] defaults to the platform shared_preferences store; tests
/// pass one backed by `InMemorySharedPreferencesAsync`. [httpClient]
/// defaults to the platform `http.Client` used by the backup agent API;
/// tests pass a `MockClient`. It is closed when the providers are disposed.
/// [notificationService] defaults to the platform's
/// (`createNotificationService`); tests pass a fake or a
/// [NoopNotificationService], as the plugin is missing in tests.
///
/// The [ReminderNotificationScheduler] is created and started with the
/// providers, not on first read, and stopped when they are disposed.
List<SingleChildWidget> providersLocal({
  AppDatabase? database,
  SharedPreferencesAsync? preferences,
  http.Client? httpClient,
  NotificationService? notificationService,
}) => [
  Provider<AppDatabase>(
    create: (_) => database ?? AppDatabase(),
    dispose: (_, db) => db.close(),
  ),
  Provider<SettingsService>(
    create: (_) => SettingsService(preferences: preferences),
  ),
  Provider<SettingsRepository>(
    create: (context) =>
        SettingsRepositoryLocal(service: context.read<SettingsService>()),
    dispose: (_, repository) {
      if (repository is SettingsRepositoryLocal) repository.dispose();
    },
  ),
  Provider<VehicleRepository>(
    create: (context) =>
        VehicleRepositoryLocal(database: context.read<AppDatabase>()),
  ),
  Provider<VehicleRefuelRepository>(
    create: (context) =>
        VehicleRefuelRepositoryLocal(database: context.read<AppDatabase>()),
  ),
  Provider<VehicleServiceRepository>(
    create: (context) =>
        VehicleServiceRepositoryLocal(database: context.read<AppDatabase>()),
  ),
  Provider<VehicleServiceTypeRepository>(
    create: (context) => VehicleServiceTypeRepositoryLocal(
      database: context.read<AppDatabase>(),
    ),
  ),
  Provider<VehicleServiceReminderRepository>(
    create: (context) => VehicleServiceReminderRepositoryLocal(
      database: context.read<AppDatabase>(),
    ),
  ),
  Provider<ReportsRepository>(
    create: (context) =>
        ReportsRepositoryLocal(database: context.read<AppDatabase>()),
  ),
  Provider<AppInfoService>(create: (_) => const AppInfoService()),
  Provider<AppInfoRepository>(
    create: (context) =>
        AppInfoRepositoryLocal(service: context.read<AppInfoService>()),
  ),
  Provider<http.Client>(
    create: (_) => httpClient ?? http.Client(),
    dispose: (_, client) => client.close(),
  ),
  Provider<BackupApi>(
    create: (context) => BackupApi(
      client: context.read<http.Client>(),
      schemaVersion: kBackupSchemaVersion,
    ),
  ),
  Provider<BackupStore>(
    create: (context) => BackupStore(context.read<AppDatabase>()),
  ),
  Provider<BackupRepository>(
    create: (context) => BackupRepositoryRemote(
      api: context.read<BackupApi>(),
      store: context.read<BackupStore>(),
    ),
  ),
  Provider<DemoDataRepository>(
    create: (context) =>
        DemoDataRepositoryLocal(database: context.read<AppDatabase>()),
  ),
  Provider<AddRefuelUseCase>(
    create: (context) => AddRefuelUseCase(
      vehicleRepository: context.read(),
      refuelRepository: context.read(),
      serviceRepository: context.read(),
    ),
  ),
  Provider<AddServiceUseCase>(
    create: (context) => AddServiceUseCase(
      vehicleRepository: context.read(),
      refuelRepository: context.read(),
      serviceRepository: context.read(),
    ),
  ),
  Provider<NotificationService>(
    create: (_) => notificationService ?? createNotificationService(),
  ),
  Provider<ReminderNotificationRepository>(
    create: (context) => ReminderNotificationRepositoryLocal(
      service: context.read<NotificationService>(),
      remindersPath: Routes.serviceReminders,
    ),
  ),
  Provider<ReminderNotificationScheduler>(
    lazy: false,
    create: (context) => ReminderNotificationScheduler(
      vehicleRepository: context.read(),
      refuelRepository: context.read(),
      serviceRepository: context.read(),
      serviceTypeRepository: context.read(),
      reminderRepository: context.read(),
      settingsRepository: context.read(),
      notificationRepository: context.read(),
    )..start(),
    dispose: (_, scheduler) => scheduler.dispose(),
  ),
];
