import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/forms/vehicle_form.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/save_vehicle_error.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/ui/core/widgets/adaptive_form.dart';
import 'package:my_vehicles/ui/core/widgets/vehicle_color_picker.dart';
import 'package:my_vehicles/ui/vehicles/views/vehicle_form.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../core/widgets/dialog_test_app.dart';

const _existing = Vehicle(
  id: 'v1',
  plateNumber: 'AA000AA',
  brand: 'Fiat',
  model: '500',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
);

typedef _Launcher = ({Object? Function() result, bool Function() completed});

Future<_Launcher> _open(
  WidgetTester tester, {
  Vehicle? vehicle,
  FormSubmitCallback<Vehicle>? onSubmit,
  Locale locale = const Locale('en'),
}) async {
  final launcher = await pumpDialogLauncher(
    tester,
    (context) => showAdaptiveForm<Vehicle>(
      context,
      builder: (_) => VehicleForm(
        vehicle: vehicle,
        onSubmit: onSubmit,
        validator: VehicleFormValidator(now: () => DateTime(2026, 6, 1)),
      ),
    ),
    locale: locale,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return launcher;
}

Finder _field(String label) => find.widgetWithText(TextField, label);

Future<void> _fillValid(WidgetTester tester) async {
  await tester.enterText(_field('Plate number'), 'BB111BB');
  await tester.enterText(_field('Brand'), 'Alfa Romeo');
  await tester.enterText(_field('Model'), 'Giulia');
  await tester.enterText(_field('Year'), '2021');
  await tester.enterText(_field('Purchase odometer (km)'), '5000');
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapSubmit(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.widgetWithText(TextButton, label));
  await tester.tap(find.widgetWithText(TextButton, label));
  await tester.pumpAndSettle();
}

void main() {
  group('port of Kotlin VehicleFormDialogTest', () {
    testWidgets('add mode shows the add title', (tester) async {
      await _open(tester);
      expect(find.text('Add vehicle'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Add'), findsOneWidget);
    });

    testWidgets('edit mode prefills the fields', (tester) async {
      await _open(tester, vehicle: _existing);
      expect(find.text('Edit vehicle'), findsOneWidget);
      expect(find.text('AA000AA'), findsOneWidget);
      expect(find.text('Fiat'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Save'), findsOneWidget);
    });

    testWidgets('valid submit returns the vehicle', (tester) async {
      final launcher = await _open(tester);
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');

      final vehicle = launcher.result() as Vehicle?;
      expect(vehicle, isNotNull);
      expect(vehicle!.plateNumber, 'BB111BB');
      expect(vehicle.id, isEmpty);
      expect(vehicle.brand, 'Alfa Romeo');
      expect(vehicle.model, 'Giulia');
      expect(vehicle.year, 2021);
      expect(vehicle.purchaseOdometer, 5000);
      expect(vehicle.fuelType, FuelType.petrol);
      expect(vehicle.fuelUnit, FuelUnit.liters);
      expect(vehicle.color, '#FFFFFF');
      expect(vehicle.purchaseDate, isNull);
    });

    testWidgets('Cancel dismisses with null', (tester) async {
      final launcher = await _open(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Add vehicle'), findsNothing);
      expect(launcher.completed(), isTrue);
      expect(launcher.result(), isNull);
    });
  });

  testWidgets('errors show only after the first submit', (tester) async {
    final launcher = await _open(tester);
    expect(find.text('Required field'), findsNothing);
    expect(find.text('Invalid year'), findsNothing);

    await _tapSubmit(tester, 'Add');

    // Plate, brand, model and purchase odometer.
    expect(find.text('Required field'), findsNWidgets(4));
    expect(find.text('Invalid year'), findsOneWidget);
    expect(launcher.completed(), isFalse);

    await tester.enterText(_field('Brand'), 'Fiat');
    await tester.pump();
    expect(find.text('Required field'), findsNWidgets(3));
  });

  testWidgets('invalid year shows errorInvalidYear', (tester) async {
    final launcher = await _open(tester);
    await _fillValid(tester);
    await tester.enterText(_field('Year'), '1800');
    await _tapSubmit(tester, 'Add');

    expect(find.text('Invalid year'), findsOneWidget);
    expect(launcher.completed(), isFalse);

    // Next year is the latest accepted (clock fixed at 2026).
    await tester.enterText(_field('Year'), '2028');
    await tester.pump();
    expect(find.text('Invalid year'), findsOneWidget);
    await tester.enterText(_field('Year'), '2027');
    await tester.pump();
    expect(find.text('Invalid year'), findsNothing);
  });

  testWidgets('the plate is upper-cased while typing and saved trimmed', (
    tester,
  ) async {
    final launcher = await _open(tester);
    await _fillValid(tester);
    await tester.enterText(_field('Plate number'), '  cd 222 ef ');
    await tester.pump();
    expect(find.text('  CD 222 EF '), findsOneWidget);

    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as Vehicle).plateNumber, 'CD 222 EF');
  });

  testWidgets('the selected colour is in the output', (tester) async {
    final launcher = await _open(tester);
    await _tapVisible(tester, find.bySemanticsLabel('Blue'));
    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as Vehicle).color, '#0000FF');
  });

  testWidgets('edit keeps the id and the other fields', (tester) async {
    final launcher = await _open(
      tester,
      vehicle: _existing.copyWith(
        purchaseOdometer: () => 1200,
        purchaseDate: () => DateTime.utc(2020, 3, 4),
        color: '#2196F3',
      ),
    );
    expect(find.text('04/03/2020'), findsOneWidget);
    await tester.enterText(_field('Model'), 'Panda');
    await _tapSubmit(tester, 'Save');

    final vehicle = launcher.result()! as Vehicle;
    expect(vehicle.id, 'v1');
    expect(vehicle.model, 'Panda');
    expect(vehicle.plateNumber, 'AA000AA');
    expect(vehicle.purchaseOdometer, 1200);
    expect(vehicle.purchaseDate, DateTime.utc(2020, 3, 4));
    // A colour outside the palette survives an edit.
    expect(vehicle.color, '#2196F3');
  });

  testWidgets('the purchase date is picked and can be cleared', (tester) async {
    final launcher = await _open(
      tester,
      vehicle: _existing.copyWith(
        purchaseOdometer: () => 0,
        purchaseDate: () => DateTime.utc(2020, 3, 4),
      ),
    );
    await _tapVisible(tester, find.byTooltip('Clear date'));
    expect(find.text('04/03/2020'), findsNothing);
    expect(find.byTooltip('Clear date'), findsNothing);
    await _tapSubmit(tester, 'Save');
    expect((launcher.result()! as Vehicle).purchaseDate, isNull);
  });

  testWidgets('fuel type comes from the dropdown', (tester) async {
    final launcher = await _open(tester);
    await _fillValid(tester);
    await _tapVisible(tester, find.text('Petrol'));
    await tester.tap(find.text('Diesel').last);
    await tester.pumpAndSettle();
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as Vehicle).fuelType, FuelType.diesel);
  });

  group('with onSubmit', () {
    testWidgets('a duplicate plate shows under the plate and keeps the form '
        'open', (tester) async {
      final launcher = await _open(
        tester,
        onSubmit: (_) async => const Result.error(DuplicatePlateError()),
      );
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');

      expect(find.text('A vehicle with this plate already exists'), findsOne);
      expect(find.text('Add vehicle'), findsOneWidget);
      expect(launcher.completed(), isFalse);

      await tester.enterText(_field('Plate number'), 'BB112BB');
      await tester.pump();
      expect(
        find.text('A vehicle with this plate already exists'),
        findsNothing,
      );
    });

    testWidgets('another failure shows errorUnknown in the banner', (
      tester,
    ) async {
      await _open(
        tester,
        onSubmit: (_) async =>
            const Result.error(UnknownSaveVehicleError('disk full')),
      );
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');
      expect(find.text('Unknown error'), findsOneWidget);
    });

    testWidgets('Ok closes with the saved vehicle', (tester) async {
      Vehicle? saved;
      final launcher = await _open(
        tester,
        onSubmit: (v) async {
          saved = v;
          return const Result.ok(null);
        },
      );
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');
      expect(saved?.plateNumber, 'BB111BB');
      expect(launcher.result(), saved);
    });
  });

  group('layout', () {
    void setWidth(WidgetTester tester, double width, {double height = 800}) {
      tester.view.physicalSize = Size(width, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('compact phone: full screen, no overflow, Italian', (
      tester,
    ) async {
      setWidth(tester, 360, height: 640);
      await _open(tester, locale: const Locale('it'));
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Aggiungi veicolo'), findsOneWidget);
      expect(find.byType(VehicleColorPicker), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide: dialog, no overflow', (tester) async {
      setWidth(tester, 1024);
      await _open(tester, vehicle: _existing, locale: const Locale('it'));
      expect(find.byType(AppBar), findsNothing);
      expect(find.widgetWithText(TextButton, 'Salva'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text (2x) on a phone does not overflow', (tester) async {
      setWidth(tester, 360, height: 640);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, locale: const Locale('it'));
      expect(tester.takeException(), isNull);
    });
  });
}
