import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/app_info_repository.dart';
import '../data/repositories/app_info_repository_local.dart';
import '../data/repositories/backup_repository.dart';
import '../data/repositories/backup_repository_unavailable.dart';
import '../data/repositories/demo_data_repository.dart';
import '../data/repositories/demo_data_repository_local.dart';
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
import '../data/services/database/app_database.dart';
import '../data/services/settings/settings_service.dart';
import '../domain/use_cases/add_refuel_use_case.dart';
import '../domain/use_cases/add_service_use_case.dart';

/// The app's services, repositories and use cases, to put above
/// `MaterialApp.router` in a `MultiProvider`.
///
/// Repositories are exposed by their interface type, so ViewModels read
/// `context.read<VehicleRepository>()` and tests can swap in fakes.
/// [database] defaults to the on-device drift database; tests pass an
/// in-memory one. The database is closed when the providers are disposed.
/// [preferences] defaults to the platform shared_preferences store; tests
/// pass one backed by `InMemorySharedPreferencesAsync`.
List<SingleChildWidget> providersLocal({
  AppDatabase? database,
  SharedPreferencesAsync? preferences,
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
  Provider<AppInfoRepository>(
    create: (_) => AppInfoRepositoryLocal(service: const AppInfoService()),
  ),
  // Phase 5 replaces this with the real backup client (see
  // BackupRepository).
  Provider<BackupRepository>(
    create: (_) => const BackupRepositoryUnavailable(),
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
];
