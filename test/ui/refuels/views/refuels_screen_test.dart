import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/save_record_error.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';
import 'package:my_vehicles/domain/use_cases/add_refuel_use_case.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/vehicle_colors.dart';
import 'package:my_vehicles/ui/core/widgets/color_dot.dart';
import 'package:my_vehicles/ui/core/widgets/loading_state.dart';
import 'package:my_vehicles/ui/core/widgets/record_card.dart';
import 'package:my_vehicles/ui/core/widgets/record_dropdowns.dart';
import 'package:my_vehicles/ui/core/widgets/tank_gauge.dart';
import 'package:my_vehicles/ui/core/widgets/vehicle_avatar.dart';
import 'package:my_vehicles/ui/refuels/view_models/refuels_view_model.dart';
import 'package:my_vehicles/ui/refuels/views/refuel_card.dart';
import 'package:my_vehicles/ui/refuels/views/refuels_screen.dart';
import 'package:my_vehicles/utils/result.dart';

/// In-memory refuels, newest first as inserted; every page stream
/// re-emits on each change.
class _FakeRefuelRepository implements VehicleRefuelRepository {
  _FakeRefuelRepository(List<VehicleRefuel> refuels) : rows = [...refuels];

  final List<VehicleRefuel> rows;
  final _changes = StreamController<void>.broadcast();
  Exception? pageError;
  Result<void> deleteResult = const Result.ok(null);
  final updated = <VehicleRefuel>[];
  final requestedLimits = <int>[];

  void _changed() => _changes.add(null);

  @override
  Stream<List<VehicleRefuel>> watchPage({
    String? vehicleId,
    required int limit,
  }) async* {
    requestedLimits.add(limit);
    if (pageError case final error?) throw error;
    List<VehicleRefuel> page() => rows
        .where((r) => vehicleId == null || r.vehicleId == vehicleId)
        .take(limit)
        .toList();
    yield page();
    await for (final _ in _changes.stream) {
      yield page();
    }
  }

  @override
  Future<Result<void>> update(VehicleRefuel refuel) async {
    updated.add(refuel);
    rows[rows.indexWhere((r) => r.id == refuel.id)] = refuel;
    _changed();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> delete(String id) async {
    if (deleteResult is Ok) {
      rows.removeWhere((r) => r.id == id);
      _changed();
    }
    return deleteResult;
  }

  @override
  Future<Result<VehicleRefuel>> add(VehicleRefuel refuel) async {
    final stored = refuel.copyWith(id: 'new${rows.length}');
    rows.insert(0, stored);
    _changed();
    return Result.ok(stored);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeVehicleRepository implements VehicleRepository {
  _FakeVehicleRepository(this.vehicles);

  final List<Vehicle> vehicles;

  @override
  Stream<List<Vehicle>> watchAll() => Stream.value(vehicles);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockAddRefuel extends Mock implements AddRefuelUseCase {}

const _panda = Vehicle(
  id: 'v1',
  plateNumber: 'AA000AA',
  brand: 'Fiat',
  model: 'Panda',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
  color: '#FF0000',
);

const _golf = Vehicle(
  id: 'v2',
  plateNumber: 'BB111BB',
  brand: 'Volkswagen',
  model: 'Golf',
  year: 2021,
  fuelType: FuelType.diesel,
  fuelUnit: FuelUnit.liters,
  color: '#0000FF',
);

VehicleRefuel _refuel(
  String id, {
  String vehicleId = 'v1',
  int? tankStatus,
  String? place,
  int? odometer = 48210,
  double total = 58.02,
  double liters = 32.4,
}) => VehicleRefuel(
  id: id,
  vehicleId: vehicleId,
  date: DateTime.utc(2026, 12, 21),
  unitPrice: 1.791,
  liters: liters,
  totalPrice: total,
  tankStatus: tankStatus,
  place: place,
  odometer: odometer,
);

void main() {
  setUpAll(() => registerFallbackValue(_refuel('fallback')));

  late _FakeRefuelRepository refuels;
  late _MockAddRefuel addRefuel;
  late RefuelsViewModel vm;

  Future<void> pumpScreen(
    WidgetTester tester, {
    List<Vehicle> vehicles = const [_panda, _golf],
    List<VehicleRefuel> rows = const [],
    int pageSize = 20,
    Locale locale = const Locale('en'),
    Size size = const Size(400, 800),
    bool withRouter = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    refuels = _FakeRefuelRepository(rows);
    addRefuel = _MockAddRefuel();
    when(() => addRefuel(any())).thenAnswer(
      (invocation) =>
          refuels.add(invocation.positionalArguments.single as VehicleRefuel),
    );
    vm = RefuelsViewModel(
      refuelRepository: refuels,
      vehicleRepository: _FakeVehicleRepository(vehicles),
      addRefuelUseCase: addRefuel,
      pageSize: pageSize,
    );
    addTearDown(vm.dispose);
    final screen = RefuelsScreen(viewModel: vm);
    final theme = AppTheme.light();
    if (withRouter) {
      final router = GoRouter(
        initialLocation: '/refuels',
        routes: [
          GoRoute(path: '/refuels', builder: (_, _) => screen),
          GoRoute(
            path: '/vehicles',
            builder: (_, _) => const Scaffold(body: Text('vehicles tab')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: theme,
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: appSupportedLocales,
          routerConfig: router,
        ),
      );
    } else {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: screen,
        ),
      );
    }
    await tester.pumpAndSettle();
  }

  Finder fab() => find.byType(FloatingActionButton);

  Finder chip(String label) => find.widgetWithText(FilterChip, label);

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester, String refuelId) => tapAndSettle(
    tester,
    find.descendant(
      of: find.byKey(ValueKey(refuelId)),
      matching: find.byTooltip('More actions'),
    ),
  );

  group('card', () {
    testWidgets('shows vehicle, date · km, total and quantity', (tester) async {
      await pumpScreen(tester, rows: [_refuel('r1', place: 'Q8 Bologna')]);

      final card = find.byType(RefuelCard);
      expect(card, findsOneWidget);
      Finder inCard(String text) =>
          find.descendant(of: card, matching: find.text(text));
      expect(inCard('Fiat Panda'), findsOneWidget);
      expect(inCard('21/12/2026 · 48,210 km'), findsOneWidget);
      expect(inCard('€58.02'), findsOneWidget);
      expect(inCard('32.40 L'), findsOneWidget);
      expect(inCard('Q8 Bologna'), findsOneWidget);
    });

    testWidgets('uses Italian number formats', (tester) async {
      await pumpScreen(
        tester,
        rows: [_refuel('r1')],
        locale: const Locale('it'),
      );
      expect(find.text('21/12/2026 · 48.210 km'), findsOneWidget);
      expect(find.text('€58,02'), findsOneWidget);
      expect(find.text('32,40 L'), findsOneWidget);
    });

    testWidgets('without odometer the subtitle is the date only', (
      tester,
    ) async {
      await pumpScreen(tester, rows: [_refuel('r1', odometer: null)]);
      expect(find.text('21/12/2026'), findsOneWidget);
    });

    testWidgets('tank gauge only when tankStatus is present', (tester) async {
      await pumpScreen(
        tester,
        rows: [_refuel('r1', tankStatus: 75), _refuel('r2')],
      );

      Finder gaugeIn(String id) => find.descendant(
        of: find.byKey(ValueKey(id)),
        matching: find.byType(TankGauge),
      );
      expect(gaugeIn('r1'), findsOneWidget);
      expect(tester.widget<TankGauge>(gaugeIn('r1')).level, 75);
      expect(gaugeIn('r2'), findsNothing);
    });

    testWidgets('unknown vehicle falls back to id, #4CAF50 and "L"', (
      tester,
    ) async {
      await pumpScreen(tester, rows: [_refuel('r1', vehicleId: 'gone-42')]);

      final card = find.byKey(const ValueKey('r1'));
      expect(
        find.descendant(of: card, matching: find.text('gone-42')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('32.40 L')),
        findsOneWidget,
      );
      final dot = tester.widget<ColorDot>(
        find.descendant(
          of: find.byType(VehicleAvatar),
          matching: find.byType(ColorDot),
        ),
      );
      expect(dot.color, vehicleColorFallback);
      expect(vehicleColorToHex(dot.color), '#4CAF50');
    });
  });

  group('filter', () {
    testWidgets('chips set the filter to an id and back to null', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        rows: [
          _refuel('r1'),
          _refuel('r2', vehicleId: 'v2'),
        ],
      );
      expect(vm.vehicleFilter, isNull);
      expect(find.byType(RefuelCard), findsNWidgets(2));

      await tapAndSettle(tester, chip('Volkswagen Golf'));
      expect(vm.vehicleFilter, 'v2');
      expect(find.byType(RefuelCard), findsOneWidget);
      expect(find.byKey(const ValueKey('r2')), findsOneWidget);

      await tapAndSettle(tester, chip('All vehicles'));
      expect(vm.vehicleFilter, isNull);
      expect(find.byType(RefuelCard), findsNWidgets(2));
    });

    testWidgets('a filter with no refuels has no add button but the FAB', (
      tester,
    ) async {
      await pumpScreen(tester, rows: [_refuel('r1')]);
      await tapAndSettle(tester, chip('Volkswagen Golf'));

      expect(find.text('No refuels added'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Add refuel'), findsNothing);
      expect(fab(), findsOneWidget);
      expect(chip('All vehicles'), findsOneWidget);
    });

    testWidgets('a new refuel starts on the filtered vehicle', (tester) async {
      await pumpScreen(tester, rows: [_refuel('r1')]);
      await tapAndSettle(tester, chip('Volkswagen Golf'));

      await tapAndSettle(tester, fab());

      expect(
        tester.widget<VehicleDropdown>(find.byType(VehicleDropdown)).selectedId,
        'v2',
      );
    });
  });

  group('add', () {
    Future<void> fillForm(WidgetTester tester, String odometer) async {
      Future<void> enter(String label, String text) async {
        final field = find.widgetWithText(TextField, label);
        await tester.ensureVisible(field);
        await tester.enterText(field, text);
        await tester.pump();
      }

      await enter('Unit price (€/L)', '1.850');
      await enter('Total price (€)', '74.00');
      await enter('Odometer (km)', odometer);
    }

    testWidgets('odometer too low keeps the form open; success closes it', (
      tester,
    ) async {
      await pumpScreen(tester, rows: [_refuel('r1')]);
      when(
        () => addRefuel(any()),
      ).thenAnswer((_) async => const Result.error(OdometerTooLowError(48210)));

      await tapAndSettle(tester, fab());
      expect(find.text('Add refuel'), findsWidgets);
      await fillForm(tester, '40000');
      await tapAndSettle(tester, find.widgetWithText(TextButton, 'Add'));

      expect(find.text('Odometer must be at least 48,210 km'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Add'), findsOneWidget);
      expect(refuels.rows, hasLength(1));

      when(() => addRefuel(any())).thenAnswer(
        (invocation) =>
            refuels.add(invocation.positionalArguments.single as VehicleRefuel),
      );
      await fillForm(tester, '49000');
      await tapAndSettle(tester, find.widgetWithText(TextButton, 'Add'));

      expect(find.widgetWithText(TextButton, 'Add'), findsNothing);
      expect(refuels.rows, hasLength(2));
      expect(refuels.rows.first.odometer, 49000);
      expect(find.byType(RefuelCard), findsNWidgets(2));
    });

    testWidgets('empty list: the empty state adds, no FAB', (tester) async {
      await pumpScreen(tester);

      expect(find.text('No refuels added'), findsOneWidget);
      expect(fab(), findsNothing);
      expect(chip('All vehicles'), findsNothing);

      await tapAndSettle(
        tester,
        find.widgetWithText(FilledButton, 'Add refuel'),
      );
      expect(find.widgetWithText(TextButton, 'Add'), findsOneWidget);
    });

    testWidgets('no vehicles: offers to add a vehicle in the Vehicles tab', (
      tester,
    ) async {
      await pumpScreen(tester, vehicles: const [], withRouter: true);

      expect(find.text('No vehicles added'), findsOneWidget);
      expect(find.text('No refuels added'), findsNothing);
      expect(fab(), findsNothing);

      await tapAndSettle(
        tester,
        find.widgetWithText(FilledButton, 'Add vehicle'),
      );
      expect(find.text('vehicles tab'), findsOneWidget);
    });
  });

  group('edit and delete', () {
    testWidgets('tapping the card edits the refuel', (tester) async {
      await pumpScreen(tester, rows: [_refuel('r1')]);

      await tapAndSettle(tester, find.byType(RecordCard));
      expect(find.text('Edit refuel'), findsWidgets);
      final total = find.widgetWithText(TextField, 'Total price (€)');
      await tester.enterText(total, '60.00');
      await tester.pump();
      await tapAndSettle(tester, find.widgetWithText(TextButton, 'Save'));

      expect(find.widgetWithText(TextButton, 'Save'), findsNothing);
      expect(refuels.updated.single.id, 'r1');
      expect(refuels.updated.single.totalPrice, 60);
      expect(find.text('€60.00'), findsOneWidget);
    });

    testWidgets('menu Edit opens the edit form', (tester) async {
      await pumpScreen(tester, rows: [_refuel('r1')]);
      await openMenu(tester, 'r1');
      await tapAndSettle(tester, find.text('Edit'));
      expect(find.widgetWithText(TextButton, 'Save'), findsOneWidget);
    });

    testWidgets('delete asks for confirmation, then removes the card', (
      tester,
    ) async {
      await pumpScreen(tester, rows: [_refuel('r1'), _refuel('r2')]);

      await openMenu(tester, 'r1');
      await tapAndSettle(tester, find.text('Delete'));
      // Cancel keeps it.
      await tapAndSettle(tester, find.text('Cancel'));
      expect(refuels.rows, hasLength(2));

      await openMenu(tester, 'r1');
      await tapAndSettle(tester, find.text('Delete'));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      expect(refuels.rows.map((r) => r.id), ['r2']);
      expect(find.byKey(const ValueKey('r1')), findsNothing);
    });

    testWidgets('a failed delete shows the error snackbar', (tester) async {
      await pumpScreen(tester, rows: [_refuel('r1')]);
      refuels.deleteResult = Result.error(Exception('db'));

      await openMenu(tester, 'r1');
      await tapAndSettle(tester, find.text('Delete'));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      expect(find.text('Unknown error'), findsOneWidget);
      expect(find.byKey(const ValueKey('r1')), findsOneWidget);
    });
  });

  testWidgets('a stream error shows the loading error', (tester) async {
    await pumpScreen(tester);
    refuels.pageError = Exception('boom');
    vm.setVehicleFilter('v1');
    await tester.pumpAndSettle();
    expect(find.text('Error loading refuels'), findsOneWidget);
  });

  testWidgets('scrolling to the footer loads the next page', (tester) async {
    await pumpScreen(
      tester,
      pageSize: 5,
      rows: [for (var i = 0; i < 12; i++) _refuel('r$i')],
    );
    // The first page doesn't fill the viewport plus its cache extent, so
    // the footer already asked for the second one.
    expect(refuels.requestedLimits.take(2), [5, 10]);
    expect(vm.refuels, hasLength(10));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('r11')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(vm.refuels, hasLength(12));
    expect(refuels.requestedLimits, [5, 10, 15]);
    expect(vm.hasMore, isFalse);
    expect(find.byType(LoadingState), findsNothing);
  });

  testWidgets('a 360dp phone at 2x text does not overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(
      tester,
      size: const Size(360, 740),
      locale: const Locale('it'),
      rows: [
        _refuel('r1', tankStatus: 50, place: 'Eni · A14 Secchia Ovest'),
        _refuel('r2', total: 1234.56, liters: 999.99),
      ],
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(RefuelCard), findsWidgets);
  });

  group('adaptive width', () {
    Future<double> cardWidth(WidgetTester tester, double window) async {
      await pumpScreen(tester, rows: [_refuel('r1')], size: Size(window, 900));
      return tester.getSize(find.byType(RecordCard)).width;
    }

    testWidgets('compact: margin 16', (tester) async {
      expect(await cardWidth(tester, 400), 400 - 32);
    });

    testWidgets('medium: max 640', (tester) async {
      expect(await cardWidth(tester, 800), 640);
    });

    testWidgets('expanded: max 720', (tester) async {
      expect(await cardWidth(tester, 1000), 720);
    });

    testWidgets('large: max 840', (tester) async {
      expect(await cardWidth(tester, 1400), 840);
    });
  });
}
