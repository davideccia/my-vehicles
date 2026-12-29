import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/config/dependencies.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/notifications/notification_service.dart';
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
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Pumps the real router over `providersLocal()` on an in-memory database,
/// in a 400dp-wide window.
Future<GoRouter> _pumpApp(WidgetTester tester) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 800);
  addTearDown(tester.view.reset);
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final router = buildRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: providersLocal(
        database: AppDatabase(NativeDatabase.memory()),
        preferences: SharedPreferencesAsync(),
        notificationService: const NoopNotificationService(),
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
}
