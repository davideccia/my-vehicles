import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';
import 'package:my_vehicles/ui/core/widgets/reminder_progress_bar.dart';
import 'package:my_vehicles/ui/core/widgets/reminder_status_chip.dart';
import 'package:my_vehicles/ui/reminders/views/reminder_card.dart';

import '../../core/widgets/widget_test_app.dart';

const _vehicle = Vehicle(
  id: 'v1',
  plateNumber: 'AA000AA',
  brand: 'Fiat',
  model: '500',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
);

const _type = VehicleServiceType(id: 't1', icon: 'build', label: 'Tagliando');

/// 1 March 2025.
final _today = toEpochDay(DateTime.utc(2025, 3));

VehicleServiceReminder _reminder({int? every, ReminderInterval? interval}) =>
    VehicleServiceReminder(
      id: 'r1',
      vehicleId: 'v1',
      vehicleServiceTypeId: 't1',
      every: every,
      interval: interval,
      createdAt: DateTime.utc(2025),
    );

/// A 1-year time threshold counted from [anchor].
TimeProgress _yearFrom(DateTime anchor) => TimeProgress.compute(
  anchorDate: anchor,
  interval: const ReminderInterval(value: 1, unit: IntervalUnit.years),
  today: _today,
);

KmProgress _km(int current) => KmProgress.compute(
  currentOdometer: current,
  lastServiceOdometer: 0,
  every: 15000,
);

void main() {
  Future<void> pumpCard(
    WidgetTester tester,
    VehicleServiceReminder reminder,
    ReminderProgress progress, {
    Locale locale = const Locale('it'),
    bool summary = false,
  }) async {
    await pumpInApp(
      tester,
      summary
          ? ReminderSummaryCard(
              reminder: reminder,
              progress: progress,
              vehicle: _vehicle,
              serviceType: _type,
              onTap: () {},
            )
          : ReminderCard(
              reminder: reminder,
              progress: progress,
              vehicle: _vehicle,
              serviceType: _type,
              lastServiceDate: null,
              onEdit: () {},
              onDelete: () {},
            ),
      locale: locale,
      scrollable: true,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('km only: one bar with the interval, as before', (tester) async {
    await pumpCard(
      tester,
      _reminder(every: 15000),
      ReminderProgress(km: _km(11800)),
    );

    expect(find.byType(ReminderProgressBar), findsOneWidget);
    expect(find.text('Mancano 3.200 km'), findsOneWidget);
    expect(find.text('Ogni 15.000 km'), findsOneWidget);
    expect(find.textContaining('Scade'), findsNothing);
  });

  testWidgets('time only: one bar with the due date and the interval', (
    tester,
  ) async {
    await pumpCard(
      tester,
      _reminder(
        interval: const ReminderInterval(value: 1, unit: IntervalUnit.years),
      ),
      ReminderProgress(time: _yearFrom(DateTime.utc(2024, 4))),
    );

    expect(find.byType(ReminderProgressBar), findsOneWidget);
    expect(find.text('Mancano 31 giorni'), findsOneWidget);
    expect(find.text('Scade il 01/04/2025'), findsOneWidget);
    expect(find.text('Ogni 1 anno'), findsOneWidget);
    expect(
      tester.widget<ReminderStatusChip>(find.byType(ReminderStatusChip)).status,
      ReminderStatus.dueSoon,
    );
  });

  testWidgets('both: a bar per threshold, the chip shows the worse', (
    tester,
  ) async {
    final reminder = _reminder(
      every: 15000,
      interval: const ReminderInterval(value: 1, unit: IntervalUnit.years),
    );
    // km fine, time overdue by 2 months.
    final progress = ReminderProgress(
      km: _km(3000),
      time: _yearFrom(DateTime.utc(2024)),
    );
    await pumpCard(tester, reminder, progress);

    final bars = tester
        .widgetList<ReminderProgressBar>(find.byType(ReminderProgressBar))
        .toList();
    expect(bars.map((b) => b.threshold), [progress.km, progress.time]);
    expect(find.text('Mancano 12.000 km'), findsOneWidget);
    expect(find.text('Scade a 15.000 km'), findsOneWidget);
    expect(find.text('Scaduto da 2 mesi'), findsOneWidget);
    expect(find.text('Scade il 01/01/2025'), findsOneWidget);
    expect(find.text('Ogni 15.000 km o 1 anno'), findsOneWidget);
    expect(
      tester.widget<ReminderStatusChip>(find.byType(ReminderStatusChip)).status,
      ReminderStatus.overdue,
    );
  });

  testWidgets('English, and the summary card shows the same rows', (
    tester,
  ) async {
    final reminder = _reminder(
      every: 15000,
      interval: const ReminderInterval(value: 1, unit: IntervalUnit.years),
    );
    await pumpCard(
      tester,
      reminder,
      ReminderProgress(km: _km(3000), time: _yearFrom(DateTime.utc(2024))),
      locale: const Locale('en'),
      summary: true,
    );

    expect(find.byType(ReminderProgressBar), findsNWidgets(2));
    expect(find.text('Due on 01/01/2025'), findsOneWidget);
    expect(find.text('Overdue by 2 months'), findsOneWidget);
    expect(find.text('Every 15,000 km or 1 year'), findsOneWidget);
  });

  testWidgets('both thresholds at 2x text on a phone do not overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpCard(
      tester,
      _reminder(
        every: 15000,
        interval: const ReminderInterval(value: 1, unit: IntervalUnit.years),
      ),
      ReminderProgress(km: _km(14000), time: _yearFrom(DateTime.utc(2024))),
    );
    expect(tester.takeException(), isNull);
  });
}
