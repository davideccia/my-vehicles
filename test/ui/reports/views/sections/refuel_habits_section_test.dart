import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/ui/reports/views/sections/refuel_habits_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_figures.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_row.dart';

import '../../../core/widgets/widget_test_app.dart';
import '../../report_fixtures.dart';

const _pandaHabits = VehicleRefuelHabits(
  vehicle: panda,
  count: 4,
  liters: 154,
  totalPrice: 2700,
  avgDaysBetween: SectionReady(14.2),
);

RefuelHabitsReport _report(List<VehicleRefuelHabits> rows) =>
    RefuelHabitsReport(
      rows: rows,
      count: rows.fold(0, (s, r) => s + r.count),
      totalPrice: rows.fold(0, (s, r) => s + r.totalPrice),
      litersByUnit: {FuelUnit.liters: rows.fold(0, (s, r) => s + r.liters)},
    );

void main() {
  testWidgets('single vehicle: four tiles', (tester) async {
    await pumpInApp(
      tester,
      RefuelHabitsSection(
        section: SectionReady(_report([_pandaHabits])),
        allVehicles: false,
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(StatTile), findsNWidgets(4));
    expect(find.text('4'), findsOneWidget);
    expect(find.text('14,2 giorni'), findsOneWidget);
    expect(find.text('154,00 L'), findsOneWidget);
    expect(find.text('38,50 L'), findsOneWidget);
    expect(find.text('€675,00'), findsOneWidget);
    expect(find.text('Intervallo medio'), findsOneWidget);
  });

  testWidgets('single vehicle in English', (tester) async {
    await pumpInApp(
      tester,
      RefuelHabitsSection(
        section: SectionReady(_report([_pandaHabits])),
        allVehicles: false,
      ),
      locale: const Locale('en'),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('14.2 days'), findsOneWidget);
    expect(find.text('154.00 L'), findsOneWidget);
    expect(find.text('€675.00'), findsOneWidget);
  });

  testWidgets('one refuel: interval is a dash with its reason', (tester) async {
    const one = VehicleRefuelHabits(
      vehicle: panda,
      count: 1,
      liters: 40,
      totalPrice: 70,
      avgDaysBetween: SectionInsufficient(InsufficientReason.oneRefuel),
    );
    await pumpInApp(
      tester,
      RefuelHabitsSection(
        section: SectionReady(_report([one])),
        allVehicles: false,
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('–'), findsOneWidget);
    expect(find.text('Serve più di un rifornimento'), findsOneWidget);
  });

  testWidgets('fleet: tiles, total quantity and rows per vehicle', (
    tester,
  ) async {
    const golfHabits = VehicleRefuelHabits(
      vehicle: golf,
      count: 1,
      liters: 46,
      totalPrice: 80,
      avgDaysBetween: SectionInsufficient(InsufficientReason.oneRefuel),
    );
    await pumpInApp(
      tester,
      RefuelHabitsSection(
        section: SectionReady(_report([_pandaHabits, golfHabits])),
        allVehicles: true,
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(StatTile), findsNWidgets(2));
    expect(find.text('Spesa media'), findsOneWidget);
    expect(find.text('€556,00'), findsOneWidget);
    expect(find.text('200,00 L in totale'), findsOneWidget);
    expect(find.text('Per veicolo'), findsOneWidget);
    expect(find.byType(ReportRow), findsNWidgets(2));
    expect(find.text('Ogni 14,2 giorni · 38,50 L'), findsOneWidget);
    expect(find.text('Serve più di un rifornimento · 46,00 L'), findsOneWidget);
    expect(find.text('€675,00'), findsOneWidget);
  });

  testWidgets('Empty shows the no-refuels line', (tester) async {
    await pumpInApp(
      tester,
      const RefuelHabitsSection(section: SectionEmpty(), allVehicles: true),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(ReportEmptyLine), findsOneWidget);
    expect(find.text('Nessun rifornimento nel periodo'), findsOneWidget);
  });
}
