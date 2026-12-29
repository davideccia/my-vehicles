import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/ui/core/themes/chart_colors.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_table.dart';
import 'package:my_vehicles/ui/reports/views/charts/trend_line_chart.dart';
import 'package:my_vehicles/ui/reports/views/sections/fuel_price_section.dart';

import '../../../core/widgets/widget_test_app.dart';
import '../../report_fixtures.dart';

FuelPriceGroup _group(FuelType type, {List<double?>? trend}) => FuelPriceGroup(
  fuelType: type,
  fuelUnit: FuelUnit.liters,
  totalPrice: 1724,
  liters: 1000,
  minUnitPrice: 1.64,
  maxUnitPrice: 1.808,
  refuelCount: 26,
  trend: trend ?? const [1.7, null, 1.75],
);

void main() {
  testWidgets('one row per fuel group and a line per group', (tester) async {
    await pumpInApp(
      tester,
      FuelPriceSection(
        section: SectionReady([
          _group(FuelType.petrol),
          _group(FuelType.diesel),
        ]),
        buckets: monthlyPlan(3),
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('Prezzo del carburante'), findsOneWidget);
    // Rows and legend.
    expect(find.text('Benzina'), findsNWidgets(2));
    expect(find.text('Diesel'), findsNWidgets(2));
    expect(find.text('Da €1,640 a €1,808 · 26 rifornimenti'), findsNWidgets(2));
    expect(find.text('€1,724/L'), findsNWidgets(2));
    final chart = tester.widget<TrendLineChart>(find.byType(TrendLineChart));
    expect(chart.series.map((s) => s.name), ['Benzina', 'Diesel']);
  });

  testWidgets('colour follows the fuel type, even when alone', (tester) async {
    await pumpInApp(
      tester,
      FuelPriceSection(
        section: SectionReady([_group(FuelType.diesel)]),
        buckets: monthlyPlan(3),
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    final colors = ChartColors.of(
      tester.element(find.byType(FuelPriceSection)),
    );
    final chart = tester.widget<TrendLineChart>(find.byType(TrendLineChart));
    expect(chart.series.single.color, colors.series2);
  });

  testWidgets('table toggle shows the prices per bucket', (tester) async {
    await pumpInApp(
      tester,
      FuelPriceSection(
        section: SectionReady([_group(FuelType.petrol)]),
        buckets: monthlyPlan(3),
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mostra tabella'));
    await tester.pumpAndSettle();

    expect(find.byType(ChartTable), findsOneWidget);
    expect(find.text('Benzina €/L'), findsOneWidget);
    expect(find.text('1,700'), findsOneWidget);
    expect(find.text('–'), findsOneWidget);
    expect(find.text('1,724'), findsOneWidget);
  });

  testWidgets('English formats', (tester) async {
    await pumpInApp(
      tester,
      FuelPriceSection(
        section: SectionReady([_group(FuelType.petrol)]),
        buckets: monthlyPlan(3),
      ),
      locale: const Locale('en'),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('Petrol'), findsNWidgets(2));
    expect(find.text('From €1.640 to €1.808 · 26 refuels'), findsOneWidget);
    expect(find.text('€1.724/L'), findsOneWidget);
  });

  testWidgets('fewer than 2 buckets: rows and the note, no chart', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      FuelPriceSection(
        section: SectionReady([
          _group(FuelType.petrol, trend: const [1.7]),
        ]),
        buckets: monthlyPlan(1),
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(TrendLineChart), findsNothing);
    expect(find.text('€1,724/L'), findsOneWidget);
    expect(
      find.text('Andamento disponibile con un periodo di almeno 2 mesi'),
      findsOneWidget,
    );
  });

  testWidgets('Empty shows the no-refuels line', (tester) async {
    await pumpInApp(
      tester,
      FuelPriceSection(section: const SectionEmpty(), buckets: monthlyPlan(3)),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('Nessun rifornimento nel periodo'), findsOneWidget);
    expect(find.byType(TrendLineChart), findsNothing);
  });
}
