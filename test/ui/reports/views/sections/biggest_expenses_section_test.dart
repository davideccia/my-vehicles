import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/ui/reports/views/sections/biggest_expenses_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_figures.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_row.dart';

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

final _refuel = RefuelExpense(
  vehicle: _panda,
  refuel: VehicleRefuel(
    id: 'r1',
    vehicleId: 'v1',
    date: DateTime.utc(2026, 3, 15),
    unitPrice: 1.859,
    liters: 40,
    totalPrice: 1074.36,
    place: 'Q8 Roma',
  ),
);

final _cheapRefuel = RefuelExpense(
  vehicle: _panda,
  refuel: VehicleRefuel(
    id: 'r2',
    vehicleId: 'v1',
    date: DateTime.utc(2026, 4, 2),
    unitPrice: 1.999,
    liters: 10,
    totalPrice: 19.99,
  ),
);

final _service = ServiceExpense(
  vehicle: _panda,
  type: const VehicleServiceType(id: 't1', icon: 'oil', label: 'Tagliando'),
  service: VehicleService(
    id: 's1',
    vehicleId: 'v1',
    vehicleServiceTypeId: 't1',
    date: DateTime.utc(2026, 5, 20),
    amount: 420,
  ),
);

Future<void> _pump(
  WidgetTester tester,
  ReportSection<BiggestExpenses> section, {
  bool wide = false,
  Locale locale = const Locale('it'),
}) => pumpInApp(
  tester,
  SingleChildScrollView(
    child: BiggestExpensesSection(expenses: section, wide: wide),
  ),
  locale: locale,
);

void main() {
  testWidgets('three rows with value, date, vehicle, place / type', (
    tester,
  ) async {
    await _pump(
      tester,
      SectionReady(
        BiggestExpenses(
          topRefuelByTotal: _refuel,
          topRefuelByUnitPrice: _cheapRefuel,
          topService: _service,
        ),
      ),
    );
    expect(find.text('Spese più alte'), findsOneWidget);
    expect(find.byType(ReportRow), findsNWidgets(3));
    expect(find.text('Rifornimento più caro'), findsOneWidget);
    expect(find.text('€1.074,36'), findsOneWidget);
    expect(find.text('15/03/2026 · Fiat Panda · Q8 Roma'), findsOneWidget);
    expect(find.text('Prezzo al litro più alto'), findsOneWidget);
    expect(find.text('€1,999/L'), findsOneWidget);
    expect(find.text('02/04/2026 · Fiat Panda'), findsOneWidget);
    expect(find.text('Manutenzione più cara'), findsOneWidget);
    expect(find.text('€420,00'), findsOneWidget);
    expect(find.text('Tagliando · 20/05/2026 · Fiat Panda'), findsOneWidget);
  });

  testWidgets('a missing record shows "–" and the no-record line', (
    tester,
  ) async {
    await _pump(
      tester,
      SectionReady(
        BiggestExpenses(
          topRefuelByTotal: _refuel,
          topRefuelByUnitPrice: _refuel,
          topService: null,
        ),
      ),
    );
    expect(find.text('–'), findsOneWidget);
    expect(find.text('Nessun record nel periodo'), findsOneWidget);
  });

  testWidgets('wide: three tiles in a row', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pump(
      tester,
      SectionReady(
        BiggestExpenses(
          topRefuelByTotal: _refuel,
          topRefuelByUnitPrice: _cheapRefuel,
          topService: null,
        ),
      ),
      wide: true,
    );
    expect(find.byType(StatTile), findsNWidgets(3));
    expect(find.byType(ReportRow), findsNothing);
    final y = [
      for (final label in [
        'Rifornimento più caro',
        'Prezzo al litro più alto',
        'Manutenzione più cara',
      ])
        tester.getTopLeft(find.text(label)).dy,
    ];
    expect(y.toSet(), hasLength(1));
    expect(find.text('Nessun record nel periodo'), findsOneWidget);
  });

  testWidgets('Empty: the no-spending line', (tester) async {
    await _pump(tester, const SectionEmpty());
    expect(find.text('Nessuna spesa nel periodo'), findsOneWidget);
  });

  testWidgets('English formats', (tester) async {
    await _pump(
      tester,
      SectionReady(
        BiggestExpenses(
          topRefuelByTotal: _refuel,
          topRefuelByUnitPrice: _cheapRefuel,
          topService: _service,
        ),
      ),
      locale: const Locale('en'),
    );
    expect(find.text('Most expensive refuel'), findsOneWidget);
    expect(find.text('€1,074.36'), findsOneWidget);
    expect(find.text('€1.999/L'), findsOneWidget);
    expect(find.text('€420.00'), findsOneWidget);
    expect(find.text('15/03/2026 · Fiat Panda · Q8 Roma'), findsOneWidget);
  });
}
