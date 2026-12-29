import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/ui/reports/views/sections/spend_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/meter_bars.dart';

import '../../../core/widgets/widget_test_app.dart';

const _panda = Vehicle(
  id: 'v1',
  plateNumber: 'AA111AA',
  brand: 'Fiat',
  model: 'Panda',
  year: 2018,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
);

const _golf = Vehicle(
  id: 'v2',
  plateNumber: 'BB222BB',
  brand: 'VW',
  model: 'Golf',
  year: 2020,
  fuelType: FuelType.diesel,
  fuelUnit: FuelUnit.liters,
  color: '#2196F3',
);

Future<void> _pump(
  WidgetTester tester,
  SpendReport spend, {
  Locale locale = const Locale('it'),
}) => pumpInApp(
  tester,
  SingleChildScrollView(child: SpendSection(spend: spend)),
  locale: locale,
);

void main() {
  testWidgets('single vehicle: hero total, bar, legend rows with shares', (
    tester,
  ) async {
    await _pump(
      tester,
      const SpendReport(
        fuel: 1234.5,
        services: 100,
        refuelCount: 3,
        serviceCount: 1,
        rows: [],
      ),
    );
    expect(find.text('Spesa'), findsOneWidget);
    expect(find.text('Totale nel periodo'), findsOneWidget);
    expect(find.text('€1.334,50'), findsOneWidget);
    expect(find.byType(SegmentedBar), findsOneWidget);
    expect(find.text('Carburante'), findsOneWidget);
    expect(find.text('3 rifornimenti'), findsOneWidget);
    expect(find.text('€1.234,50'), findsOneWidget);
    expect(find.text('93%'), findsOneWidget);
    expect(find.text('Manutenzioni'), findsOneWidget);
    expect(find.text('1 manutenzione'), findsOneWidget);
    expect(find.text('€100,00'), findsOneWidget);
    expect(find.text('7%'), findsOneWidget);
    expect(find.text('Per veicolo'), findsNothing);
    expect(
      find.bySemanticsLabel(
        'Carburante €1.234,50 (93%), manutenzioni €100,00 (7%)',
      ),
      findsOneWidget,
    );
  });

  testWidgets('fleet: per-vehicle meter rows on a shared scale', (
    tester,
  ) async {
    await _pump(
      tester,
      const SpendReport(
        fuel: 900,
        services: 300,
        refuelCount: 10,
        serviceCount: 2,
        rows: [
          VehicleSpend(
            vehicle: _golf,
            fuel: 600,
            services: 300,
            refuelCount: 6,
            serviceCount: 2,
          ),
          VehicleSpend(
            vehicle: _panda,
            fuel: 300,
            services: 0,
            refuelCount: 4,
            serviceCount: 0,
          ),
        ],
      ),
    );
    expect(find.text('Per veicolo'), findsOneWidget);
    final rows = tester.widgetList<MeterRow>(find.byType(MeterRow)).toList();
    expect(rows.map((r) => r.label), ['VW Golf', 'Fiat Panda']);
    expect(rows.map((r) => r.scaleMax), [900, 900]);
    expect(find.text('€900,00'), findsNWidgets(2)); // fuel row + Golf total
    expect(
      find.text('Carburante €600,00 · Manutenzioni €300,00'),
      findsOneWidget,
    );
    expect(
      find.text('Carburante €300,00 · Manutenzioni €0,00'),
      findsOneWidget,
    );
    expect(
      rows.first.semanticsLabel,
      'VW Golf: €900,00, 75% del totale; carburante €600,00, '
      'manutenzioni €300,00',
    );
  });

  testWidgets('no records: €0,00, zero counts, shares "–", no bar', (
    tester,
  ) async {
    await _pump(
      tester,
      const SpendReport(
        fuel: 0,
        services: 0,
        refuelCount: 0,
        serviceCount: 0,
        rows: [],
      ),
    );
    expect(find.text('€0,00'), findsNWidgets(3));
    expect(find.text('0 rifornimenti'), findsOneWidget);
    expect(find.text('0 manutenzioni'), findsOneWidget);
    expect(find.text('–'), findsNWidgets(2));
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Non disponibile',
      ),
      findsNWidgets(2),
    );
    expect(find.byType(SegmentedBar), findsNothing);
  });

  testWidgets('English formats', (tester) async {
    await _pump(
      tester,
      const SpendReport(
        fuel: 1234.5,
        services: 100,
        refuelCount: 1,
        serviceCount: 1,
        rows: [],
      ),
      locale: const Locale('en'),
    );
    expect(find.text('Total in period'), findsOneWidget);
    expect(find.text('€1,334.50'), findsOneWidget);
    expect(find.text('€1,234.50'), findsOneWidget);
    expect(find.text('1 refuel'), findsOneWidget);
    expect(find.text('1 service'), findsOneWidget);
  });
}
