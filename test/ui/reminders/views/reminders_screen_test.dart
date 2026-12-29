import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/routing/routes.dart';
import 'package:my_vehicles/ui/core/widgets/brand_mark.dart';
import 'package:my_vehicles/ui/core/widgets/overdue_banner.dart';
import 'package:my_vehicles/ui/core/widgets/record_dropdowns.dart';
import 'package:my_vehicles/ui/core/widgets/vehicle_filter_chips.dart';
import 'package:my_vehicles/ui/reminders/view_models/reminders_view_model.dart';
import 'package:my_vehicles/ui/reminders/views/reminder_card.dart';
import 'package:my_vehicles/ui/reminders/views/reminders_screen.dart';

import '../../services/views/services_fixture.dart';

void main() {
  late ServicesFixture fixture;

  setUp(() => fixture = ServicesFixture());
  tearDown(() => fixture.db.close());

  Future<RemindersViewModel> pumpScreen(
    WidgetTester tester, {
    int pageSize = 20,
    int Function()? today,
  }) async {
    setWindowSize(tester, const Size(400, 800));
    final viewModel = fixture.remindersViewModel(
      pageSize: pageSize,
      today: today,
    );
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      testApp(child: RemindersScreen(viewModel: viewModel)),
    );
    await tester.pumpAndSettle();
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    return viewModel;
  }

  Finder inFilter(String label) => find.descendant(
    of: find.byType(VehicleFilterChips),
    matching: find.widgetWithText(FilterChip, label),
  );

  testWidgets('empty: message with the add action, no FAB', (tester) async {
    await fixture.addVehicle();
    await fixture.addType('Cambio olio');
    await pumpScreen(tester);

    expect(find.text('Promemoria'), findsOneWidget);
    expect(find.byTooltip('Indietro'), findsOneWidget);
    expect(find.text('Nessun promemoria aggiunto'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Aggiungi promemoria'),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('no vehicles: brand symbol and Aggiungi veicolo, no FAB', (
    tester,
  ) async {
    await fixture.addType('Cambio olio');
    await pumpScreen(tester);

    expect(find.byType(BrandSymbol), findsOneWidget);
    expect(find.text('Nessun veicolo aggiunto'), findsOneWidget);
    expect(find.text('Nessun promemoria aggiunto'), findsNothing);
    expect(
      find.widgetWithText(FilledButton, 'Aggiungi veicolo'),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('no service types: the empty state opens Tipologie', (
    tester,
  ) async {
    await fixture.addVehicle();
    setWindowSize(tester, const Size(400, 800));
    final viewModel = fixture.remindersViewModel();
    addTearDown(viewModel.dispose);
    final router = GoRouter(
      initialLocation: Routes.serviceReminders,
      routes: [
        GoRoute(
          path: Routes.services,
          builder: (_, _) => const Text('services tab'),
          routes: [
            GoRoute(
              path: Routes.serviceTypesSegment,
              builder: (_, _) => const Text('service types'),
            ),
            GoRoute(
              path: Routes.serviceRemindersSegment,
              builder: (_, _) => RemindersScreen(viewModel: viewModel),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(testApp(routerConfig: router));
    await tester.pumpAndSettle();
    addTearDown(() => tester.pumpWidget(const SizedBox()));

    expect(find.text('Nessuna tipologia aggiunta'), findsOneWidget);
    expect(find.text('Nessun promemoria aggiunto'), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Aggiungi tipologia'));
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, Routes.serviceTypes);
    expect(find.text('service types'), findsOneWidget);
  });

  testWidgets('an overdue reminder: banner, chip, distance, last service', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    final oil = await fixture.addType('Cambio olio');
    await fixture.addService(panda.id, oil.id, odometer: 10000);
    await fixture.addReminder(panda.id, oil.id, every: 15000);
    await fixture.addRefuel(panda.id, 25210);
    await pumpScreen(tester);

    expect(find.byType(OverdueBanner), findsOneWidget);
    final card = find.byType(ReminderCard);
    for (final text in [
      'Cambio olio',
      'Fiat Panda (AA000AA)',
      'Scaduto',
      'Scaduto di 210 km',
      'Ogni 15.000 km',
      'Ultima manutenzione: 15/12/2026',
    ]) {
      expect(
        find.descendant(of: card, matching: find.text(text)),
        findsOneWidget,
        reason: text,
      );
    }
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('a reminder with no history: no banner, no last service', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    final oil = await fixture.addType('Cambio olio');
    await fixture.addReminder(panda.id, oil.id, every: 15000);
    await pumpScreen(tester);

    expect(find.byType(OverdueBanner), findsNothing);
    expect(find.text('Mancano 15.000 km'), findsOneWidget);
    expect(find.textContaining('Ultima manutenzione'), findsNothing);
  });

  testWidgets('a time reminder falls due when the day changes', (tester) async {
    final panda = await fixture.addVehicle();
    final revision = await fixture.addType('Revisione');
    await fixture.addReminder(
      panda.id,
      revision.id,
      every: null,
      interval: const ReminderInterval(value: 2, unit: IntervalUnit.years),
      createdAt: DateTime.utc(2025, 3, 10),
    );
    var today = toEpochDay(DateTime.utc(2027, 3, 9));
    final viewModel = await pumpScreen(tester, today: () => today);

    expect(find.byType(OverdueBanner), findsNothing);
    expect(find.text('Manca 1 giorno'), findsOneWidget);
    expect(find.text('Scade il 10/03/2027'), findsOneWidget);
    expect(find.text('Ogni 2 anni'), findsOneWidget);

    today++;
    viewModel.refreshToday();
    await tester.pumpAndSettle();
    expect(find.byType(OverdueBanner), findsOneWidget);
    expect(find.text('Scade oggi'), findsOneWidget);
  });

  testWidgets('missing type: build icon and the vehicle name as title', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    await fixture.addReminder(panda.id, 'gone');
    await pumpScreen(tester);

    final card = find.byType(ReminderCard);
    expect(
      find.descendant(of: card, matching: find.text('Fiat Panda')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.byIcon(Symbols.build_rounded)),
      findsOneWidget,
    );
  });

  testWidgets('a new reminder starts on the filtered vehicle', (tester) async {
    await fixture.addVehicle();
    final golf = await fixture.addVehicle(
      plate: 'BB111BB',
      brand: 'Volkswagen',
      model: 'Golf',
    );
    await fixture.addType('Cambio olio');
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

  testWidgets('the vehicle filter lists one vehicle; empty has no action', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    final golf = await fixture.addVehicle(
      plate: 'BB111BB',
      brand: 'Volkswagen',
      model: 'Golf',
    );
    final oil = await fixture.addType('Cambio olio');
    await fixture.addReminder(panda.id, oil.id);
    final viewModel = await pumpScreen(tester);
    expect(find.byType(ReminderCard), findsOneWidget);

    await tester.ensureVisible(inFilter('Volkswagen Golf'));
    await tester.pumpAndSettle();
    await tester.tap(inFilter('Volkswagen Golf'));
    await tester.pumpAndSettle();

    expect(viewModel.vehicleFilter, golf.id);
    expect(find.byType(ReminderCard), findsNothing);
    expect(find.text('Nessun promemoria aggiunto'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Aggiungi promemoria'),
      findsNothing,
    );
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('reaching the list end loads the next pages', (tester) async {
    final panda = await fixture.addVehicle();
    final oil = await fixture.addType('Cambio olio');
    for (var i = 1; i <= 6; i++) {
      await fixture.addReminder(panda.id, oil.id, every: i * 1000);
    }
    // Pages of 2 do not fill the window, so the footer asks for more until
    // the list overflows; scrolling to the end asks for the rest.
    final viewModel = await pumpScreen(tester, pageSize: 2);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pumpAndSettle();

    expect(viewModel.reminders, hasLength(6));
    expect(viewModel.hasMore, isFalse);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
