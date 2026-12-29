import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_table.dart';
import 'package:my_vehicles/ui/reports/views/charts/spend_columns_chart.dart';
import 'package:my_vehicles/ui/reports/views/sections/spend_trend_section.dart';

import '../../../core/widgets/widget_test_app.dart';

ReportBucket _month(int month) => ReportBucket(
  year: 2026,
  month: month,
  from: month * 31,
  to: month * 31 + 30,
);

SpendTrend _trend(List<(double, double)> values, {bool fleet = false}) =>
    SpendTrend(
      granularity: BucketGranularity.month,
      points: [
        for (final (i, (fuel, services)) in values.indexed)
          SpendTrendPoint(
            bucket: _month(i + 1),
            fuel: fuel,
            services: services,
            byVehicle: fleet
                ? {'v1': SpendAmounts(fuel: fuel, services: services)}
                : null,
          ),
      ],
    );

Future<void> _pump(
  WidgetTester tester,
  ReportSection<SpendTrend> trend, {
  Locale locale = const Locale('it'),
}) => pumpInApp(
  tester,
  SingleChildScrollView(child: SpendTrendSection(trend: trend)),
  locale: locale,
);

void main() {
  testWidgets('single vehicle: caption, legend, chart; table toggle', (
    tester,
  ) async {
    await _pump(
      tester,
      SectionReady(_trend([(93.05, 119.9), (1200, 0), (0, 0)])),
    );
    expect(find.text('Andamento della spesa'), findsOneWidget);
    expect(find.text('Per mese'), findsOneWidget);
    expect(find.text('Carburante'), findsWidgets);
    expect(find.text('Manutenzioni'), findsWidgets);
    expect(find.byType(SpendColumnsChart), findsOneWidget);
    expect(find.byType(ChartTable), findsNothing);

    await tester.tap(find.byTooltip('Mostra tabella'));
    await tester.pump();
    expect(find.byType(SpendColumnsChart), findsNothing);
    expect(find.byType(ChartTable), findsOneWidget);
    expect(find.text('Mese'), findsOneWidget);
    expect(find.text('gennaio 2026'), findsOneWidget);
    expect(find.text('€212,95'), findsOneWidget);
    expect(find.text('€1.200,00'), findsNWidgets(2)); // fuel and row total
    // Footer: Totale, fuel, services, total.
    expect(find.text('€1.293,05'), findsOneWidget);
    expect(find.text('€119,90'), findsNWidgets(2));
    expect(find.text('€1.412,95'), findsOneWidget);

    await tester.tap(find.byTooltip('Mostra grafico'));
    await tester.pump();
    expect(find.byType(SpendColumnsChart), findsOneWidget);
  });

  testWidgets('fleet points draw the same stacked fuel + services chart', (
    tester,
  ) async {
    await _pump(tester, SectionReady(_trend([(10, 5), (20, 0)], fleet: true)));
    final chart = tester.widget<SpendColumnsChart>(
      find.byType(SpendColumnsChart),
    );
    expect(chart.series.map((s) => s.values), [
      [10, 20],
      [5, 0],
    ]);
  });

  testWidgets('fewer than 2 buckets: the note, no chart, no toggle', (
    tester,
  ) async {
    await _pump(tester, SectionReady(_trend([(50, 0)])));
    expect(
      find.text('Andamento disponibile con un periodo di almeno 2 mesi'),
      findsOneWidget,
    );
    expect(find.byType(SpendColumnsChart), findsNothing);
    expect(find.byType(TableToggleButton), findsNothing);
  });

  testWidgets('Empty: the no-spending line', (tester) async {
    await _pump(tester, const SectionEmpty());
    expect(find.text('Nessuna spesa nel periodo'), findsOneWidget);
    expect(find.byType(TableToggleButton), findsNothing);
  });

  testWidgets('English formats in the table', (tester) async {
    await _pump(
      tester,
      SectionReady(_trend([(1200, 0), (93.05, 119.9)])),
      locale: const Locale('en'),
    );
    expect(find.text('By month'), findsOneWidget);
    await tester.tap(find.byTooltip('Show table'));
    await tester.pump();
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('January 2026'), findsOneWidget);
    expect(find.text('€1,200.00'), findsNWidgets(2));
    expect(find.text('€1,412.95'), findsOneWidget);
  });
}
