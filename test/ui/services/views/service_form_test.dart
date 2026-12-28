import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/save_record_error.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/ui/core/service_icons.dart';
import 'package:my_vehicles/ui/core/widgets/adaptive_form.dart';
import 'package:my_vehicles/ui/services/views/service_form.dart';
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

const _vehicle2 = Vehicle(
  id: 'v2',
  plateNumber: 'BB111BB',
  brand: 'Alfa Romeo',
  model: 'Giulia',
  year: 2021,
  fuelType: FuelType.diesel,
  fuelUnit: FuelUnit.liters,
  color: '#0000FF',
);

const _serviceType = VehicleServiceType(
  id: 'st1',
  icon: 'build',
  label: 'Oil Change',
);

const _serviceType2 = VehicleServiceType(
  id: 'st2',
  icon: 'tire_repair',
  label: 'Tyres',
);

final _existing = VehicleService(
  id: 's1',
  vehicleId: 'v1',
  vehicleServiceTypeId: 'st1',
  date: DateTime.utc(2024, 3, 10),
  amount: 89.50,
  odometer: 20000,
);

typedef _Launcher = ({Object? Function() result, bool Function() completed});

Future<_Launcher> _open(
  WidgetTester tester, {
  VehicleService? service,
  List<Vehicle> vehicles = const [_vehicle],
  String? vehicleId,
  List<VehicleServiceType> serviceTypes = const [_serviceType],
  FormSubmitCallback<VehicleService>? onSubmit,
  Locale locale = const Locale('en'),
}) async {
  final launcher = await pumpDialogLauncher(
    tester,
    (context) => showAdaptiveForm<VehicleService>(
      context,
      builder: (_) => ServiceForm(
        vehicles: vehicles,
        serviceTypes: serviceTypes,
        service: service,
        vehicleId: vehicleId,
        onSubmit: onSubmit,
        clock: () => DateTime(2026, 6, 1, 23, 30),
      ),
    ),
    locale: locale,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return launcher;
}

Finder _field(String label) => find.widgetWithText(TextField, label);

Future<void> _enter(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), text);
  await tester.pump();
}

Future<void> _fillValid(WidgetTester tester) async {
  await _enter(tester, 'Amount (€)', '89.50');
  await _enter(tester, 'Odometer (km)', '20000');
}

Future<void> _tapSubmit(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.widgetWithText(TextButton, label));
  await tester.tap(find.widgetWithText(TextButton, label));
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String current, String next) async {
  await tester.ensureVisible(find.text(current).first);
  await tester.tap(find.text(current).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(next).last);
  await tester.pumpAndSettle();
}

void main() {
  group('port of Kotlin VehicleServiceFormDialogTest', () {
    testWidgets('add mode shows the add title', (tester) async {
      await _open(tester);
      expect(find.text('Add service'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Add'), findsOneWidget);
    });

    testWidgets('edit mode prefills the fields', (tester) async {
      await _open(tester, service: _existing);
      expect(find.text('Edit service'), findsOneWidget);
      expect(find.text('89.50'), findsOneWidget);
      expect(find.text('20000'), findsOneWidget);
      expect(find.text('10/03/2024'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Save'), findsOneWidget);
    });

    testWidgets('valid submit returns the service', (tester) async {
      final launcher = await _open(tester);
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');

      final service = launcher.result() as VehicleService?;
      expect(service, isNotNull);
      expect(service!.vehicleId, 'v1');
      expect(service.vehicleServiceTypeId, 'st1');
      expect(service.id, isEmpty);
      expect(service.amount, 89.5);
      expect(service.odometer, 20000);
      // Today on the injected clock, as a UTC date.
      expect(service.date, DateTime.utc(2026, 6, 1));
      expect(service.place, isNull);
      expect(service.notes, isNull);
    });

    testWidgets('Cancel dismisses with null', (tester) async {
      final launcher = await _open(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Add service'), findsNothing);
      expect(launcher.completed(), isTrue);
      expect(launcher.result(), isNull);
    });
  });

  testWidgets('errors show only after the first submit', (tester) async {
    final launcher = await _open(tester);
    expect(find.text('Required field'), findsNothing);

    await _tapSubmit(tester, 'Add');
    // Amount and odometer.
    expect(find.text('Required field'), findsNWidgets(2));
    expect(launcher.completed(), isFalse);

    await _enter(tester, 'Odometer (km)', '100');
    expect(find.text('Required field'), findsOneWidget);
  });

  testWidgets('a zero amount is rejected', (tester) async {
    final launcher = await _open(tester);
    await _fillValid(tester);
    await _enter(tester, 'Amount (€)', '0');
    await _tapSubmit(tester, 'Add');
    expect(find.text('Enter a value greater than zero'), findsOneWidget);
    expect(launcher.completed(), isFalse);
  });

  testWidgets('no service type selects nothing and is required', (
    tester,
  ) async {
    final launcher = await _open(tester, serviceTypes: const []);
    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect(find.text('Required field'), findsOneWidget);
    expect(launcher.completed(), isFalse);
  });

  testWidgets('blank place and notes are saved as null, others trimmed', (
    tester,
  ) async {
    final launcher = await _open(tester);
    await _fillValid(tester);
    await _enter(tester, 'Place (optional)', '   ');
    await _enter(tester, 'Notes (optional)', ' \n ');
    await _tapSubmit(tester, 'Add');
    final blank = launcher.result()! as VehicleService;
    expect(blank.place, isNull);
    expect(blank.notes, isNull);

    final again = await _open(tester);
    await _fillValid(tester);
    await _enter(tester, 'Place (optional)', ' Garage ');
    await _enter(tester, 'Notes (optional)', ' Filter\nand oil ');
    await _tapSubmit(tester, 'Add');
    final filled = again.result()! as VehicleService;
    expect(filled.place, 'Garage');
    expect(filled.notes, 'Filter\nand oil');
  });

  testWidgets('notes are a multi-line field', (tester) async {
    await _open(tester);
    final notes = tester.widget<TextField>(_field('Notes (optional)'));
    expect(notes.minLines, 3);
    expect(notes.maxLines, 6);
  });

  testWidgets('the service type entries are led by their icon', (tester) async {
    final launcher = await _open(
      tester,
      serviceTypes: const [_serviceType, _serviceType2],
    );
    // The selected type's icon leads the field.
    expect(find.byIcon(serviceIconForKey('build')), findsOneWidget);

    await tester.tap(find.text('Oil Change').first);
    await tester.pumpAndSettle();
    expect(find.byIcon(serviceIconForKey('tire_repair')), findsOneWidget);
    await tester.tap(find.text('Tyres').last);
    await tester.pumpAndSettle();
    expect(find.byIcon(serviceIconForKey('tire_repair')), findsOneWidget);

    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleService).vehicleServiceTypeId, 'st2');
  });

  testWidgets('a new service starts on the given vehicleId', (tester) async {
    final launcher = await _open(
      tester,
      vehicles: const [_vehicle, _vehicle2],
      vehicleId: 'v2',
    );
    expect(find.text('Alfa Romeo Giulia (BB111BB)'), findsOneWidget);
    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleService).vehicleId, 'v2');
  });

  testWidgets('the vehicle comes from the dropdown', (tester) async {
    final launcher = await _open(tester, vehicles: const [_vehicle, _vehicle2]);
    await _choose(tester, 'Fiat 500 (AA000AA)', 'Alfa Romeo Giulia (BB111BB)');
    await _fillValid(tester);
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleService).vehicleId, 'v2');
  });

  testWidgets('edit keeps the id and the other fields', (tester) async {
    final launcher = await _open(
      tester,
      service: _existing.copyWith(place: () => 'Garage', notes: () => 'Ok'),
    );
    await _enter(tester, 'Amount (€)', '99,90');
    await _tapSubmit(tester, 'Save');

    final service = launcher.result()! as VehicleService;
    expect(service.id, 's1');
    expect(service.amount, 99.9);
    expect(service.odometer, 20000);
    expect(service.date, DateTime.utc(2024, 3, 10));
    expect(service.place, 'Garage');
    expect(service.notes, 'Ok');
  });

  group('with onSubmit', () {
    testWidgets('odometer too low shows under the odometer and keeps the '
        'form open', (tester) async {
      final launcher = await _open(
        tester,
        onSubmit: (_) async => const Result.error(OdometerTooLowError(48210)),
      );
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');

      expect(find.text('Odometer must be at least 48,210 km'), findsOneWidget);
      expect(find.text('Unknown error'), findsNothing);
      expect(find.text('Add service'), findsOneWidget);
      expect(launcher.completed(), isFalse);

      await _enter(tester, 'Odometer (km)', '48210');
      expect(find.text('Odometer must be at least 48,210 km'), findsNothing);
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

    testWidgets('Ok closes with the saved service', (tester) async {
      VehicleService? saved;
      final launcher = await _open(
        tester,
        onSubmit: (s) async {
          saved = s;
          return const Result.ok(null);
        },
      );
      await _fillValid(tester);
      await _tapSubmit(tester, 'Add');
      expect(saved?.amount, 89.5);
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
      expect(find.text('Aggiungi manutenzione'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide: dialog, no overflow', (tester) async {
      setWidth(tester, 1024);
      await _open(tester, service: _existing, locale: const Locale('it'));
      expect(find.byType(AppBar), findsNothing);
      expect(find.widgetWithText(TextButton, 'Salva'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text (2x) on a phone does not overflow, with errors', (
      tester,
    ) async {
      setWidth(tester, 360, height: 640);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(
        tester,
        vehicles: const [_vehicle2],
        locale: const Locale('it'),
      );
      await _tapSubmit(tester, 'Aggiungi');
      expect(tester.takeException(), isNull);
    });
  });
}
