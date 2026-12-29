import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_reminder_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_type_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/domain/use_cases/add_service_use_case.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/reminders/view_models/reminders_view_model.dart';
import 'package:my_vehicles/ui/service_types/view_models/service_types_view_model.dart';
import 'package:my_vehicles/ui/services/view_models/services_view_model.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../../domain/use_cases/odometer_fixtures.dart';

/// An in-memory database with the repositories and ViewModels of the
/// Manutenzioni branch, for its screen tests.
///
/// Every database write must run inside `tester.runAsync`, since drift
/// works on real timers.
class ServicesFixture {
  ServicesFixture() : db = AppDatabase(NativeDatabase.memory()) {
    vehicles = VehicleRepositoryLocal(database: db);
    types = VehicleServiceTypeRepositoryLocal(database: db);
    refuels = VehicleRefuelRepositoryLocal(database: db);
    services = VehicleServiceRepositoryLocal(database: db);
    reminders = VehicleServiceReminderRepositoryLocal(database: db);
  }

  final AppDatabase db;
  late final VehicleRepositoryLocal vehicles;
  late final VehicleServiceTypeRepositoryLocal types;
  late final VehicleRefuelRepositoryLocal refuels;
  late final VehicleServiceRepositoryLocal services;
  late final VehicleServiceReminderRepositoryLocal reminders;

  ServicesViewModel servicesViewModel() => ServicesViewModel(
    serviceRepository: services,
    vehicleRepository: vehicles,
    serviceTypeRepository: types,
    addServiceUseCase: AddServiceUseCase(
      vehicleRepository: vehicles,
      refuelRepository: refuels,
      serviceRepository: services,
    ),
  );

  RemindersViewModel remindersViewModel({
    int pageSize = 20,
    bool loadAllPages = false,
    int Function()? today,
  }) => RemindersViewModel(
    today: today,
    reminderRepository: reminders,
    vehicleRepository: vehicles,
    serviceTypeRepository: types,
    refuelRepository: refuels,
    serviceRepository: services,
    pageSize: pageSize,
    loadAllPages: loadAllPages,
  );

  ServiceTypesViewModel serviceTypesViewModel() =>
      ServiceTypesViewModel(serviceTypeRepository: types);

  Future<Vehicle> addVehicle({
    String plate = 'AA000AA',
    String brand = 'Fiat',
    String model = 'Panda',
    String color = '#FF0000',
  }) async => _value(
    await vehicles.add(
      testVehicle().copyWith(
        plateNumber: plate,
        brand: brand,
        model: model,
        color: color,
      ),
    ),
  );

  Future<VehicleServiceType> addType(
    String label, {
    String icon = 'build',
  }) async => _value(
    await types.add(VehicleServiceType(id: '', icon: icon, label: label)),
  );

  Future<VehicleService> addService(
    String vehicleId,
    String typeId, {
    double amount = 120,
    int? odometer = 10000,
    String? notes,
    String? place,
  }) async => _value(
    await services.add(
      VehicleService(
        id: '',
        vehicleId: vehicleId,
        vehicleServiceTypeId: typeId,
        date: DateTime.utc(2026, 12, 15),
        amount: amount,
        odometer: odometer,
        notes: notes,
        place: place,
      ),
    ),
  );

  /// Adds a reminder every [every] km (none when null) and every
  /// [interval], created on [createdAt] (1 January 2025 by default).
  Future<VehicleServiceReminder> addReminder(
    String vehicleId,
    String typeId, {
    int? every = 10000,
    ReminderInterval? interval,
    DateTime? createdAt,
  }) async => _value(
    await reminders.add(
      VehicleServiceReminder(
        id: '',
        vehicleId: vehicleId,
        vehicleServiceTypeId: typeId,
        every: every,
        interval: interval,
        createdAt: createdAt ?? DateTime.utc(2025),
      ),
    ),
  );

  Future<void> addRefuel(String vehicleId, int odometer) async => _value(
    await refuels.add(testRefuel(vehicleId: vehicleId, odometer: odometer)),
  );
}

T _value<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => throw StateError('unexpected $error'),
};

/// Sets the test window to [size] logical pixels.
void setWindowSize(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
}

/// Wraps [child] in the app theme and Italian strings.
Widget testApp({Widget? child, RouterConfig<Object>? routerConfig}) =>
    routerConfig != null
    ? MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('it'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        routerConfig: routerConfig,
      )
    : MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('it'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        home: child,
      );

/// Lets the drift streams emit, then settles the frames.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.runAsync(pumpEventQueue);
  await tester.pumpAndSettle();
}
