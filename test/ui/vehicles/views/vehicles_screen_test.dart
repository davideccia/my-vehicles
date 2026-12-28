import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository.dart';
import 'package:my_vehicles/domain/models/delete_vehicle_error.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/save_vehicle_error.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_count.dart';
import 'package:my_vehicles/domain/models/vehicle_max_odometer.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/brand_mark.dart';
import 'package:my_vehicles/ui/core/widgets/loading_state.dart';
import 'package:my_vehicles/ui/vehicles/view_models/vehicles_view_model.dart';
import 'package:my_vehicles/ui/vehicles/views/vehicle_card.dart';
import 'package:my_vehicles/ui/vehicles/views/vehicle_error_message.dart';
import 'package:my_vehicles/ui/vehicles/views/vehicles_screen.dart';
import 'package:my_vehicles/utils/result.dart';

class _MockVehicleRepository extends Mock implements VehicleRepository {}

class _MockRefuelRepository extends Mock implements VehicleRefuelRepository {}

class _MockServiceRepository extends Mock implements VehicleServiceRepository {}

Vehicle _vehicle(
  String id, {
  String brand = 'Fiat',
  String model = 'Panda',
  String plate = 'FP482KX',
}) => Vehicle(
  id: id,
  plateNumber: plate,
  brand: brand,
  model: model,
  year: 2019,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
  purchaseOdometer: 1000,
  color: '#FF0000',
);

final _panda = _vehicle('v1');
final _golf = _vehicle(
  'v2',
  brand: 'Volkswagen',
  model: 'Golf',
  plate: 'GK917RT',
);

/// Repositories behind a real [VehiclesViewModel].
class _Harness {
  _Harness({
    Stream<List<Vehicle>> Function(int limit)? page,
    List<VehicleCount> refuelCounts = const [],
    List<VehicleCount> serviceCounts = const [],
    List<VehicleMaxOdometer> refuelOdometers = const [],
    List<VehicleMaxOdometer> serviceOdometers = const [],
  }) {
    when(() => vehicles.watchPage(limit: any(named: 'limit')))
        .thenAnswer((invocation) {
          final limit = invocation.namedArguments[#limit] as int;
          return page?.call(limit) ?? Stream.value(const []);
        });
    when(vehicles.watchAll).thenAnswer((_) => Stream.value(const []));
    when(refuels.watchCountByVehicle)
        .thenAnswer((_) => Stream.value(refuelCounts));
    when(services.watchCountByVehicle)
        .thenAnswer((_) => Stream.value(serviceCounts));
    when(refuels.watchMaxOdometerByVehicle)
        .thenAnswer((_) => Stream.value(refuelOdometers));
    when(services.watchMaxOdometerByVehicle)
        .thenAnswer((_) => Stream.value(serviceOdometers));
  }

  final vehicles = _MockVehicleRepository();
  final refuels = _MockRefuelRepository();
  final services = _MockServiceRepository();

  VehiclesViewModel viewModel({int pageSize = 20}) => VehiclesViewModel(
    vehicleRepository: vehicles,
    refuelRepository: refuels,
    serviceRepository: services,
    pageSize: pageSize,
  );
}

Future<VehiclesViewModel> _pump(
  WidgetTester tester,
  _Harness harness, {
  Size size = const Size(400, 800),
  int pageSize = 20,
  bool settle = true,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final viewModel = harness.viewModel(pageSize: pageSize);
  addTearDown(viewModel.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appSupportedLocales,
      home: VehiclesScreen(viewModel: viewModel),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return viewModel;
}

Future<void> _chooseDelete(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Altre azioni'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Elimina'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => registerFallbackValue(_panda));

  group('states', () {
    testWidgets('empty: first-run message and add button, no FAB', (
      tester,
    ) async {
      await _pump(tester, _Harness());

      expect(find.text('Nessun veicolo aggiunto'), findsOneWidget);
      expect(find.byType(BrandSymbol), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Aggiungi veicolo'),
        findsOneWidget,
      );
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('empty action opens the add form', (tester) async {
      await _pump(tester, _Harness());

      await tester.tap(find.widgetWithText(FilledButton, 'Aggiungi veicolo'));
      await tester.pumpAndSettle();

      expect(find.text('Targa'), findsOneWidget);
    });

    testWidgets('loading: spinner after the delay, no FAB', (tester) async {
      final controller = StreamController<List<Vehicle>>();
      addTearDown(controller.close);
      await _pump(
        tester,
        _Harness(page: (_) => controller.stream),
        settle: false,
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pump(LoadingState.defaultDelay);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('error: loading error text', (tester) async {
      await _pump(tester, _Harness(page: (_) => Stream.error(Exception('db'))));

      expect(find.text('Errore nel caricamento'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });
  });

  group('cards', () {
    testWidgets('show label, plate, year, fuel type and the three stats', (
      tester,
    ) async {
      await _pump(
        tester,
        _Harness(
          page: (_) => Stream.value([_panda]),
          refuelCounts: const [VehicleCount(vehicleId: 'v1', count: 23)],
          serviceCounts: const [VehicleCount(vehicleId: 'v1', count: 6)],
          refuelOdometers: const [
            VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 48210),
          ],
          serviceOdometers: const [
            VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 40000),
          ],
        ),
      );

      expect(find.text('Fiat Panda'), findsOneWidget);
      expect(find.text('FP482KX'), findsOneWidget);
      expect(find.text('2019 · Benzina'), findsOneWidget);
      expect(find.text('48.210 km'), findsOneWidget);
      expect(find.text('Corrente'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('Rifornimenti'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('Manutenzioni'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('no odometer shows a dash and zero counts', (tester) async {
      await _pump(tester, _Harness(page: (_) => Stream.value([_panda])));

      expect(find.text(VehicleCard.missingValue), findsOneWidget);
      expect(find.text('0'), findsNWidgets(2));
    });

    testWidgets('tapping the card opens the edit form', (tester) async {
      await _pump(tester, _Harness(page: (_) => Stream.value([_panda])));

      await tester.tap(find.text('Fiat Panda'));
      await tester.pumpAndSettle();

      expect(find.text('Modifica veicolo'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'FP482KX'), findsOneWidget);
    });

    testWidgets('the FAB opens the add form', (tester) async {
      await _pump(tester, _Harness(page: (_) => Stream.value([_panda])));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text('Aggiungi veicolo'), findsWidgets);
      expect(find.widgetWithText(TextField, 'FP482KX'), findsNothing);
    });
  });

  group('delete', () {
    testWidgets('confirm deletes the vehicle', (tester) async {
      final harness = _Harness(page: (_) => Stream.value([_panda]));
      when(() => harness.vehicles.delete(any()))
          .thenAnswer((_) async => const Result.ok(null));
      await _pump(tester, harness);

      await _chooseDelete(tester);
      expect(find.text('Conferma eliminazione'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Elimina'));
      await tester.pumpAndSettle();

      verify(() => harness.vehicles.delete('v1')).called(1);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('cancel does not delete', (tester) async {
      final harness = _Harness(page: (_) => Stream.value([_panda]));
      await _pump(tester, harness);

      await _chooseDelete(tester);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      verifyNever(() => harness.vehicles.delete(any()));
    });

    for (final (error, message) in [
      (
        const VehicleHasRefuelsError(),
        'Impossibile eliminare: il veicolo ha rifornimenti associati',
      ),
      (
        const VehicleHasServicesError(),
        'Impossibile eliminare: il veicolo ha manutenzioni associate',
      ),
      (
        const VehicleHasServiceRemindersError(),
        'Impossibile eliminare: il veicolo ha promemoria associati',
      ),
    ]) {
      testWidgets('${error.runtimeType} shows its snackbar', (tester) async {
        final harness = _Harness(page: (_) => Stream.value([_panda]));
        when(() => harness.vehicles.delete(any()))
            .thenAnswer((_) async => Result.error(error));
        await _pump(tester, harness);

        await _chooseDelete(tester);
        await tester.tap(find.widgetWithText(TextButton, 'Elimina'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(SnackBar, message), findsOneWidget);
      });
    }
  });

  group('save', () {
    testWidgets('a duplicate plate keeps the form open with the error', (
      tester,
    ) async {
      final harness = _Harness(page: (_) => Stream.value([_panda]));
      when(() => harness.vehicles.update(any()))
          .thenAnswer((_) async => const Result.error(DuplicatePlateError()));
      await _pump(tester, harness);

      await tester.tap(find.text('Fiat Panda'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Salva'));
      await tester.pumpAndSettle();

      verify(() => harness.vehicles.update(_panda)).called(1);
      expect(
        find.text('Esiste già un veicolo con questa targa'),
        findsOneWidget,
      );
      expect(find.text('Modifica veicolo'), findsOneWidget);
    });

    testWidgets('an unknown failure keeps the form open with the error', (
      tester,
    ) async {
      final harness = _Harness(page: (_) => Stream.value([_panda]));
      when(() => harness.vehicles.update(any())).thenAnswer(
        (_) async => Result.error(UnknownSaveVehicleError(Exception('db'))),
      );
      await _pump(tester, harness);

      await tester.tap(find.text('Fiat Panda'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Salva'));
      await tester.pumpAndSettle();

      expect(find.text('Errore sconosciuto'), findsOneWidget);
      expect(find.text('Modifica veicolo'), findsOneWidget);
    });

    testWidgets('a successful save closes the form', (tester) async {
      final harness = _Harness(page: (_) => Stream.value([_panda]));
      when(() => harness.vehicles.update(any()))
          .thenAnswer((_) async => const Result.ok(null));
      await _pump(tester, harness);

      await tester.tap(find.text('Fiat Panda'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Salva'));
      await tester.pumpAndSettle();

      expect(find.text('Modifica veicolo'), findsNothing);
    });
  });

  testWidgets('vehicleErrorMessage maps every save and delete error', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('it'));
    expect(
      vehicleErrorMessage(l10n, const VehicleHasRefuelsError()),
      l10n.errorVehicleHasRefuels,
    );
    expect(
      vehicleErrorMessage(l10n, const VehicleHasServicesError()),
      l10n.errorVehicleHasServices,
    );
    expect(
      vehicleErrorMessage(l10n, const VehicleHasServiceRemindersError()),
      l10n.errorVehicleHasServiceReminders,
    );
    expect(
      vehicleErrorMessage(l10n, const DuplicatePlateError()),
      l10n.errorVehicleDuplicatePlate,
    );
    expect(
      vehicleErrorMessage(l10n, UnknownSaveVehicleError(Exception('x'))),
      l10n.errorUnknown,
    );
  });

  group('paging', () {
    testWidgets('a full page shows the footer and loads the next page', (
      tester,
    ) async {
      final harness = _Harness(
        page: (limit) => Stream.value(
          limit <= 2 ? [_panda, _golf] : [_panda, _golf, _vehicle('v3')],
        ),
      );
      final viewModel = await _pump(tester, harness, pageSize: 2);

      verify(() => harness.vehicles.watchPage(limit: 2)).called(1);
      verify(() => harness.vehicles.watchPage(limit: 4)).called(1);
      expect(viewModel.vehicles, hasLength(3));
      expect(viewModel.hasMore, isFalse);
      expect(find.byType(LoadingState), findsNothing);
    });

    testWidgets('the footer shows while the next page is loading', (
      tester,
    ) async {
      final next = StreamController<List<Vehicle>>();
      addTearDown(next.close);
      final harness = _Harness(
        page: (limit) =>
            limit <= 2 ? Stream.value([_panda, _golf]) : next.stream,
      );
      await _pump(tester, harness, pageSize: 2, settle: false);
      await tester.pump();
      await tester.pump();

      verify(() => harness.vehicles.watchPage(limit: 4)).called(1);
      expect(find.byType(LoadingState), findsOneWidget);
    });
  });

  group('layout', () {
    testWidgets('large text (2x) on a 360dp phone does not overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(
        tester,
        _Harness(
          page: (_) => Stream.value([_panda]),
          refuelOdometers: const [
            VehicleMaxOdometer(vehicleId: 'v1', maxOdometer: 148210),
          ],
        ),
        size: const Size(360, 800),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(VehicleCard), findsOneWidget);
    });

    testWidgets('compact: one column with a 16dp margin', (tester) async {
      await _pump(tester, _Harness(page: (_) => Stream.value([_panda, _golf])));

      final first = tester.getRect(find.byType(VehicleCard).first);
      final second = tester.getRect(find.byType(VehicleCard).last);
      expect(first.left, 16);
      expect(first.right, 400 - 16);
      expect(second.top, greaterThan(first.bottom));
    });

    testWidgets('medium: one centred column at most 640 wide', (tester) async {
      await _pump(
        tester,
        _Harness(page: (_) => Stream.value([_panda])),
        size: const Size(800, 900),
      );

      final card = tester.getRect(find.byType(VehicleCard));
      expect(card.width, 640);
      expect(card.left, 80);
    });

    testWidgets('expanded: cards side by side in a grid', (tester) async {
      await _pump(
        tester,
        _Harness(page: (_) => Stream.value([_panda, _golf, _vehicle('v3')])),
        size: const Size(1000, 900),
      );

      final cards = find.byType(VehicleCard);
      final first = tester.getRect(cards.at(0));
      final second = tester.getRect(cards.at(1));
      final third = tester.getRect(cards.at(2));
      expect(second.top, first.top);
      expect(second.left, greaterThan(first.right));
      expect(first.width, lessThanOrEqualTo(VehiclesScreen.gridMaxCardWidth));
      expect(third.top, first.top);
      expect(first.left, 24);
    });
  });
}
