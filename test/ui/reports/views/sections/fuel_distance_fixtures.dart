import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';

/// Fixtures shared by the "Carburante e km" section tests.

Vehicle vehicle(
  String id,
  String brand,
  String model, {
  FuelType fuelType = FuelType.petrol,
  String color = '#FF0000',
}) => Vehicle(
  id: id,
  plateNumber: 'AB${id}CD',
  brand: brand,
  model: model,
  year: 2020,
  fuelType: fuelType,
  fuelUnit: FuelUnit.liters,
  color: color,
);

final panda = vehicle('1', 'Fiat', 'Panda');
final golf = vehicle('2', 'Volkswagen', 'Golf', fuelType: FuelType.diesel);

int day(int year, int month, int d) => toEpochDay(DateTime.utc(year, month, d));

/// Monthly buckets from January 2026, [count] months.
BucketPlan monthlyPlan(int count) => BucketPlan(
  granularity: BucketGranularity.month,
  buckets: [
    for (var m = 1; m <= count; m++)
      ReportBucket(
        year: 2026,
        month: m,
        from: day(2026, m, 1),
        to: day(2026, m + 1, 1) - 1,
      ),
  ],
);

/// Pumps [child] in a scrollable light-themed app in [locale].
Future<void> pumpSection(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('it'),
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appSupportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Whether [above] is laid out above [below].
void expectAbove(WidgetTester tester, Finder above, Finder below) {
  expect(tester.getTopLeft(above).dy, lessThan(tester.getTopLeft(below).dy));
}
