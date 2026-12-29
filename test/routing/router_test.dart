import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/config/dependencies.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/notifications/notification_service.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/routing/router.dart';
import 'package:my_vehicles/routing/routes.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/refuels/views/refuels_screen.dart';
import 'package:my_vehicles/ui/reminders/views/reminders_screen.dart';
import 'package:my_vehicles/ui/reports/views/reports_screen.dart';
import 'package:my_vehicles/ui/service_types/views/service_types_screen.dart';
import 'package:my_vehicles/ui/services/views/services_screen.dart';
import 'package:my_vehicles/ui/settings/views/settings_screen.dart';
import 'package:my_vehicles/ui/shell/views/adaptive_shell.dart';
import 'package:my_vehicles/ui/vehicles/views/vehicles_screen.dart';
import 'package:my_vehicles/utils/result.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../domain/use_cases/odometer_fixtures.dart';
import '../helpers/fake_notifications.dart';

/// Pumps the real router over `providersLocal()` on an in-memory database
/// that [seed] fills first, in a 400dp-wide window.
Future<GoRouter> _pumpApp(
  WidgetTester tester, {
  NotificationService notifications = const NoopNotificationService(),
  Future<void> Function(VehicleRepositoryLocal vehicles)? seed,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 800);
  addTearDown(tester.view.reset);
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final database = AppDatabase(NativeDatabase.memory());
  await seed?.call(VehicleRepositoryLocal(database: database));
  final router = buildRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: providersLocal(
        database: database,
        preferences: SharedPreferencesAsync(),
        notificationService: notifications,
      ),
      child: MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('it'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  // Unmount before the test ends, so the ViewModels cancel their database
  // streams and the database closes.
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  return router;
}

/// Adds two vehicles, Fiat 500 AA000AA and Fiat Panda BB111BB; returns
/// their ids.
Future<(String, String)> _twoVehicles(VehicleRepositoryLocal vehicles) async {
  String id(Result<Vehicle> result) => (result as Ok<Vehicle>).value.id;
  final fiat = id(await vehicles.add(testVehicle()));
  final panda = id(
    await vehicles.add(
      testVehicle().copyWith(model: 'Panda', plateNumber: 'BB111BB'),
    ),
  );
  return (fiat, panda);
}

/// The labels of the selected vehicle filter chips.
List<String> _selectedChips(WidgetTester tester) => [
  for (final chip in tester.widgetList<FilterChip>(find.byType(FilterChip)))
    if (chip.selected) (chip.label as Text).data!,
];

Finder _inBar(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('starts on Veicoli inside the shell', (tester) async {
    final router = await _pumpApp(tester);

    expect(router.state.matchedLocation, Routes.vehicles);
    expect(find.byType(AdaptiveShell), findsOneWidget);
    expect(find.byType(VehiclesScreen), findsOneWidget);
  });

  testWidgets('each tab shows its screen', (tester) async {
    final router = await _pumpApp(tester);

    for (final (label, screen, path) in [
      ('Rifornimenti', RefuelsScreen, Routes.refuels),
      ('Interventi', ServicesScreen, Routes.services),
      ('Report', ReportsScreen, Routes.reports),
      ('Opzioni', SettingsScreen, Routes.settings),
      ('Veicoli', VehiclesScreen, Routes.vehicles),
    ]) {
      await tester.tap(_inBar(label));
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget, reason: label);
      expect(router.state.matchedLocation, path);
    }
  });

  testWidgets('Tipologie is a sub-route: bar stays, back returns', (
    tester,
  ) async {
    final router = await _pumpApp(tester);
    await tester.tap(_inBar('Interventi'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Tipologie'));
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, Routes.serviceTypes);
    expect(find.byType(ServiceTypesScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byTooltip('Indietro'));
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, Routes.services);
    expect(find.byType(ServicesScreen), findsOneWidget);
  });

  testWidgets('Promemoria is a sub-route: bar stays, back returns', (
    tester,
  ) async {
    final router = await _pumpApp(tester);
    await tester.tap(_inBar('Interventi'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Promemoria'));
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, Routes.serviceReminders);
    expect(find.byType(RemindersScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byTooltip('Indietro'));
    await tester.pumpAndSettle();
    expect(find.byType(ServicesScreen), findsOneWidget);
  });

  testWidgets('a deep link to a sub-route opens it inside its tab', (
    tester,
  ) async {
    final router = await _pumpApp(tester);

    router.go(Routes.serviceReminders);
    await tester.pumpAndSettle();

    expect(find.byType(RemindersScreen), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 2);
  });

  group('reminders of a vehicle', () {
    testWidgets('?vehicle= starts the list filtered on it', (tester) async {
      late String panda;
      final router = await _pumpApp(
        tester,
        seed: (vehicles) async => (_, panda) = await _twoVehicles(vehicles),
      );

      router.go(Routes.serviceRemindersFor(panda));
      await tester.pumpAndSettle();

      expect(find.byType(RemindersScreen), findsOneWidget);
      expect(_selectedChips(tester), ['Fiat Panda']);
    });

    testWidgets('an unknown vehicle lists every vehicle', (tester) async {
      final router = await _pumpApp(tester, seed: _twoVehicles);

      router.go(Routes.serviceRemindersFor('gone'));
      await tester.pumpAndSettle();

      expect(find.byType(RemindersScreen), findsOneWidget);
      expect(_selectedChips(tester), ['Tutti i veicoli']);
    });

    testWidgets('another vehicle in the location swaps the filter', (
      tester,
    ) async {
      late String fiat;
      late String panda;
      final router = await _pumpApp(
        tester,
        seed: (vehicles) async => (fiat, panda) = await _twoVehicles(vehicles),
      );
      router.go(Routes.serviceRemindersFor(fiat));
      await tester.pumpAndSettle();
      expect(_selectedChips(tester), ['Fiat 500']);

      router.go(Routes.serviceRemindersFor(panda));
      await tester.pumpAndSettle();
      expect(_selectedChips(tester), ['Fiat Panda']);
    });
  });

  group('notification taps', () {
    testWidgets('a tap while the app runs opens the reminders of its '
        'vehicle', (tester) async {
      final notifications = FakeNotificationService();
      late String panda;
      final router = await _pumpApp(
        tester,
        notifications: notifications,
        seed: (vehicles) async => (_, panda) = await _twoVehicles(vehicles),
      );
      expect(find.byType(VehiclesScreen), findsOneWidget);

      notifications.tap(Routes.serviceRemindersFor(panda));
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, Routes.serviceReminders);
      expect(find.byType(RemindersScreen), findsOneWidget);
      expect(_selectedChips(tester), ['Fiat Panda']);
    });

    testWidgets('a tap on the vehicle already shown resets a changed '
        'filter', (tester) async {
      final notifications = FakeNotificationService();
      late String panda;
      await _pumpApp(
        tester,
        notifications: notifications,
        seed: (vehicles) async => (_, panda) = await _twoVehicles(vehicles),
      );
      notifications.tap(Routes.serviceRemindersFor(panda));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Fiat 500'));
      await tester.pumpAndSettle();
      expect(_selectedChips(tester), isNot(['Fiat Panda']));

      notifications.tap(Routes.serviceRemindersFor(panda));
      await tester.pumpAndSettle();

      expect(find.byType(RemindersScreen), findsOneWidget);
      expect(_selectedChips(tester), ['Fiat Panda']);
    });

    testWidgets('a tap that is not a reminders location is ignored', (
      tester,
    ) async {
      final notifications = FakeNotificationService();
      final router = await _pumpApp(tester, notifications: notifications);

      for (final payload in [
        Routes.settings,
        'https://example.com${Routes.serviceReminders}',
        '${Routes.serviceReminders}?other=1',
        'not a location',
      ]) {
        notifications.tap(payload);
        await tester.pumpAndSettle();
        expect(router.state.matchedLocation, Routes.vehicles, reason: payload);
      }
    });

    testWidgets('the tap that launched the app is the first location', (
      tester,
    ) async {
      final notifications = FakeNotificationService();
      final router = await _pumpApp(
        tester,
        notifications: notifications,
        seed: (vehicles) async {
          final (_, panda) = await _twoVehicles(vehicles);
          notifications.launch = Routes.serviceRemindersFor(panda);
        },
      );

      expect(router.state.matchedLocation, Routes.serviceReminders);
      expect(find.byType(RemindersScreen), findsOneWidget);
      expect(_selectedChips(tester), ['Fiat Panda']);

      // Only once: later navigation is not redirected.
      router.go(Routes.vehicles);
      await tester.pumpAndSettle();
      expect(find.byType(VehiclesScreen), findsOneWidget);
    });

    testWidgets('a launch payload that is not a reminders location is '
        'ignored', (tester) async {
      final notifications = FakeNotificationService()..launch = '/nowhere';
      final router = await _pumpApp(tester, notifications: notifications);

      expect(router.state.matchedLocation, Routes.vehicles);
    });
  });
}
