import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/ui/core/widgets/color_dot.dart';
import 'package:my_vehicles/ui/core/widgets/vehicle_filter_chips.dart';

import 'widget_test_app.dart';

Vehicle _vehicle(String id, String brand, String model, String plate) =>
    Vehicle(
      id: id,
      plateNumber: plate,
      brand: brand,
      model: model,
      year: 2020,
      fuelType: FuelType.petrol,
      fuelUnit: FuelUnit.liters,
      color: '#FF0000',
    );

void main() {
  final vehicles = [
    _vehicle('v1', 'Fiat', 'Panda', 'AA000AA'),
    _vehicle('v2', 'Fiat', 'Panda', 'BB111BB'),
    _vehicle('v3', 'Alfa Romeo', 'Giulia', 'CC222CC'),
  ];

  Future<List<String?>> pumpChips(
    WidgetTester tester, {
    String? selected,
  }) async {
    final picks = <String?>[];
    await pumpInApp(
      tester,
      VehicleFilterChips(
        vehicles: vehicles,
        selectedVehicleId: selected,
        onSelected: picks.add,
      ),
    );
    return picks;
  }

  bool isSelected(WidgetTester tester, String label) => tester
      .widget<FilterChip>(find.widgetWithText(FilterChip, label))
      .selected;

  testWidgets('"Tutti i veicoli" first, plates only for shared models', (
    tester,
  ) async {
    await pumpChips(tester);

    final labels = tester
        .widgetList<FilterChip>(find.byType(FilterChip))
        .map((c) => (c.label as Text).data)
        .toList();
    expect(labels, [
      'Tutti i veicoli',
      'Fiat Panda (AA000AA)',
      'Fiat Panda (BB111BB)',
      'Alfa Romeo Giulia',
    ]);
    expect(find.byType(ColorDot), findsNWidgets(3));
  });

  testWidgets('null selects "Tutti i veicoli"', (tester) async {
    await pumpChips(tester);
    expect(isSelected(tester, 'Tutti i veicoli'), isTrue);
    expect(isSelected(tester, 'Alfa Romeo Giulia'), isFalse);
  });

  testWidgets('an id selects its vehicle only', (tester) async {
    await pumpChips(tester, selected: 'v3');
    expect(isSelected(tester, 'Tutti i veicoli'), isFalse);
    expect(isSelected(tester, 'Alfa Romeo Giulia'), isTrue);
  });

  testWidgets('tapping reports the id, or null for all', (tester) async {
    final picks = await pumpChips(tester, selected: 'v1');

    await tester.tap(find.text('Alfa Romeo Giulia'));
    await tester.tap(find.text('Tutti i veicoli'));
    expect(picks, ['v3', null]);
  });

  testWidgets('scrolls on compact, wraps from 600dp', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpChips(tester);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.byType(Wrap), findsNothing);

    tester.view.physicalSize = const Size(800, 800);
    await pumpChips(tester);
    expect(find.byType(Wrap), findsOneWidget);
  });

  testWidgets('compact: the selected chip is scrolled into view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final many = [
      for (var i = 0; i < 8; i++) _vehicle('m$i', 'Brand$i', 'Model$i', 'P$i'),
    ];
    Future<void> pumpSelected(String? id) => pumpInApp(
      tester,
      VehicleFilterChips(
        vehicles: many,
        selectedVehicleId: id,
        onSelected: (_) {},
      ),
    );

    await pumpSelected(null);
    await tester.pumpAndSettle();
    final scrollable = find.byType(Scrollable);
    double offset() =>
        tester.state<ScrollableState>(scrollable).position.pixels;
    expect(offset(), 0);

    await pumpSelected('m7');
    await tester.pumpAndSettle();
    expect(offset(), greaterThan(0));
    final chip = tester.getRect(
      find.widgetWithText(FilterChip, 'Brand7 Model7'),
    );
    expect(chip.left, greaterThanOrEqualTo(0));
    expect(chip.right, lessThanOrEqualTo(360));
  });
}
