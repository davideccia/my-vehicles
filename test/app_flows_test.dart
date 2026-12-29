// Whole-app flows: the real router, providers and
// ViewModels over an in-memory drift database, driven through the UI.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/config/dependencies.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';
import 'package:my_vehicles/main.dart';
import 'package:my_vehicles/routing/router.dart';
import 'package:my_vehicles/ui/core/view_models/app_view_model.dart';
import 'package:my_vehicles/ui/refuels/views/refuel_card.dart';
import 'package:my_vehicles/ui/reports/views/sections/spend_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_figures.dart';
import 'package:my_vehicles/ui/vehicles/views/vehicle_card.dart';
import 'package:my_vehicles/utils/result.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'helpers/fake_notifications.dart';

/// Test data written straight into the app's database.
class _Seed {
  _Seed(AppDatabase database)
    : vehicles = VehicleRepositoryLocal(database: database),
      refuels = VehicleRefuelRepositoryLocal(database: database);

  final VehicleRepositoryLocal vehicles;
  final VehicleRefuelRepositoryLocal refuels;

  Future<Vehicle> vehicle(String brand, String model, String plate) async {
    final result = await vehicles.add(
      Vehicle(
        id: '',
        plateNumber: plate,
        brand: brand,
        model: model,
        year: 2020,
        fuelType: FuelType.petrol,
        fuelUnit: FuelUnit.liters,
        purchaseOdometer: 1000,
      ),
    );
    return (result as Ok<Vehicle>).value;
  }

  Future<void> refuel(
    Vehicle vehicle, {
    required int odometer,
    required double total,
    DateTime? date,
  }) async {
    final result = await refuels.add(
      VehicleRefuel(
        id: '',
        vehicleId: vehicle.id,
        date: date ?? DateTime.utc(2026, 3, 1),
        unitPrice: 2,
        liters: total / 2,
        totalPrice: total,
        odometer: odometer,
      ),
    );
    expect(result, isA<Ok<VehicleRefuel>>());
  }
}

/// Pumps the whole app as `main()` builds it, in Italian on a 400dp phone,
/// over an in-memory database that [seed] fills first.
Future<void> _pumpApp(
  WidgetTester tester, {
  Future<void> Function(_Seed seed)? seed,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 800);
  addTearDown(tester.view.reset);
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final database = AppDatabase(NativeDatabase.memory());
  if (seed != null) await seed(_Seed(database));
  final router = buildRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ...providersLocal(
          database: database,
          preferences: SharedPreferencesAsync(),
          notificationService: FakeNotificationService(),
        ),
        ChangeNotifierProvider<AppViewModel>(
          create: (context) => AppViewModel(
            settingsRepository: context.read(),
            systemLanguageCode: 'it',
            notificationScheduler: context.read(),
          ),
        ),
      ],
      child: Builder(
        builder: (context) => MyVehiclesApp(
          viewModel: context.read<AppViewModel>(),
          router: router,
        ),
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
}

Finder _field(String label) => find.widgetWithText(TextField, label);

Future<void> _enter(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), text);
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester, String label) => _tap(
  tester,
  find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
);

void main() {
  testWidgets('a vehicle added through the form appears in Veicoli', (
    tester,
  ) async {
    await _pumpApp(tester);
    expect(find.text('Nessun veicolo aggiunto'), findsOneWidget);

    await _tap(tester, find.widgetWithText(FilledButton, 'Aggiungi veicolo'));
    await _enter(tester, 'Targa', 'FP482KX');
    await _enter(tester, 'Marca', 'Fiat');
    await _enter(tester, 'Modello', 'Panda');
    await _enter(tester, 'Anno', '2019');
    await _enter(tester, 'Chilometraggio acquisto (km)', '1000');
    await _tap(tester, find.widgetWithText(TextButton, 'Aggiungi'));

    expect(find.byType(VehicleCard), findsOneWidget);
    expect(find.text('Fiat Panda'), findsOneWidget);
    expect(find.text('FP482KX'), findsOneWidget);
    expect(find.text('Nessun veicolo aggiunto'), findsNothing);
  });

  testWidgets('the vehicle card shows counts and odometer from the data', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      seed: (seed) async {
        final panda = await seed.vehicle('Fiat', 'Panda', 'FP482KX');
        await seed.refuel(panda, odometer: 12000, total: 60);
        await seed.refuel(panda, odometer: 15000, total: 70);
      },
    );

    expect(find.text('15.000 km'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('a refuel below the highest odometer shows the error', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      seed: (seed) async {
        final panda = await seed.vehicle('Fiat', 'Panda', 'FP482KX');
        await seed.refuel(panda, odometer: 15000, total: 60);
      },
    );
    await _openTab(tester, 'Rifornimenti');
    expect(find.byType(RefuelCard), findsOneWidget);

    await _tap(tester, find.byType(FloatingActionButton));
    await _enter(tester, 'Prezzo unitario (€/L)', '2');
    await _enter(tester, 'Prezzo totale (€)', '50');
    await _enter(tester, 'Chilometraggio (km)', '10000');
    await _tap(tester, find.widgetWithText(TextButton, 'Aggiungi'));

    expect(
      find.text('Il chilometraggio deve essere almeno 15.000 km'),
      findsOneWidget,
    );
    // The form stays open and nothing is saved.
    expect(find.widgetWithText(TextButton, 'Aggiungi'), findsOneWidget);
    await _tap(tester, find.byTooltip('Annulla'));
    expect(find.byType(RefuelCard), findsOneWidget);
  });

  testWidgets('a vehicle with refuels is not deleted', (tester) async {
    await _pumpApp(
      tester,
      seed: (seed) async {
        final panda = await seed.vehicle('Fiat', 'Panda', 'FP482KX');
        await seed.refuel(panda, odometer: 15000, total: 60);
      },
    );

    await _tap(tester, find.byTooltip('Altre azioni'));
    await _tap(tester, find.text('Elimina'));
    await _tap(tester, find.widgetWithText(TextButton, 'Elimina'));

    expect(
      find.widgetWithText(
        SnackBar,
        'Impossibile eliminare: il veicolo ha rifornimenti associati',
      ),
      findsOneWidget,
    );
    expect(find.byType(VehicleCard), findsOneWidget);
    expect(find.text('Fiat Panda'), findsOneWidget);
  });

  testWidgets('the vehicle filter on Rifornimenti swaps the list', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      seed: (seed) async {
        final panda = await seed.vehicle('Fiat', 'Panda', 'FP482KX');
        final golf = await seed.vehicle('Volkswagen', 'Golf', 'GK917RT');
        await seed.refuel(panda, odometer: 15000, total: 61);
        await seed.refuel(golf, odometer: 30000, total: 82);
      },
    );
    await _openTab(tester, 'Rifornimenti');
    Finder total(String money) => find.descendant(
      of: find.byType(RefuelCard),
      matching: find.textContaining(money),
    );
    expect(find.byType(RefuelCard), findsNWidgets(2));

    await _tap(tester, find.widgetWithText(FilterChip, 'Volkswagen Golf'));
    expect(find.byType(RefuelCard), findsOneWidget);
    expect(total('82,00'), findsOneWidget);
    expect(total('61,00'), findsNothing);

    await _tap(tester, find.widgetWithText(FilterChip, 'Fiat Panda'));
    expect(find.byType(RefuelCard), findsOneWidget);
    expect(total('61,00'), findsOneWidget);
    expect(total('82,00'), findsNothing);

    await _tap(tester, find.widgetWithText(FilterChip, 'Tutti i veicoli'));
    expect(find.byType(RefuelCard), findsNWidgets(2));
  });

  testWidgets('deleting the filtered vehicle resets the filter', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      seed: (seed) async {
        final panda = await seed.vehicle('Fiat', 'Panda', 'FP482KX');
        await seed.vehicle('Volkswagen', 'Golf', 'GK917RT');
        await seed.refuel(panda, odometer: 15000, total: 61);
      },
    );
    await _openTab(tester, 'Rifornimenti');
    await _tap(tester, find.widgetWithText(FilterChip, 'Volkswagen Golf'));
    expect(find.byType(RefuelCard), findsNothing);

    // The Golf has no records, so it can be deleted.
    await _openTab(tester, 'Veicoli');
    await _tap(
      tester,
      find.descendant(
        of: find.widgetWithText(VehicleCard, 'Volkswagen Golf'),
        matching: find.byTooltip('Altre azioni'),
      ),
    );
    await _tap(tester, find.text('Elimina'));
    await _tap(tester, find.widgetWithText(TextButton, 'Elimina'));
    expect(find.text('Volkswagen Golf'), findsNothing);

    await _openTab(tester, 'Rifornimenti');
    expect(find.byType(RefuelCard), findsOneWidget);

    // A new refuel no longer starts on the deleted vehicle.
    await _tap(tester, find.byType(FloatingActionButton));
    expect(tester.takeException(), isNull);
    expect(find.text('Aggiungi rifornimento'), findsWidgets);
  });

  testWidgets('Report shows the period spend of the seeded refuels', (
    tester,
  ) async {
    // Dated today, so they are always inside the default Last 12 months.
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    await _pumpApp(
      tester,
      seed: (seed) async {
        final panda = await seed.vehicle('Fiat', 'Panda', 'FP482KX');
        final golf = await seed.vehicle('Volkswagen', 'Golf', 'GK917RT');
        await seed.refuel(panda, odometer: 15000, total: 61, date: today);
        await seed.refuel(golf, odometer: 30000, total: 82, date: today);
      },
    );
    await _openTab(tester, 'Report');

    expect(find.byType(SpendSection), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(HeroFigure),
        matching: find.text('€143,00'),
      ),
      findsOneWidget,
    );
    expect(find.text('2 rifornimenti'), findsOneWidget);
  });
}
