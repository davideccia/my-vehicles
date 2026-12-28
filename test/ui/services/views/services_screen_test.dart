import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/routing/routes.dart';
import 'package:my_vehicles/ui/core/widgets/brand_mark.dart';
import 'package:my_vehicles/ui/core/widgets/empty_state.dart';
import 'package:my_vehicles/ui/core/widgets/record_dropdowns.dart';
import 'package:my_vehicles/ui/core/widgets/vehicle_filter_chips.dart';
import 'package:my_vehicles/ui/reminders/view_models/reminders_view_model.dart';
import 'package:my_vehicles/ui/reminders/views/reminder_card.dart';
import 'package:my_vehicles/ui/reminders/views/reminders_screen.dart';
import 'package:my_vehicles/ui/service_types/views/service_types_screen.dart';
import 'package:my_vehicles/ui/services/view_models/services_view_model.dart';
import 'package:my_vehicles/ui/services/views/service_card.dart';
import 'package:my_vehicles/ui/services/views/services_screen.dart';

import 'services_fixture.dart';

void main() {
  late ServicesFixture fixture;

  setUp(() => fixture = ServicesFixture());
  tearDown(() => fixture.db.close());

  /// Pumps the screen alone (no router) in a [size] window.
  Future<(ServicesViewModel, RemindersViewModel)> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(400, 800),
  }) async {
    setWindowSize(tester, size);
    final services = fixture.servicesViewModel();
    final reminders = fixture.remindersViewModel(
      pageSize: 2,
      loadAllPages: true,
    );
    addTearDown(services.dispose);
    addTearDown(reminders.dispose);
    await tester.pumpWidget(
      testApp(
        child: ServicesScreen(
          viewModel: services,
          remindersViewModel: reminders,
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Unmount first so the ViewModels stop listening before disposal.
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    return (services, reminders);
  }

  Finder inFilter(String label) => find.descendant(
    of: find.byType(VehicleFilterChips),
    matching: find.widgetWithText(FilterChip, label),
  );

  testWidgets('empty: message with the add action, no FAB', (tester) async {
    await fixture.addVehicle();
    await fixture.addType('Tagliando');
    await pumpScreen(tester);

    expect(find.text('Nessuna manutenzione aggiunta'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Aggiungi manutenzione'),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('no vehicles: brand symbol and Aggiungi veicolo, no FAB', (
    tester,
  ) async {
    await fixture.addType('Tagliando');
    await pumpScreen(tester);

    expect(find.byType(BrandSymbol), findsOneWidget);
    expect(find.text('Nessun veicolo aggiunto'), findsOneWidget);
    expect(find.text('Nessuna manutenzione aggiunta'), findsNothing);
    expect(
      find.widgetWithText(FilledButton, 'Aggiungi veicolo'),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('no service types: points to Tipologie, no form, no FAB', (
    tester,
  ) async {
    await fixture.addVehicle();
    await pumpScreen(tester);

    expect(find.text('Nessuna tipologia aggiunta'), findsOneWidget);
    expect(find.text('Nessuna manutenzione aggiunta'), findsNothing);
    expect(
      find.widgetWithText(FilledButton, 'Aggiungi tipologia'),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('a service card shows type, vehicle, amount, km, notes, place', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    final oil = await fixture.addType('Tagliando', icon: 'tire_repair');
    await fixture.addService(
      panda.id,
      oil.id,
      amount: 289,
      odometer: 61200,
      notes: 'Filtri aria\nseconda riga',
      place: 'Officina Rossi',
    );
    await pumpScreen(tester);

    final card = find.byType(ServiceCard);
    expect(card, findsOneWidget);
    for (final text in [
      'Tagliando',
      'Fiat Panda',
      '€289,00',
      '15/12/2026',
      '61.200 km',
      'Filtri aria',
      'Officina Rossi',
    ]) {
      expect(
        find.descendant(of: card, matching: find.text(text)),
        findsOneWidget,
        reason: text,
      );
    }
    expect(find.text('seconda riga'), findsNothing);
    expect(find.byIcon(Symbols.tire_repair_rounded), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('missing type: build icon and the vehicle name as title', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    await fixture.addService(panda.id, 'gone');
    await pumpScreen(tester);

    final card = find.byType(ServiceCard);
    expect(
      find.descendant(of: card, matching: find.text('Fiat Panda')),
      findsNWidgets(2),
    );
    expect(
      find.descendant(of: card, matching: find.byIcon(Symbols.build_rounded)),
      findsOneWidget,
    );
  });

  testWidgets('filter-induced empty has no add action, FAB stays', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    final golf = await fixture.addVehicle(
      plate: 'BB111BB',
      brand: 'Volkswagen',
      model: 'Golf',
    );
    final oil = await fixture.addType('Tagliando');
    await fixture.addService(panda.id, oil.id);
    final (services, _) = await pumpScreen(tester);

    await tester.ensureVisible(inFilter('Volkswagen Golf'));
    await tester.pumpAndSettle();
    await tester.tap(inFilter('Volkswagen Golf'));
    await tester.pumpAndSettle();

    expect(services.vehicleFilter, golf.id);
    expect(find.byType(ServiceCard), findsNothing);
    expect(find.byType(EmptyState), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Aggiungi manutenzione'),
      findsNothing,
    );
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('a new service starts on the filtered vehicle', (tester) async {
    await fixture.addVehicle();
    final golf = await fixture.addVehicle(
      plate: 'BB111BB',
      brand: 'Volkswagen',
      model: 'Golf',
    );
    await fixture.addType('Tagliando');
    await pumpScreen(tester);

    await tester.ensureVisible(inFilter('Volkswagen Golf'));
    await tester.pumpAndSettle();
    await tester.tap(inFilter('Volkswagen Golf'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(
      tester.widget<VehicleDropdown>(find.byType(VehicleDropdown)).selectedId,
      golf.id,
    );
  });

  testWidgets('the services filter leaves the reminders filter alone', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    await fixture.addVehicle(
      plate: 'BB111BB',
      brand: 'Volkswagen',
      model: 'Golf',
    );
    final (services, reminders) = await pumpScreen(tester);

    await tester.tap(inFilter('Fiat Panda'));
    await tester.pumpAndSettle();

    expect(services.vehicleFilter, panda.id);
    expect(reminders.vehicleFilter, isNull);
  });

  testWidgets('Promemoria badge counts every overdue reminder', (tester) async {
    final panda = await fixture.addVehicle();
    final oil = await fixture.addType('Cambio olio');
    for (final every in [1000, 2000, 3000, 50000]) {
      await fixture.addReminder(panda.id, oil.id, every: every);
    }
    await fixture.addRefuel(panda.id, 5000);
    await pumpScreen(tester);

    final badge = find.descendant(
      of: find.widgetWithText(FilledButton, 'Promemoria'),
      matching: find.byType(Badge),
    );
    expect(badge, findsOneWidget);
    expect(
      find.descendant(of: badge, matching: find.text('3')),
      findsOneWidget,
      reason: 'all pages are loaded (page size 2)',
    );
  });

  testWidgets('large text on a narrow phone: entry buttons fit', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    final oil = await fixture.addType('Cambio olio');
    await fixture.addReminder(panda.id, oil.id, every: 1000);
    await fixture.addRefuel(panda.id, 5000);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester, size: const Size(320, 700));

    expect(tester.takeException(), isNull);
    expect(find.byType(Badge), findsOneWidget);
  });

  testWidgets('no badge without overdue reminders', (tester) async {
    await pumpScreen(tester);
    expect(find.byType(Badge), findsNothing);
  });

  group('supporting pane', () {
    testWidgets('hidden on compact windows', (tester) async {
      final panda = await fixture.addVehicle();
      final oil = await fixture.addType('Cambio olio');
      await fixture.addReminder(panda.id, oil.id);
      await pumpScreen(tester);

      expect(find.byType(ReminderSummaryCard), findsNothing);
      expect(find.text('Gestisci promemoria'), findsNothing);
    });

    testWidgets('from 840dp lists reminders overdue first with the banner', (
      tester,
    ) async {
      final panda = await fixture.addVehicle();
      final tyres = await fixture.addType('Cambio gomme');
      final oil = await fixture.addType('Cambio olio');
      await fixture.addReminder(panda.id, tyres.id, every: 40000);
      await fixture.addReminder(panda.id, oil.id, every: 4000);
      await fixture.addRefuel(panda.id, 5000);
      await pumpScreen(tester, size: const Size(1200, 900));

      final cards = find.byType(ReminderSummaryCard);
      expect(cards, findsNWidgets(2));
      final first = tester.getTopLeft(
        find.descendant(of: cards, matching: find.text('Cambio olio')),
      );
      final second = tester.getTopLeft(
        find.descendant(of: cards, matching: find.text('Cambio gomme')),
      );
      expect(first.dy, lessThan(second.dy), reason: 'overdue first');
      expect(
        find.text('Uno o più promemoria richiedono intervento'),
        findsOneWidget,
      );
      expect(find.text('Gestisci promemoria'), findsOneWidget);
      expect(find.text('Gestisci tipologie'), findsOneWidget);
    });

    testWidgets('shows the empty message when there are no reminders', (
      tester,
    ) async {
      await pumpScreen(tester, size: const Size(1000, 800));
      expect(find.text('Nessun promemoria aggiunto'), findsOneWidget);
    });
  });

  group('sub-screens', () {
    Future<GoRouter> pumpRouter(WidgetTester tester) async {
      setWindowSize(tester, const Size(400, 800));
      final services = fixture.servicesViewModel();
      final reminders = fixture.remindersViewModel();
      final types = fixture.serviceTypesViewModel();
      final subReminders = fixture.remindersViewModel();
      for (final vm in [services, reminders, types, subReminders]) {
        addTearDown(vm.dispose);
      }
      final router = GoRouter(
        initialLocation: Routes.services,
        routes: [
          GoRoute(
            path: Routes.services,
            builder: (_, _) => ServicesScreen(
              viewModel: services,
              remindersViewModel: reminders,
            ),
            routes: [
              GoRoute(
                path: Routes.serviceTypesSegment,
                builder: (_, _) => ServiceTypesScreen(viewModel: types),
              ),
              GoRoute(
                path: Routes.serviceRemindersSegment,
                builder: (_, _) => RemindersScreen(viewModel: subReminders),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(testApp(routerConfig: router));
      await tester.pumpAndSettle();
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      return router;
    }

    testWidgets('Tipologie opens and the back arrow returns', (tester) async {
      final router = await pumpRouter(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Tipologie'));
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, Routes.serviceTypes);
      expect(find.byType(ServiceTypesScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Indietro'));
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, Routes.services);
      expect(find.byType(ServicesScreen), findsOneWidget);
    });

    testWidgets('Promemoria opens and system back returns', (tester) async {
      final router = await pumpRouter(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Promemoria'));
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, Routes.serviceReminders);
      expect(find.byType(RemindersScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, Routes.services);
      expect(find.byType(RemindersScreen), findsNothing);
    });

    testWidgets('with no service types the empty state opens Tipologie', (
      tester,
    ) async {
      await fixture.addVehicle();
      final router = await pumpRouter(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Aggiungi tipologia'));
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, Routes.serviceTypes);
      expect(find.byType(ServiceTypesScreen), findsOneWidget);
    });

    testWidgets('system back on Tipologie returns too', (tester) async {
      final router = await pumpRouter(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Tipologie'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.state.matchedLocation, Routes.services);
    });
  });
}
