import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/chart_colors.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_data.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_frame.dart';
import 'package:my_vehicles/ui/reports/views/charts/trend_line_chart.dart';

const _petrol = Color(0xFF2F6FA8);
const _diesel = Color(0xFFC4622D);

const _buckets = [
  ChartBucket(label: 'gen', fullLabel: 'gennaio 2026'),
  ChartBucket(label: 'feb', fullLabel: 'febbraio 2026'),
  ChartBucket(label: 'mar', fullLabel: 'marzo 2026'),
  ChartBucket(label: 'apr', fullLabel: 'aprile 2026'),
];

String _kmL(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} km/L';

TrendLineChart _chart({
  List<ChartLineSeries>? series,
  double? reference = 15,
  List<ChartBucket> buckets = _buckets,
}) => TrendLineChart(
  buckets: buckets,
  series:
      series ??
      const [
        ChartLineSeries(
          name: 'Consumo',
          color: _petrol,
          values: [14.2, null, 16.1, 15.5],
        ),
      ],
  formatValue: _kmL,
  formatTick: (v) => v.toStringAsFixed(0),
  semanticsLabel: 'Consumo per mese',
  referenceValue: reference,
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool disableAnimations = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('it'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: appSupportedLocales,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  ),
);

Finder _slot(int i) => find.byKey(ValueKey('chart-slot-$i'));

LineChartData _data(WidgetTester tester) =>
    tester.widget<LineChart>(find.byType(LineChart)).data;

void main() {
  testWidgets('a null value is a gap, centred on its bucket slot', (
    tester,
  ) async {
    await _pump(tester, _chart());
    final spots = _data(tester).lineBarsData.single.spots;
    expect(spots, hasLength(4));
    expect(spots[0], const FlSpot(0.5, 14.2));
    expect(spots[1].isNull(), isTrue);
    expect(spots[3].x, 3.5);
    expect(_data(tester).minX, 0);
    expect(_data(tester).maxX, 4);
    expect(_data(tester).lineBarsData.single.barWidth, 2);
  });

  testWidgets('draws the dashed reference line in the reference colour', (
    tester,
  ) async {
    await _pump(tester, _chart());
    final line = _data(tester).extraLinesData.horizontalLines.single;
    expect(line.y, 15);
    expect(line.dashArray, [6, 4]);
    expect(line.strokeWidth, 1.5);
    expect(line.color, ChartColors.light.reference);

    await _pump(tester, _chart(reference: null));
    expect(_data(tester).extraLinesData.horizontalLines, isEmpty);
  });

  testWidgets('the y-axis is fitted to the data, not zero-based', (
    tester,
  ) async {
    await _pump(tester, _chart());
    expect(_data(tester).minY, greaterThan(0));
    expect(_data(tester).minY, lessThanOrEqualTo(14.2));
    expect(_data(tester).maxY, greaterThanOrEqualTo(16.1));
  });

  testWidgets('selecting a bucket shows the tooltip, a crosshair and a '
      'bigger dot; a gap reads –', (tester) async {
    await _pump(tester, _chart());
    await tester.tap(_slot(2));
    await tester.pump();
    final tooltip = find.byType(ChartTooltip);
    expect(
      find.descendant(of: tooltip, matching: find.text('marzo 2026')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tooltip, matching: find.text('16,10 km/L')),
      findsOneWidget,
    );
    expect(_data(tester).extraLinesData.verticalLines.single.x, 2.5);
    final dots = _data(tester).lineBarsData.single.dotData;
    final bar = _data(tester).lineBarsData.single;
    final selected =
        dots.getDotPainter(bar.spots[2], 0, bar, 2) as FlDotCirclePainter;
    final other =
        dots.getDotPainter(bar.spots[0], 0, bar, 0) as FlDotCirclePainter;
    expect(selected.radius, TrendLineChart.selectedDotRadius);
    expect(other.radius, TrendLineChart.dotRadius);

    await tester.tap(_slot(1));
    await tester.pump();
    expect(
      find.descendant(of: tooltip, matching: find.text('–')),
      findsOneWidget,
    );
  });

  testWidgets('two series: one tooltip row each', (tester) async {
    await _pump(
      tester,
      _chart(
        reference: null,
        series: const [
          ChartLineSeries(
            name: 'Benzina',
            color: _petrol,
            values: [1.8, 1.82, null, 1.79],
          ),
          ChartLineSeries(
            name: 'Diesel',
            color: _diesel,
            values: [1.7, null, 1.72, 1.69],
          ),
        ],
      ),
    );
    expect(_data(tester).lineBarsData, hasLength(2));
    expect(_data(tester).lineBarsData[1].color, _diesel);
    await tester.tap(_slot(1));
    await tester.pump();
    final tooltip = find.byType(ChartTooltip);
    expect(
      find.descendant(of: tooltip, matching: find.text('Benzina')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tooltip, matching: find.text('Diesel')),
      findsOneWidget,
    );
  });

  testWidgets('bucket semantics read every series, gaps as Non disponibile', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _chart());
    expect(
      find.bySemanticsLabel('febbraio 2026: Consumo Non disponibile'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('marzo 2026: Consumo 16,10 km/L'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Consumo per mese'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('keyboard: ← from nothing selects the last bucket', (
    tester,
  ) async {
    await _pump(tester, _chart());
    final focus = tester.widget<Focus>(
      find
          .descendant(of: find.byType(ChartFrame), matching: find.byType(Focus))
          .first,
    );
    focus.focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(find.text('aprile 2026'), findsOneWidget);
    // Losing focus clears the selection.
    focus.focusNode!.unfocus();
    await tester.pump();
    expect(find.byType(ChartTooltip), findsNothing);
  });

  testWidgets('all gaps still build', (tester) async {
    await _pump(
      tester,
      _chart(
        reference: null,
        series: const [
          ChartLineSeries(
            name: 'Consumo',
            color: _petrol,
            values: [null, null, null, null],
          ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(LineChart), findsOneWidget);
  });

  testWidgets('fewer than 2 buckets draw nothing', (tester) async {
    await _pump(
      tester,
      _chart(
        buckets: const [ChartBucket(label: 'gen', fullLabel: 'gennaio 2026')],
        series: const [
          ChartLineSeries(name: 'Consumo', color: _petrol, values: [14]),
        ],
      ),
    );
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('reduced motion turns chart animations off', (tester) async {
    await _pump(tester, _chart(), disableAnimations: true);
    expect(
      tester.widget<LineChart>(find.byType(LineChart)).duration,
      Duration.zero,
    );
  });
}
