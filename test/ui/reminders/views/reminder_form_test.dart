import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/ui/core/service_icons.dart';
import 'package:my_vehicles/ui/core/widgets/adaptive_form.dart';
import 'package:my_vehicles/ui/reminders/views/reminder_form.dart';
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

final _existing = VehicleServiceReminder(
  id: 'rem1',
  vehicleId: 'v1',
  vehicleServiceTypeId: 'st1',
  every: 10000,
  createdAt: DateTime.utc(2024, 5, 20),
);

/// The form's clock: 1 March 2025, late in the evening.
DateTime _now() => DateTime(2025, 3, 1, 22, 30);

typedef _Launcher = ({Object? Function() result, bool Function() completed});

Future<_Launcher> _open(
  WidgetTester tester, {
  VehicleServiceReminder? reminder,
  List<Vehicle> vehicles = const [_vehicle],
  String? vehicleId,
  List<VehicleServiceType> serviceTypes = const [_serviceType],
  FormSubmitCallback<VehicleServiceReminder>? onSubmit,
  Locale locale = const Locale('en'),
  DateTime Function() clock = _now,
}) async {
  final launcher = await pumpDialogLauncher(
    tester,
    (context) => showReminderForm(
      context,
      vehicles: vehicles,
      serviceTypes: serviceTypes,
      reminder: reminder,
      vehicleId: vehicleId,
      onSubmit: onSubmit,
      clock: clock,
    ),
    locale: locale,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return launcher;
}

final Finder _every = find.widgetWithText(TextField, 'Every (km)');
final Finder _intervalValue = find.widgetWithText(TextField, 'Every (time)');
const _noThreshold = 'Enter at least one interval: in km, in time or both';

Future<void> _chooseUnit(WidgetTester tester, String from, String to) async {
  await tester.ensureVisible(find.text(from).first);
  await tester.tap(find.text(from).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(to).last);
  await tester.pumpAndSettle();
}

Future<void> _tapSubmit(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.widgetWithText(TextButton, label));
  await tester.tap(find.widgetWithText(TextButton, label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new reminder starts on the given vehicleId', (tester) async {
    final launcher = await _open(
      tester,
      vehicles: const [_vehicle, _vehicle2],
      vehicleId: 'v2',
    );
    expect(find.text('Alfa Romeo Giulia (BB111BB)'), findsOneWidget);
    await tester.enterText(_every, '10000');
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleServiceReminder).vehicleId, 'v2');
  });

  group('port of Kotlin VehicleServiceReminderFormDialogTest', () {
    testWidgets('add mode shows the add title', (tester) async {
      await _open(tester);
      expect(find.text('Add reminder'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Add'), findsOneWidget);
    });

    testWidgets('edit mode prefills the fields', (tester) async {
      await _open(tester, reminder: _existing);
      expect(find.text('Edit reminder'), findsOneWidget);
      expect(find.text('10000'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Save'), findsOneWidget);
    });

    testWidgets('valid submit returns the reminder', (tester) async {
      final launcher = await _open(tester);
      await tester.enterText(_every, '10000');
      await _tapSubmit(tester, 'Add');

      final reminder = launcher.result() as VehicleServiceReminder?;
      expect(reminder, isNotNull);
      expect(reminder!.every, 10000);
      expect(reminder.id, isEmpty);
      expect(reminder.vehicleId, 'v1');
      expect(reminder.vehicleServiceTypeId, 'st1');
    });

    testWidgets('Cancel dismisses with null', (tester) async {
      final launcher = await _open(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Add reminder'), findsNothing);
      expect(launcher.completed(), isTrue);
      expect(launcher.result(), isNull);
    });
  });

  group('every', () {
    testWidgets('both intervals empty: one form error, only after submit', (
      tester,
    ) async {
      final launcher = await _open(tester);
      expect(find.text(_noThreshold), findsNothing);
      await _tapSubmit(tester, 'Add');
      expect(find.text(_noThreshold), findsOneWidget);
      expect(find.text('Required field'), findsNothing);
      expect(launcher.completed(), isFalse);

      await tester.enterText(_intervalValue, '6');
      await tester.pump();
      expect(find.text(_noThreshold), findsNothing);
    });

    testWidgets('0 is rejected', (tester) async {
      final launcher = await _open(tester);
      await tester.enterText(_every, '0');
      await _tapSubmit(tester, 'Add');
      expect(find.text('Enter a value greater than zero'), findsOneWidget);
      expect(launcher.completed(), isFalse);
    });

    testWidgets('editing to 0 is rejected', (tester) async {
      final launcher = await _open(tester, reminder: _existing);
      await tester.enterText(_every, '0');
      await _tapSubmit(tester, 'Save');
      expect(find.text('Enter a value greater than zero'), findsOneWidget);
      expect(launcher.completed(), isFalse);
    });

    testWidgets('a minus sign cannot be typed, so -1 is not a negative', (
      tester,
    ) async {
      await _open(tester);
      await tester.enterText(_every, '-1');
      await tester.pump();
      expect(find.text('-1'), findsNothing);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('letters cannot be typed, so "abc" stays empty and required', (
      tester,
    ) async {
      final launcher = await _open(tester);
      await tester.enterText(_every, 'abc');
      await tester.pump();
      expect(find.text('abc'), findsNothing);
      await _tapSubmit(tester, 'Add');
      expect(find.text(_noThreshold), findsOneWidget);
      expect(launcher.completed(), isFalse);
    });
  });

  group('time interval', () {
    testWidgets('months by default; a time-only reminder', (tester) async {
      final launcher = await _open(tester);
      expect(find.text('months'), findsOneWidget);
      await tester.enterText(_intervalValue, '6');
      await _tapSubmit(tester, 'Add');

      final reminder = launcher.result()! as VehicleServiceReminder;
      expect(reminder.every, isNull);
      expect(
        reminder.interval,
        const ReminderInterval(value: 6, unit: IntervalUnit.months),
      );
    });

    testWidgets('km and years together', (tester) async {
      final launcher = await _open(tester);
      await tester.enterText(_every, '15000');
      await tester.enterText(_intervalValue, '1');
      await _chooseUnit(tester, 'months', 'years');
      await _tapSubmit(tester, 'Add');

      final reminder = launcher.result()! as VehicleServiceReminder;
      expect(reminder.every, 15000);
      expect(
        reminder.interval,
        const ReminderInterval(value: 1, unit: IntervalUnit.years),
      );
    });

    testWidgets('above the unit limit: "At most" the limit', (tester) async {
      final launcher = await _open(tester, locale: const Locale('it'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Ogni (tempo)'),
        '121',
      );
      await _tapSubmit(tester, 'Aggiungi');
      expect(find.text('Al massimo 120 mesi'), findsOneWidget);
      expect(launcher.completed(), isFalse);

      await _chooseUnit(tester, 'mesi', 'giorni');
      expect(find.text('Al massimo 120 mesi'), findsNothing);
      await _tapSubmit(tester, 'Aggiungi');
      expect(launcher.completed(), isTrue);
    });

    testWidgets('0 is not positive', (tester) async {
      final launcher = await _open(tester);
      await tester.enterText(_intervalValue, '0');
      await _tapSubmit(tester, 'Add');
      expect(find.text('Enter a value greater than zero'), findsOneWidget);
      expect(launcher.completed(), isFalse);
    });

    testWidgets('edit prefills the time block and keeps createdAt', (
      tester,
    ) async {
      final existing = _existing.copyWith(
        every: null,
        interval: const ReminderInterval(value: 2, unit: IntervalUnit.years),
      );
      final launcher = await _open(tester, reminder: existing);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('years'), findsOneWidget);
      await _tapSubmit(tester, 'Save');
      expect(launcher.result(), existing);
    });
  });

  testWidgets('a new reminder is created on the clock\'s local date', (
    tester,
  ) async {
    final launcher = await _open(tester);
    await tester.enterText(_every, '10000');
    await _tapSubmit(tester, 'Add');
    expect(
      (launcher.result()! as VehicleServiceReminder).createdAt,
      DateTime.utc(2025, 3),
    );
  });

  testWidgets('vehicle and service type come from the dropdowns, the types '
      'led by their icon', (tester) async {
    final launcher = await _open(
      tester,
      vehicles: const [_vehicle, _vehicle2],
      serviceTypes: const [_serviceType, _serviceType2],
    );
    expect(find.byIcon(serviceIconForKey('build')), findsOneWidget);

    await tester.tap(find.text('Fiat 500 (AA000AA)').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alfa Romeo Giulia (BB111BB)').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Oil Change').first);
    await tester.pumpAndSettle();
    expect(find.byIcon(serviceIconForKey('tire_repair')), findsOneWidget);
    await tester.tap(find.text('Tyres').last);
    await tester.pumpAndSettle();

    await tester.enterText(_every, '15000');
    await _tapSubmit(tester, 'Add');
    final reminder = launcher.result()! as VehicleServiceReminder;
    expect(reminder.vehicleId, 'v2');
    expect(reminder.vehicleServiceTypeId, 'st2');
    expect(reminder.every, 15000);
  });

  testWidgets('no vehicles or types: both required', (tester) async {
    final launcher = await _open(
      tester,
      vehicles: const [],
      serviceTypes: const [],
    );
    await tester.enterText(_every, '1000');
    await _tapSubmit(tester, 'Add');
    expect(find.text('Required field'), findsNWidgets(2));
    expect(launcher.completed(), isFalse);
  });

  testWidgets('edit keeps the id', (tester) async {
    final launcher = await _open(tester, reminder: _existing);
    await tester.enterText(_every, '12000');
    await _tapSubmit(tester, 'Save');
    expect(launcher.result(), _existing.copyWith(every: 12000));
  });

  group('with onSubmit', () {
    testWidgets('a failure shows errorUnknown and keeps the form open', (
      tester,
    ) async {
      final launcher = await _open(
        tester,
        onSubmit: (_) async => Result.error(Exception('disk full')),
      );
      await tester.enterText(_every, '10000');
      await _tapSubmit(tester, 'Add');
      expect(find.text('Unknown error'), findsOneWidget);
      expect(launcher.completed(), isFalse);
    });

    testWidgets('Ok closes with the saved reminder', (tester) async {
      VehicleServiceReminder? saved;
      final launcher = await _open(
        tester,
        onSubmit: (r) async {
          saved = r;
          return const Result.ok(null);
        },
      );
      await tester.enterText(_every, '10000');
      await _tapSubmit(tester, 'Add');
      expect(saved?.every, 10000);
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
      expect(find.text('Aggiungi promemoria'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide: dialog, no overflow', (tester) async {
      setWidth(tester, 1024);
      await _open(tester, reminder: _existing, locale: const Locale('it'));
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
      expect(
        find.text('Inserisci almeno un intervallo: in km, di tempo o entrambi'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
