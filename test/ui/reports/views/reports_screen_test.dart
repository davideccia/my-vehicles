import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/data/repositories/reports_repository.dart';
import 'package:my_vehicles/domain/models/report_data.dart';
import 'package:my_vehicles/domain/models/report_period.dart';
import 'package:my_vehicles/routing/routes.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/reports/view_models/reports_view_model.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_frame.dart';
import 'package:my_vehicles/ui/reports/views/reports_screen.dart';
import 'package:my_vehicles/ui/reports/views/sections/biggest_expenses_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/consumption_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/cost_per_km_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/fuel_price_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/km_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/last_service_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/refuel_habits_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/reminders_summary_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/service_type_spend_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/spend_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/spend_trend_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_figures.dart';

import '../../../domain/reports/report_fixtures.dart';

/// Hands out a fresh stream per subscription, so a retry can listen again.
class _FakeReportsRepository implements ReportsRepository {
  final controllers = <StreamController<ReportData>>[];

  StreamController<ReportData> get current => controllers.last;

  @override
  Stream<ReportData> watchReportData() {
    final controller = StreamController<ReportData>();
    controllers.add(controller);
    return controller.stream;
  }
}

final _today = day(2026, 12, 28);

final _panda = vehicle('A', model: 'Panda');
final _golf = vehicle('B', brand: 'VW', model: 'Golf');

/// Two vehicles with refuels and a service in 2026, a reminder on the Panda.
ReportData _data() => ReportData(
  vehicles: [_panda, _golf],
  refuels: [
    refuel('a1', 'A', (2026, 3, 1), odometer: 10000, totalPrice: 60),
    refuel('a2', 'A', (2026, 5, 1), odometer: 10600, totalPrice: 40),
    refuel('b1', 'B', (2026, 4, 1), odometer: 20000, totalPrice: 50),
  ],
  services: [service('s1', 'A', (2026, 6, 1), odometer: 10700, amount: 100)],
  serviceTypes: [serviceType('t1', 'Tagliando')],
  reminders: [reminder('m1', 'A', 't1', 15000)],
);

/// Records only in 2024: the default Last 12 months period has none.
ReportData _oldData() => ReportData(
  vehicles: [_panda],
  refuels: [refuel('a1', 'A', (2024, 3, 1), odometer: 10000, totalPrice: 60)],
  services: const [],
  serviceTypes: const [],
  reminders: const [],
);

void main() {
  late _FakeReportsRepository repository;
  late ReportsViewModel viewModel;
  late GoRouter router;

  setUp(() => repository = _FakeReportsRepository());

  /// Pumps the screen at /reports in a router with stand-ins for the
  /// Vehicles tab and the Reminders sub-route.
  Future<void> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(400, 4000),
    Locale locale = const Locale('it'),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    viewModel = ReportsViewModel(
      reportsRepository: repository,
      today: () => _today,
    );
    addTearDown(viewModel.dispose);
    router = GoRouter(
      initialLocation: Routes.reports,
      routes: [
        GoRoute(
          path: Routes.reports,
          builder: (_, _) => ReportsScreen(viewModel: viewModel),
        ),
        GoRoute(
          path: Routes.vehicles,
          builder: (_, _) => const Text('vehicles tab'),
        ),
        GoRoute(
          path: Routes.services,
          builder: (_, _) => const Text('services tab'),
          routes: [
            GoRoute(
              path: Routes.serviceRemindersSegment,
              builder: (_, _) => const Text('reminders screen'),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        routerConfig: router,
      ),
    );
    addTearDown(() => tester.pumpWidget(const SizedBox()));
  }

  Future<void> emit(WidgetTester tester, ReportData data) async {
    repository.current.add(data);
    await tester.pumpAndSettle();
  }

  Finder hero(String text) =>
      find.descendant(of: find.byType(HeroFigure), matching: find.text(text));

  testWidgets('loading: nothing for 300ms, then a spinner', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Report'), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(SpendSection), findsNothing);
  });

  testWidgets('error: message and Riprova subscribes again', (tester) async {
    await pumpScreen(tester);
    repository.current.addError(StateError('db'));
    await tester.pumpAndSettle();

    expect(find.text('Impossibile caricare i report'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Riprova'));
    await tester.pump();
    expect(repository.controllers, hasLength(2));
    expect(find.text('Impossibile caricare i report'), findsNothing);

    await emit(tester, _data());
    expect(find.byType(SpendSection), findsOneWidget);
  });

  testWidgets('no vehicles: empty state; Vai ai veicoli opens Veicoli', (
    tester,
  ) async {
    await pumpScreen(tester);
    await emit(tester, ReportData.empty);

    expect(find.text('Aggiungi un veicolo per vedere i report'), findsOne);
    expect(find.byType(SpendSection), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Vai ai veicoli'));
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, Routes.vehicles);
    expect(find.text('vehicles tab'), findsOneWidget);
  });

  testWidgets('ready: the filter block, three groups and every section', (
    tester,
  ) async {
    await pumpScreen(tester);
    await emit(tester, _data());

    expect(find.text('Ultimi 12 mesi'), findsOneWidget);
    expect(find.text('01/01/2026 – 28/12/2026'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Tutti i veicoli'), findsOne);
    for (final group in ['Spese', 'Carburante e km', 'Manutenzione']) {
      expect(find.text(group), findsOneWidget, reason: group);
    }
    for (final section in [
      SpendSection,
      SpendTrendSection,
      CostPerKmSection,
      BiggestExpensesSection,
      KmSection,
      RefuelHabitsSection,
      ConsumptionSection,
      FuelPriceSection,
      RemindersSummarySection,
      ServiceTypeSpendSection,
      LastServiceSection,
    ]) {
      expect(find.byType(section), findsOneWidget, reason: '$section');
    }
    expect(hero('€250,00'), findsOneWidget);
    // Group order: Spese above Carburante e km above Manutenzione.
    final spese = tester.getTopLeft(find.text('Spese')).dy;
    final fuel = tester.getTopLeft(find.text('Carburante e km')).dy;
    final maintenance = tester.getTopLeft(find.text('Manutenzione')).dy;
    expect(spese, lessThan(fuel));
    expect(fuel, lessThan(maintenance));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a vehicle chip recomputes the report for that vehicle', (
    tester,
  ) async {
    await pumpScreen(tester);
    await emit(tester, _data());
    expect(hero('€250,00'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(FilterChip, 'VW Golf'));
    await tester.tap(find.widgetWithText(FilterChip, 'VW Golf'));
    await tester.pumpAndSettle();
    expect(viewModel.filter.vehicleId, 'B');
    expect(hero('€50,00'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Fiat Panda'));
    await tester.tap(find.widgetWithText(FilterChip, 'Fiat Panda'));
    await tester.pumpAndSettle();
    expect(hero('€200,00'), findsOneWidget);
  });

  testWidgets('the sections clear chart selections on a filter change', (
    tester,
  ) async {
    await pumpScreen(tester);
    await emit(tester, _data());
    Object? resetKey() => tester
        .widget<ChartSelectionReset>(find.byType(ChartSelectionReset))
        .resetKey;
    expect(resetKey(), viewModel.filter);

    await tester.ensureVisible(find.widgetWithText(FilterChip, 'VW Golf'));
    await tester.tap(find.widgetWithText(FilterChip, 'VW Golf'));
    await tester.pumpAndSettle();
    expect(resetKey(), viewModel.filter);
    expect(viewModel.filter.vehicleId, 'B');
  });

  testWidgets('period without data: Spesa at €0, one notice, Manutenzione', (
    tester,
  ) async {
    await pumpScreen(tester);
    await emit(tester, _oldData());

    expect(find.byType(SpendSection), findsOneWidget);
    expect(hero('€0,00'), findsOneWidget);
    expect(
      find.text('Nessun rifornimento o manutenzione nel periodo'),
      findsOneWidget,
    );
    expect(
      find.text('01/01/2026 – 28/12/2026 · Tutti i veicoli'),
      findsOneWidget,
    );
    for (final hidden in [
      SpendTrendSection,
      CostPerKmSection,
      BiggestExpensesSection,
      KmSection,
      RefuelHabitsSection,
      ConsumptionSection,
      FuelPriceSection,
      ServiceTypeSpendSection,
    ]) {
      expect(find.byType(hidden), findsNothing, reason: '$hidden');
    }
    expect(find.text('Carburante e km'), findsNothing);
    expect(find.text('Manutenzione'), findsOneWidget);
    expect(find.byType(RemindersSummarySection), findsOneWidget);
    expect(find.byType(LastServiceSection), findsOneWidget);

    await tester.tap(
      find.widgetWithText(TextButton, 'Mostra tutto il periodo'),
    );
    await tester.pumpAndSettle();
    expect(viewModel.filter.period, ReportPeriod.allTime);
    expect(
      find.text('Nessun rifornimento o manutenzione nel periodo'),
      findsNothing,
    );
    expect(hero('€60,00'), findsOneWidget);
    expect(find.byType(SpendTrendSection), findsOneWidget);
  });

  testWidgets('period without data on All time: no Mostra tutto il periodo', (
    tester,
  ) async {
    await pumpScreen(tester);
    await emit(
      tester,
      ReportData(
        vehicles: [_panda],
        refuels: const [],
        services: const [],
        serviceTypes: const [],
        reminders: const [],
      ),
    );
    await viewModel.setPeriod.execute(ReportPeriod.allTime);
    await tester.pumpAndSettle();

    expect(
      find.text('Nessun rifornimento o manutenzione nel periodo'),
      findsOneWidget,
    );
    expect(find.text('Nessun dato · Tutti i veicoli'), findsOneWidget);
    expect(find.text('Mostra tutto il periodo'), findsNothing);
  });

  testWidgets('compact: one column, sections stacked', (tester) async {
    await pumpScreen(tester);
    await emit(tester, _data());

    final spend = tester.getRect(find.byType(SpendSection));
    final trend = tester.getRect(find.byType(SpendTrendSection));
    expect(spend.left, 16);
    expect(spend.width, 400 - 32);
    expect(trend.left, spend.left);
    expect(trend.top, greaterThan(spend.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('medium: one column, at most 640 wide, centred', (tester) async {
    await pumpScreen(tester, size: const Size(700, 4000));
    await emit(tester, _data());

    final spend = tester.getRect(find.byType(SpendSection));
    final trend = tester.getRect(find.byType(SpendTrendSection));
    expect(spend.width, 640);
    expect(spend.left, (700 - 640) / 2);
    expect(trend.left, spend.left);
    expect(trend.width, spend.width);
    expect(trend.top, greaterThan(spend.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('expanded: sections in pairs, Promemoria full width', (
    tester,
  ) async {
    await pumpScreen(tester, size: const Size(1000, 4000));
    await emit(tester, _data());

    for (final (start, end) in [
      (SpendSection, SpendTrendSection),
      (CostPerKmSection, BiggestExpensesSection),
      (KmSection, RefuelHabitsSection),
      (ConsumptionSection, FuelPriceSection),
      (ServiceTypeSpendSection, LastServiceSection),
    ]) {
      final a = tester.getRect(find.byType(start));
      final b = tester.getRect(find.byType(end));
      expect(a.top, b.top, reason: '$start · $end share a row');
      expect(b.left, greaterThan(a.right), reason: '$end beside $start');
      expect(a.width, b.width);
    }
    final spend = tester.getRect(find.byType(SpendSection));
    final reminders = tester.getRect(find.byType(RemindersSummarySection));
    expect(reminders.left, spend.left);
    expect(reminders.width, greaterThan(spend.width * 2));
    // Expanded: margin 24, gap 16.
    expect(spend.left, 24);
    expect(reminders.width, 1000 - 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large: content at most 1200 wide, centred', (tester) async {
    await pumpScreen(tester, size: const Size(1600, 4000));
    await emit(tester, _data());

    final reminders = tester.getRect(find.byType(RemindersSummarySection));
    expect(reminders.width, 1200);
    expect(reminders.left, 200);
    expect(tester.takeException(), isNull);
  });

  testWidgets('English: € amounts and dd/MM/yyyy dates', (tester) async {
    await pumpScreen(tester, locale: const Locale('en'));
    await emit(tester, _data());

    expect(find.text('Last 12 months'), findsOneWidget);
    expect(find.text('01/01/2026 – 28/12/2026'), findsOneWidget);
    expect(hero('€250.00'), findsOneWidget);
    expect(find.text('Spending'), findsWidgets);
  });

  testWidgets('Vedi promemoria opens the Reminders route', (tester) async {
    await pumpScreen(tester);
    await emit(tester, _data());

    await tester.tap(find.text('Vedi promemoria'));
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, Routes.serviceReminders);
    expect(find.text('reminders screen'), findsOneWidget);
  });
}
