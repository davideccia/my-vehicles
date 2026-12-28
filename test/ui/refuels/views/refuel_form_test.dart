import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/save_record_error.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';
import 'package:my_vehicles/ui/core/widgets/adaptive_form.dart';
import 'package:my_vehicles/ui/core/widgets/tank_gauge.dart';
import 'package:my_vehicles/ui/refuels/views/refuel_form.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../core/widgets/dialog_test_app.dart';

const _vehicle = Vehicle(
  id: 'v1',
  plateNumber: 'AA000AA',
  brand: 'Fiat',
  model: '500',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
);

const _other = Vehicle(
  id: 'v2',
  plateNumber: 'BB111BB',
  brand: 'Alfa Romeo',
  model: 'Giulia',
  year: 2021,
  fuelType: FuelType.diesel,
  fuelUnit: FuelUnit.liters,
);

final _existing = VehicleRefuel(
  id: 'r1',
  vehicleId: 'v1',
  date: DateTime.utc(2024, 1, 15),
  unitPrice: 1.85,
  liters: 40,
  totalPrice: 74,
  tankStatus: 100,
  odometer: 10000,
);

typedef _Launcher = ({Object? Function() result, bool Function() completed});

Future<_Launcher> _open(
  WidgetTester tester, {
  VehicleRefuel? refuel,
  List<Vehicle> vehicles = const [_vehicle],
  String? vehicleId,
  FormSubmitCallback<VehicleRefuel>? onSubmit,
  Locale locale = const Locale('en'),
}) async {
  final launcher = await pumpDialogLauncher(
    tester,
    (context) => showAdaptiveForm<VehicleRefuel>(
      context,
      builder: (_) => RefuelForm(
        vehicles: vehicles,
        refuel: refuel,
        vehicleId: vehicleId,
        onSubmit: onSubmit,
        now: () => DateTime(2026, 6, 1, 15, 30),
      ),
    ),
    locale: locale,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return launcher;
}

Finder _field(String label) => find.widgetWithText(TextField, label);

String _text(WidgetTester tester, String label) =>
    tester.widget<TextField>(_field(label)).controller!.text;

Future<void> _enter(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), text);
  await tester.pump();
}

Future<void> _fillValid(WidgetTester tester) async {
  await _enter(tester, 'Unit price (€/L)', '1.850');
  await _enter(tester, 'Total price (€)', '74.00');
  await _enter(tester, 'Odometer (km)', '10000');
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapSubmit(WidgetTester tester, String label) =>
    _tapVisible(tester, find.widgetWithText(TextButton, label));

void main() {
  group('port of Kotlin VehicleRefuelFormDialogTest', () {
    testWidgets('add mode shows the add title', (tester) async {
      await _open(tester);
      expect(find.text('Add refuel'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Add'), findsOneWidget);
    });

    testWidgets('edit mode prefills the fields', (tester) async {
      await _open(tester, refuel: _existing);
      expect(find.text('Edit refuel'), findsOneWidget);
      expect(find.text('40.00'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Save'), findsOneWidget);
    });

    testWidgets('valid submit returns the refuel', (tester) async {
      final launcher = await _open(tester);
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');

      final refuel = launcher.result() as VehicleRefuel?;
      expect(refuel, isNotNull);
      expect(refuel!.vehicleId, 'v1');
      expect(refuel.liters, 40.0);
      expect(refuel.id, isEmpty);
      expect(refuel.unitPrice, 1.85);
      expect(refuel.totalPrice, 74.0);
      expect(refuel.odometer, 10000);
      // Today from the injected clock, as a UTC midnight.
      expect(refuel.date, DateTime.utc(2026, 6, 1));
    });

    testWidgets('Cancel dismisses with null', (tester) async {
      final launcher = await _open(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Add refuel'), findsNothing);
      expect(launcher.completed(), isTrue);
      expect(launcher.result(), isNull);
    });
  });

  testWidgets('74 / 1.85 auto-computes 40.00 liters', (tester) async {
    await _open(tester);
    expect(find.text('Computed from total and unit price'), findsOneWidget);
    await _enter(tester, 'Unit price (€/L)', '1.85');
    expect(_text(tester, 'Liters'), isEmpty);
    await _enter(tester, 'Total price (€)', '74');
    expect(_text(tester, 'Liters'), '40.00');
    // Rounded up to two decimals: 50 / 1.799 = 27.7932...
    await _enter(tester, 'Total price (€)', '50');
    await _enter(tester, 'Unit price (€/L)', '1.799');
    expect(_text(tester, 'Liters'), '27.80');
  });

  testWidgets('typing the quantity turns the auto-compute off', (tester) async {
    await _open(tester);
    await _enter(tester, 'Unit price (€/L)', '1.85');
    await _enter(tester, 'Total price (€)', '74');
    await _enter(tester, 'Liters', '39.5');
    expect(find.text('Computed from total and unit price'), findsNothing);

    await _enter(tester, 'Total price (€)', '92.5');
    expect(_text(tester, 'Liters'), '39.5');
    // Still off after clearing the field.
    await _enter(tester, 'Liters', '');
    await _enter(tester, 'Total price (€)', '74');
    expect(_text(tester, 'Liters'), isEmpty);
  });

  testWidgets('edit mode recomputes the quantity until it is typed', (
    tester,
  ) async {
    await _open(tester, refuel: _existing);
    await _enter(tester, 'Total price (€)', '92.50');
    expect(_text(tester, 'Liters'), '50.00');
  });

  testWidgets('comma decimals are accepted', (tester) async {
    final launcher = await _open(tester, locale: const Locale('it'));
    await _enter(tester, 'Prezzo unitario (€/L)', '1,850');
    await _enter(tester, 'Prezzo totale (€)', '74,00');
    expect(_text(tester, 'Litri'), '40.00');
    await _enter(tester, 'Chilometraggio (km)', '10000');
    await _tapSubmit(tester, 'Aggiungi');

    final refuel = launcher.result()! as VehicleRefuel;
    expect(refuel.unitPrice, 1.85);
    expect(refuel.totalPrice, 74.0);
    expect(refuel.liters, 40.0);
  });

  testWidgets('errors show only after the first submit', (tester) async {
    final launcher = await _open(tester);
    expect(find.text('Required field'), findsNothing);
    await _tapSubmit(tester, 'Add');
    // Unit price, total, liters and odometer.
    expect(find.text('Required field'), findsNWidgets(4));
    expect(launcher.completed(), isFalse);

    await _enter(tester, 'Unit price (€/L)', '0');
    expect(find.text('Enter a value greater than zero'), findsOneWidget);
  });

  testWidgets('the tank level is null while the switch is off', (tester) async {
    final launcher = await _open(tester);
    expect(find.byType(Slider), findsNothing);
    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleRefuel).tankStatus, isNull);
  });

  testWidgets('the tank switch shows the slider and gauge; the level is '
      'saved', (tester) async {
    final launcher = await _open(tester);
    await _fillValid(tester);
    await _tapVisible(tester, find.text('Tank level'));
    expect(find.byType(Slider), findsOneWidget);
    expect(find.byType(TankGauge), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).divisions, 20);

    // Drag to the far end: 100.
    await tester.ensureVisible(find.byType(Slider));
    await tester.drag(find.byType(Slider), const Offset(1000, 0));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);

    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleRefuel).tankStatus, 100);
  });

  testWidgets('edit prefills the tank level; turning it off clears it', (
    tester,
  ) async {
    final launcher = await _open(tester, refuel: _existing);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    await _tapVisible(tester, find.text('Tank level'));
    expect(find.byType(Slider), findsNothing);
    await _tapSubmit(tester, 'Save');

    final refuel = launcher.result()! as VehicleRefuel;
    expect(refuel.id, 'r1');
    expect(refuel.tankStatus, isNull);
    expect(refuel.date, DateTime.utc(2024, 1, 15));
  });

  testWidgets('a blank place is saved as null, others trimmed', (tester) async {
    var launcher = await _open(tester);
    await _fillValid(tester);
    await _enter(tester, 'Place (optional)', '   ');
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleRefuel).place, isNull);

    launcher = await _open(tester);
    await _fillValid(tester);
    await _enter(tester, 'Place (optional)', '  Q8 Bologna ');
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleRefuel).place, 'Q8 Bologna');
  });

  testWidgets('the vehicle comes from the dropdown', (tester) async {
    final launcher = await _open(tester, vehicles: const [_vehicle, _other]);
    await _tapVisible(tester, find.text('Fiat 500 (AA000AA)'));
    await tester.tap(find.text('Alfa Romeo Giulia (BB111BB)').last);
    await tester.pumpAndSettle();
    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleRefuel).vehicleId, 'v2');
  });

  testWidgets('a new refuel starts on the given vehicleId', (tester) async {
    final launcher = await _open(
      tester,
      vehicles: const [_vehicle, _other],
      vehicleId: 'v2',
    );
    expect(find.text('Alfa Romeo Giulia (BB111BB)'), findsOneWidget);
    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleRefuel).vehicleId, 'v2');
  });

  testWidgets('an unknown vehicleId falls back to the first vehicle', (
    tester,
  ) async {
    final launcher = await _open(
      tester,
      vehicles: const [_vehicle, _other],
      vehicleId: 'gone',
    );
    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleRefuel).vehicleId, 'v1');
  });

  testWidgets('no vehicles: the vehicle field is required', (tester) async {
    final launcher = await _open(tester, vehicles: const []);
    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect(find.text('Required field'), findsOneWidget);
    expect(launcher.completed(), isFalse);
  });

  group('with onSubmit', () {
    testWidgets('odometer too low shows under the odometer and keeps the '
        'form open', (tester) async {
      final launcher = await _open(
        tester,
        onSubmit: (_) async => const Result.error(OdometerTooLowError(12000)),
      );
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');

      expect(find.text('Odometer must be at least 12,000 km'), findsOneWidget);
      expect(find.text('Add refuel'), findsOneWidget);
      expect(find.text('Unknown error'), findsNothing);
      expect(launcher.completed(), isFalse);

      await _enter(tester, 'Odometer (km)', '12000');
      expect(find.text('Odometer must be at least 12,000 km'), findsNothing);
    });

    testWidgets('another failure shows errorUnknown in the banner', (
      tester,
    ) async {
      await _open(
        tester,
        onSubmit: (_) async => Result.error(Exception('disk full')),
      );
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');
      expect(find.text('Unknown error'), findsOneWidget);
    });

    testWidgets('Ok closes with the saved refuel', (tester) async {
      VehicleRefuel? saved;
      final launcher = await _open(
        tester,
        onSubmit: (r) async {
          saved = r;
          return const Result.ok(null);
        },
      );
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');
      expect(saved?.liters, 40.0);
      expect(launcher.result(), saved);
    });
  });

  group('layout', () {
    void setSize(WidgetTester tester, double width, {double height = 800}) {
      tester.view.physicalSize = Size(width, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('compact phone: full screen, no overflow, Italian', (
      tester,
    ) async {
      setSize(tester, 360, height: 640);
      await _open(tester, refuel: _existing, locale: const Locale('it'));
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Modifica rifornimento'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide: dialog, no overflow', (tester) async {
      setSize(tester, 1024);
      await _open(tester, refuel: _existing, locale: const Locale('it'));
      expect(find.byType(AppBar), findsNothing);
      expect(find.widgetWithText(TextButton, 'Salva'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text (2x) on a phone does not overflow', (tester) async {
      setSize(tester, 360, height: 640);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, refuel: _existing, locale: const Locale('it'));
      await tester.ensureVisible(find.byType(TankGauge));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
