import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/odometer_reading.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/km_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/insufficient_value.dart';
import 'package:my_vehicles/ui/reports/views/widgets/meter_bars.dart';

import '../../../core/widgets/widget_test_app.dart';
import '../../report_fixtures.dart';

OdometerReading _reading(int date, int odometer) => OdometerReading(
  date: date,
  odometer: odometer,
  source: OdometerReadingSource.refuel,
  sourceId: '$date',
);

final _pandaKm = KmDriven(
  start: _reading(day(2025, 12, 17), 74909),
  end: _reading(day(2026, 12, 23), 86146),
  km: 11237,
  kmPerMonth: 922.4,
);

KmReport _single(ReportSection<KmDriven> km) => KmReport(
  rows: [VehicleKmRow(vehicle: panda, km: km)],
  fleetKm: km.dataOrNull?.km ?? 0,
  fleetKmPerMonth: km.dataOrNull?.kmPerMonth,
);

void main() {
  testWidgets('single vehicle: km, km per month and the readings range', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      KmSection(
        section: SectionReady(_single(SectionReady(_pandaKm))),
        allVehicles: false,
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('Km percorsi'), findsOneWidget);
    expect(find.text('11.237 km'), findsOneWidget);
    expect(find.text('922 km/mese'), findsOneWidget);
    expect(
      find.text('Da 74.909 km (17/12/2025) a 86.146 km (23/12/2026)'),
      findsOneWidget,
    );
    expect(find.byType(MeterRow), findsNothing);
  });

  testWidgets('single vehicle in English', (tester) async {
    await pumpInApp(
      tester,
      KmSection(
        section: SectionReady(_single(SectionReady(_pandaKm))),
        allVehicles: false,
      ),
      locale: const Locale('en'),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('11,237 km'), findsOneWidget);
    expect(find.text('922 km/month'), findsOneWidget);
    expect(
      find.text('From 74,909 km (17/12/2025) to 86,146 km (23/12/2026)'),
      findsOneWidget,
    );
  });

  testWidgets('Insufficient shows the dash and the reason', (tester) async {
    await pumpInApp(
      tester,
      const KmSection(
        section: SectionInsufficient(InsufficientReason.singleReading),
        allVehicles: false,
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('–'), findsOneWidget);
    expect(
      find.text('Una sola lettura del contachilometri: ne servono due'),
      findsOneWidget,
    );
  });

  testWidgets('fleet: total, one meter row per vehicle, reason in the row', (
    tester,
  ) async {
    final report = KmReport(
      rows: [
        VehicleKmRow(vehicle: panda, km: SectionReady(_pandaKm)),
        const VehicleKmRow(
          vehicle: golf,
          km: SectionInsufficient(InsufficientReason.noReadingInPeriod),
        ),
      ],
      fleetKm: 11237,
      fleetKmPerMonth: 922.4,
    );
    await pumpInApp(
      tester,
      KmSection(section: SectionReady(report), allVehicles: true),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('Per veicolo'), findsOneWidget);
    expect(find.byType(MeterRow), findsNWidgets(2));
    expect(find.text('Fiat Panda'), findsOneWidget);
    expect(find.text('Volkswagen Golf'), findsOneWidget);
    // The total and the Panda row.
    expect(find.text('11.237 km'), findsNWidgets(2));
    expect(find.text('–'), findsOneWidget);
    expect(
      find.text('Nessuna lettura del contachilometri nel periodo'),
      findsOneWidget,
    );
    expect(find.textContaining('Da 74.909'), findsNothing);
  });

  testWidgets('fleet without any defined km: "–" total, rows with reasons', (
    tester,
  ) async {
    const report = KmReport(
      rows: [
        VehicleKmRow(
          vehicle: panda,
          km: SectionInsufficient(InsufficientReason.singleReading),
        ),
        VehicleKmRow(
          vehicle: golf,
          km: SectionInsufficient(InsufficientReason.noReadingInPeriod),
        ),
      ],
      fleetKm: null,
      fleetKmPerMonth: null,
    );
    await pumpInApp(
      tester,
      const KmSection(section: SectionReady(report), allVehicles: true),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(InsufficientFigure), findsOneWidget);
    expect(find.byType(MeterRow), findsNWidgets(2));
    expect(find.text('Fiat Panda'), findsOneWidget);
    expect(
      find.text('Una sola lettura del contachilometri: ne servono due'),
      findsOneWidget,
    );
    expect(
      find.text('Nessuna lettura del contachilometri nel periodo'),
      findsOneWidget,
    );
    expect(find.textContaining('km/mese'), findsNothing);
  });
}
