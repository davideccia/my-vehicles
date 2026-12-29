import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/ui/reports/views/sections/cost_per_km_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/insufficient_value.dart';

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
);

const _value = CostPerKm(km: 11237, fuel: 1123.7, services: 224.74);

Future<void> _pump(
  WidgetTester tester,
  ReportSection<CostPerKmReport> section, {
  required bool allVehicles,
  Locale locale = const Locale('it'),
}) => pumpInApp(
  tester,
  SingleChildScrollView(
    child: CostPerKmSection(costPerKm: section, allVehicles: allVehicles),
  ),
  locale: locale,
);

void main() {
  testWidgets('single vehicle: two tiles and the basis line', (tester) async {
    await _pump(
      tester,
      const SectionReady(
        CostPerKmReport(
          fleet: _value,
          rows: [
            VehicleCostPerKmRow(vehicle: _panda, value: SectionReady(_value)),
          ],
          excludedVehicleCount: 0,
        ),
      ),
      allVehicles: false,
    );
    expect(find.text('Costo per km'), findsOneWidget);
    expect(find.text('Solo carburante'), findsOneWidget);
    expect(find.text('€0,100/km'), findsOneWidget);
    expect(find.text('Carburante + manutenzioni'), findsOneWidget);
    expect(find.text('€0,120/km'), findsOneWidget);
    expect(find.text('Su 11.237 km percorsi nel periodo'), findsOneWidget);
    expect(find.text('Per veicolo'), findsNothing);
  });

  testWidgets('fleet: footnote and rows, undefined row shows its reason', (
    tester,
  ) async {
    await _pump(
      tester,
      const SectionReady(
        CostPerKmReport(
          fleet: _value,
          rows: [
            VehicleCostPerKmRow(vehicle: _golf, value: SectionReady(_value)),
            VehicleCostPerKmRow(
              vehicle: _panda,
              value: SectionInsufficient(InsufficientReason.noReadingInPeriod),
            ),
          ],
          excludedVehicleCount: 1,
        ),
      ),
      allVehicles: true,
    );
    expect(
      find.text('1 veicolo escluso: km non disponibili nel periodo'),
      findsOneWidget,
    );
    expect(find.text('Per veicolo'), findsOneWidget);
    expect(find.text('VW Golf'), findsOneWidget);
    expect(find.text('Solo carburante €0,100/km'), findsOneWidget);
    expect(find.text('€0,120/km'), findsNWidgets(2)); // tile + Golf row
    expect(find.text('Fiat Panda'), findsOneWidget);
    expect(
      find.text('Nessuna lettura del contachilometri nel periodo'),
      findsOneWidget,
    );
    expect(find.text('–'), findsOneWidget);
    expect(find.textContaining('percorsi nel periodo'), findsNothing);
    final golf = tester.getTopLeft(find.text('VW Golf')).dy;
    final panda = tester.getTopLeft(find.text('Fiat Panda')).dy;
    expect(golf, lessThan(panda));
  });

  testWidgets('Insufficient: "–" in both tiles and the reason', (tester) async {
    await _pump(
      tester,
      const SectionInsufficient(InsufficientReason.zeroKm),
      allVehicles: false,
    );
    expect(find.byType(InsufficientFigure), findsNWidgets(2));
    expect(find.text('Nessun km percorso nel periodo'), findsOneWidget);
  });

  testWidgets('English formats', (tester) async {
    await _pump(
      tester,
      const SectionReady(
        CostPerKmReport(
          fleet: _value,
          rows: [
            VehicleCostPerKmRow(vehicle: _panda, value: SectionReady(_value)),
          ],
          excludedVehicleCount: 0,
        ),
      ),
      allVehicles: false,
      locale: const Locale('en'),
    );
    expect(find.text('Fuel only'), findsOneWidget);
    expect(find.text('€0.100/km'), findsOneWidget);
    expect(find.text('Over 11,237 km driven in the period'), findsOneWidget);
  });

  testWidgets('fleet without usable km: "–" tiles, rows with reasons', (
    tester,
  ) async {
    await _pump(
      tester,
      const SectionReady(
        CostPerKmReport(
          fleet: null,
          rows: [
            VehicleCostPerKmRow(
              vehicle: _golf,
              value: SectionInsufficient(InsufficientReason.zeroKm),
            ),
            VehicleCostPerKmRow(
              vehicle: _panda,
              value: SectionInsufficient(InsufficientReason.noReadingInPeriod),
            ),
          ],
          excludedVehicleCount: 2,
        ),
      ),
      allVehicles: true,
    );
    expect(find.byType(InsufficientFigure), findsNWidgets(2));
    expect(find.text('Per veicolo'), findsOneWidget);
    expect(find.text('VW Golf'), findsOneWidget);
    expect(find.text('Nessun km percorso nel periodo'), findsOneWidget);
    expect(
      find.text('Nessuna lettura del contachilometri nel periodo'),
      findsOneWidget,
    );
    expect(find.textContaining('esclusi'), findsOneWidget);
  });
}
