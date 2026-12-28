import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/ui/core/service_icons.dart';
import 'package:my_vehicles/ui/core/widgets/color_dot.dart';
import 'package:my_vehicles/ui/core/widgets/record_dropdowns.dart';

import 'widget_test_app.dart';

const _vehicle = Vehicle(
  id: 'v1',
  plateNumber: 'AA000AA',
  brand: 'Fiat',
  model: '500',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
  color: '#FF0000',
);

void main() {
  testWidgets('VehicleDropdown shows the plate label and a 12dp colour dot', (
    tester,
  ) async {
    String? chosen;
    await pumpInApp(
      tester,
      VehicleDropdown(
        vehicles: const [_vehicle],
        selectedId: 'v1',
        onSelected: (id) => chosen = id,
      ),
    );
    expect(find.text('Veicolo'), findsOneWidget);
    expect(find.text('Fiat 500 (AA000AA)'), findsOneWidget);
    final dot = tester.widget<ColorDot>(find.byType(ColorDot));
    expect(dot.color, const Color(0xFFFF0000));
    expect(dot.size, ColorDot.defaultSize);

    await tester.tap(find.text('Fiat 500 (AA000AA)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fiat 500 (AA000AA)').last);
    await tester.pumpAndSettle();
    expect(chosen, 'v1');
  });

  testWidgets('ServiceTypeDropdown leads with the icon and shows errors', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      ServiceTypeDropdown(
        serviceTypes: const [
          VehicleServiceType(id: 'st1', icon: 'tire_repair', label: 'Gomme'),
        ],
        selectedId: 'st1',
        errorText: 'Campo obbligatorio',
        onSelected: (_) {},
      ),
    );
    expect(find.text('Tipologia'), findsOneWidget);
    expect(find.byIcon(serviceIconForKey('tire_repair')), findsOneWidget);
    expect(find.text('Campo obbligatorio'), findsOneWidget);
  });
}
