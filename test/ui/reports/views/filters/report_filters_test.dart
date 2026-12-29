import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_period.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/vehicle_filter_chips.dart';
import 'package:my_vehicles/ui/reports/views/filters/period_button.dart';
import 'package:my_vehicles/ui/reports/views/filters/report_filters.dart';

final _today = toEpochDay(DateTime.utc(2026, 12, 28));

Vehicle _vehicle(String id, String brand, String model) => Vehicle(
  id: id,
  plateNumber: id.toUpperCase(),
  brand: brand,
  model: model,
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
);

void main() {
  final vehicles = [
    _vehicle('v1', 'Fiat', 'Panda'),
    _vehicle('v2', 'Volkswagen', 'Golf'),
  ];

  Future<List<String?>> pump(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final picks = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('it'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: ReportFilters(
              period: ReportPeriod.last12Months,
              bounds: ReportPeriod.last12Months.resolve(_today),
              today: _today,
              onPeriodChanged: (_) {},
              vehicles: vehicles,
              selectedVehicleId: 'v2',
              onVehicleChanged: picks.add,
            ),
          ),
        ),
      ),
    );
    return picks;
  }

  testWidgets('below 840dp: period button above the chips, full width', (
    tester,
  ) async {
    await pump(tester, 400);
    final button = tester.getRect(find.byType(PeriodButton));
    final chips = tester.getRect(find.byType(VehicleFilterChips));
    expect(button.bottom, lessThanOrEqualTo(chips.top));
    expect(button.width, 400 - 32);
  });

  testWidgets('from 840dp: one row, period at least 300dp, then chips', (
    tester,
  ) async {
    await pump(tester, 1000);
    final button = tester.getRect(find.byType(PeriodButton));
    final chips = tester.getRect(find.byType(VehicleFilterChips));
    expect(button.width, greaterThanOrEqualTo(300));
    expect(button.width, lessThanOrEqualTo(420));
    expect(chips.left, greaterThan(button.right));
    expect(chips.top, lessThan(button.bottom));
    expect(find.byType(Wrap), findsOneWidget);
  });

  testWidgets('chips: single selection, taps report the vehicle id', (
    tester,
  ) async {
    final picks = await pump(tester, 400);
    await tester.pumpAndSettle();
    bool selected(String label) => tester
        .widget<FilterChip>(find.widgetWithText(FilterChip, label))
        .selected;
    expect(selected('Volkswagen Golf'), isTrue);
    expect(selected('Tutti i veicoli'), isFalse);
    expect(selected('Fiat Panda'), isFalse);

    for (final label in ['Fiat Panda', 'Tutti i veicoli']) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
    }
    expect(picks, ['v1', null]);
  });
}
