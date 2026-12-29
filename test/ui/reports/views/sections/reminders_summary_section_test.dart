import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/domain/models/vehicle_service_reminder.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/themes/status_colors.dart';
import 'package:my_vehicles/ui/core/widgets/service_type_icon_tile.dart';
import 'package:my_vehicles/ui/reports/views/sections/reminders_summary_section.dart';

import '../../../core/widgets/widget_test_app.dart';
import '../../report_fixtures.dart';

ReminderWithProgress _next({
  required int current,
  required int last,
  TimeProgress? time,
}) => ReminderWithProgress(
  reminder: VehicleServiceReminder(
    id: 'r1',
    vehicleId: 'v1',
    vehicleServiceTypeId: 't1',
    every: 15000,
    interval: time == null
        ? null
        : const ReminderInterval(value: 1, unit: IntervalUnit.years),
    createdAt: DateTime.utc(2024),
  ),
  vehicle: panda,
  type: oilChange,
  progress: ReminderProgress(
    km: KmProgress.compute(
      currentOdometer: current,
      lastServiceOdometer: last,
      every: 15000,
    ),
    time: time,
  ),
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    ReportSection<RemindersSummary> section, {
    bool allVehicles = true,
  }) => pumpInApp(
    tester,
    SingleChildScrollView(
      child: RemindersSummarySection(
        section: section,
        allVehicles: allVehicles,
        onSeeReminders: () {},
      ),
    ),
  );

  testWidgets('Ready: status chips, "su N", next reminder, link', (
    tester,
  ) async {
    var taps = 0;
    await pumpInApp(
      tester,
      SingleChildScrollView(
        child: RemindersSummarySection(
          section: SectionReady(
            RemindersSummary(
              overdueCount: 2,
              dueSoonCount: 1,
              total: 5,
              next: _next(current: 13540, last: 0),
            ),
          ),
          allVehicles: true,
          onSeeReminders: () => taps++,
        ),
      ),
    );

    expect(find.text('Promemoria'), findsOneWidget);
    expect(find.text('2 scaduti'), findsOneWidget);
    expect(find.text('1 in scadenza'), findsOneWidget);
    expect(find.text('Tutti in regola'), findsNothing);
    expect(find.text('su 5'), findsOneWidget);
    expect(find.text('Prossimo'), findsOneWidget);
    expect(find.text('Cambio olio · Fiat Panda'), findsOneWidget);
    expect(find.byType(ServiceTypeIconTile), findsOneWidget);
    // 90% of the interval driven: due soon, in the warning colour.
    final remaining = tester.widget<Text>(find.text('Mancano 1.460 km'));
    final context = tester.element(find.byType(RemindersSummarySection));
    expect(remaining.style?.color, StatusColors.of(context).warning);

    await tester.tap(find.text('Vedi promemoria'));
    expect(taps, 1);
  });

  testWidgets('all OK shows "Tutti in regola" and the next in ok colour', (
    tester,
  ) async {
    await pump(
      tester,
      SectionReady(
        RemindersSummary(
          overdueCount: 0,
          dueSoonCount: 0,
          total: 1,
          next: _next(current: 1000, last: 0),
        ),
      ),
    );
    expect(find.text('Tutti in regola'), findsOneWidget);
    expect(find.byIcon(AppIcons.statusOk), findsOneWidget);
    final remaining = tester.widget<Text>(find.text('Mancano 14.000 km'));
    final context = tester.element(find.byType(RemindersSummarySection));
    expect(remaining.style?.color, StatusColors.of(context).ok);
  });

  testWidgets('the next reminder tells the threshold that makes it urgent', (
    tester,
  ) async {
    // 10% of its km, 20 days before its yearly due date.
    final time = TimeProgress(
      anchorDate: DateTime.utc(2024),
      dueDate: DateTime.utc(2025),
      today: toEpochDay(DateTime.utc(2024, 12, 12)),
    );
    await pump(
      tester,
      SectionReady(
        RemindersSummary(
          overdueCount: 0,
          dueSoonCount: 1,
          total: 1,
          next: _next(current: 1500, last: 0, time: time),
        ),
      ),
    );
    expect(find.text('Mancano 20 giorni'), findsOneWidget);
    expect(find.textContaining('km'), findsNothing);
    final context = tester.element(find.byType(RemindersSummarySection));
    expect(
      tester.widget<Text>(find.text('Mancano 20 giorni')).style?.color,
      StatusColors.of(context).warning,
    );
  });

  testWidgets('every reminder overdue: no next row', (tester) async {
    await pump(
      tester,
      const SectionReady(
        RemindersSummary(
          overdueCount: 1,
          dueSoonCount: 0,
          total: 1,
          next: null,
        ),
      ),
    );
    expect(find.text('1 scaduto'), findsOneWidget);
    expect(find.text('Prossimo'), findsNothing);
  });

  testWidgets('Empty, all vehicles and one vehicle', (tester) async {
    await pump(tester, const SectionEmpty());
    expect(find.text('Nessun promemoria'), findsOneWidget);
    expect(find.text('Vedi promemoria'), findsNothing);

    await pump(tester, const SectionEmpty(), allVehicles: false);
    expect(find.text('Nessun promemoria per questo veicolo'), findsOneWidget);
  });
}
