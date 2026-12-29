import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/ui/core/widgets/color_dot.dart';
import 'package:my_vehicles/ui/reports/views/sections/last_service_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_row.dart';

import '../../../core/widgets/widget_test_app.dart';
import 'maintenance_fixtures.dart';

final _rows = [
  LastServiceRow(
    vehicle: panda,
    service: service(
      id: 's1',
      vehicle: panda,
      type: oilChange,
      date: DateTime.utc(2026, 11, 17),
      odometer: 85064,
    ),
    type: oilChange,
    daysSince: 41,
    kmSince: 1082,
  ),
  LastServiceRow(
    vehicle: panda,
    service: service(
      id: 's2',
      vehicle: panda,
      type: tyres,
      date: DateTime.utc(2026, 3, 2),
    ),
    type: null,
    daysSince: 1,
    kmSince: null,
  ),
  LastServiceRow(
    vehicle: golf,
    service: service(
      id: 's3',
      vehicle: golf,
      type: tyres,
      date: DateTime.utc(2025, 12, 1),
      odometer: 40000,
    ),
    type: tyres,
    daysSince: 0,
    kmSince: 0,
  ),
];

void main() {
  Future<void> pump(
    WidgetTester tester,
    ReportSection<List<LastServiceRow>> section, {
    required bool allVehicles,
  }) => pumpInApp(
    tester,
    SingleChildScrollView(
      child: LastServiceSection(section: section, allVehicles: allVehicles),
    ),
  );

  testWidgets('single vehicle: type, date · km, days and km ago', (
    tester,
  ) async {
    await pump(tester, SectionReady(_rows.sublist(0, 2)), allVehicles: false);

    expect(find.text('Ultima manutenzione per tipo'), findsOneWidget);
    expect(find.text('Cambio olio'), findsOneWidget);
    expect(find.text('17/11/2026 · 85.064 km'), findsOneWidget);
    expect(find.text('41 giorni fa'), findsOneWidget);
    expect(find.text('1.082 km fa'), findsOneWidget);
    // Unknown type, no odometer: date only, no km-ago line.
    expect(find.text('Tipo sconosciuto'), findsOneWidget);
    expect(find.text('02/03/2026'), findsOneWidget);
    expect(find.text('1 giorno fa'), findsOneWidget);
    expect(find.byType(ReportRow), findsNWidgets(2));
    expect(find.byType(ColorDot), findsNothing);
  });

  testWidgets('all vehicles: rows grouped under vehicle headings', (
    tester,
  ) async {
    await pump(tester, SectionReady(_rows), allVehicles: true);

    expect(find.byType(ColorDot), findsNWidgets(2));
    final panda = tester.getTopLeft(find.text('Fiat Panda')).dy;
    final golf = tester.getTopLeft(find.text('Volkswagen Golf')).dy;
    final oil = tester.getTopLeft(find.text('Cambio olio')).dy;
    final golfTyres = tester.getTopLeft(find.text('Gomme')).dy;
    expect(panda < oil && oil < golf && golf < golfTyres, isTrue);
    expect(find.text('oggi'), findsOneWidget);
    expect(find.text('0 km fa'), findsOneWidget);
  });

  testWidgets('Empty shows the no-services-recorded line', (tester) async {
    await pump(tester, const SectionEmpty(), allVehicles: true);
    expect(find.text('Nessuna manutenzione registrata'), findsOneWidget);
    await pump(tester, const SectionEmpty(), allVehicles: false);
    expect(find.text('Nessuna manutenzione registrata'), findsOneWidget);
  });
}
