import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_data.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_frame.dart';
import 'package:my_vehicles/ui/reports/views/charts/spend_columns_chart.dart';

const _fuel = Color(0xFF2F6FA8);
const _services = Color(0xFFC4622D);

const _buckets = [
  ChartBucket(label: 'nov', fullLabel: 'novembre 2025', yearLabel: '2025'),
  ChartBucket(label: 'dic', fullLabel: 'dicembre 2025'),
  ChartBucket(label: 'gen', fullLabel: 'gennaio 2026', yearLabel: '2026'),
];

String _eur(double v) => '€${v.toStringAsFixed(2).replaceAll('.', ',')}';

SpendColumnsChart _chart({
  List<ChartBucket> buckets = _buckets,
  List<double> fuel = const [93.05, 0, 40],
  List<double> services = const [119.9, 0, 0],
}) => SpendColumnsChart(
  buckets: buckets,
  series: [
    ChartBarSeries(name: 'Carburante', color: _fuel, values: fuel),
    ChartBarSeries(name: 'Manutenzioni', color: _services, values: services),
  ],
  formatValue: _eur,
  formatTick: (v) => '€${v.round()}',
  semanticsLabel: 'Carburante, Manutenzioni per mese',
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

BarChartData _data(WidgetTester tester) =>
    tester.widget<BarChart>(find.byType(BarChart)).data;

void main() {
  testWidgets('draws one column per bucket and the axis labels', (
    tester,
  ) async {
    await _pump(tester, _chart());
    expect(_data(tester).barGroups, hasLength(3));
    for (final label in ['nov', 'dic', 'gen', '2025', '2026', '€0']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.byType(ChartTooltip), findsNothing);
  });

  testWidgets('stacks fuel under services with a gap; empty buckets draw '
      'nothing', (tester) async {
    await _pump(tester, _chart());
    final first = _data(tester).barGroups[0].barRods.single;
    expect(first.rodStackItems, hasLength(2));
    final [fuel, services] = first.rodStackItems;
    expect(fuel.fromY, 0);
    expect(fuel.toY, closeTo(93.05, 1e-9));
    expect(services.fromY, greaterThan(fuel.toY));
    expect(first.toY, closeTo(93.05 + 119.9, 1e-9));
    expect(fuel.color, _fuel);
    expect(services.color, _services);

    final empty = _data(tester).barGroups[1].barRods.single;
    expect(empty.rodStackItems, isEmpty);
    expect(empty.color!.a, 0);
  });

  testWidgets('tapping a bucket shows the tooltip and dims the others; a '
      'second tap dismisses it', (tester) async {
    await _pump(tester, _chart());
    await tester.tap(_slot(0));
    await tester.pump();

    final tooltip = find.byType(ChartTooltip);
    expect(tooltip, findsOneWidget);
    for (final text in [
      'novembre 2025',
      'Carburante',
      '€93,05',
      'Manutenzioni',
      '€119,90',
      'Totale',
      '€212,95',
    ]) {
      expect(
        find.descendant(of: tooltip, matching: find.text(text)),
        findsOneWidget,
        reason: text,
      );
    }
    final dimmed = _data(tester).barGroups[2].barRods.single.rodStackItems;
    expect(dimmed.single.color!.a, closeTo(0.45, 0.01));
    final selected = _data(tester).barGroups[0].barRods.single.rodStackItems;
    expect(selected.first.color!.a, 1);

    await tester.tap(_slot(0));
    await tester.pump();
    expect(find.byType(ChartTooltip), findsNothing);
  });

  testWidgets('tapping outside dismisses the tooltip', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        home: Scaffold(
          body: Column(
            children: [
              _chart(),
              const SizedBox(key: Key('outside'), height: 200, width: 200),
            ],
          ),
        ),
      ),
    );
    await tester.tap(_slot(1));
    await tester.pump();
    expect(find.byType(ChartTooltip), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.byKey(const Key('outside'))));
    await tester.pump();
    expect(find.byType(ChartTooltip), findsNothing);
  });

  testWidgets('scrolling dismisses the tooltip', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        home: Scaffold(
          body: ListView(children: [_chart(), const SizedBox(height: 2000)]),
        ),
      ),
    );
    await tester.tap(_slot(1));
    await tester.pump();
    expect(find.byType(ChartTooltip), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pump();
    expect(find.byType(ChartTooltip), findsNothing);
  });

  testWidgets('hover selects and leaving the chart clears', (tester) async {
    await _pump(tester, _chart());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(_slot(2)));
    await tester.pump();
    expect(find.text('gennaio 2026'), findsOneWidget);
    await mouse.moveTo(const Offset(790, 590));
    await tester.pump();
    expect(find.byType(ChartTooltip), findsNothing);
  });

  testWidgets('arrow keys move the selection and Esc clears it', (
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

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(find.text('novembre 2025'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(find.text('dicembre 2025'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(find.text('novembre 2025'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(ChartTooltip), findsNothing);
  });

  testWidgets('each bucket is a semantics button reading every value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _chart());
    expect(
      find.bySemanticsLabel(
        'novembre 2025: Carburante €93,05, Manutenzioni €119,90, '
        'Totale €212,95',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Carburante, Manutenzioni per mese'),
      findsOneWidget,
    );
    expect(
      tester.getSemantics(find.byKey(const ValueKey('chart-slot-1'))),
      matchesSemantics(
        isButton: true,
        hasTapAction: true,
        hasSelectedState: true,
        label:
            'dicembre 2025: Carburante €0,00, Manutenzioni €0,00, '
            'Totale €0,00',
      ),
    );
    handle.dispose();
  });

  testWidgets('a data change clears the selection', (tester) async {
    await _pump(tester, _chart());
    await tester.tap(_slot(0));
    await tester.pump();
    expect(find.byType(ChartTooltip), findsOneWidget);

    await _pump(tester, _chart());
    expect(find.byType(ChartTooltip), findsOneWidget, reason: 'same data');

    await _pump(tester, _chart(fuel: const [10, 20, 30]));
    expect(find.byType(ChartTooltip), findsNothing);
  });

  testWidgets('a filter change clears the selection, even on the same data', (
    tester,
  ) async {
    await _pump(
      tester,
      ChartSelectionReset(resetKey: 'filter-a', child: _chart()),
    );
    await tester.tap(_slot(0));
    await tester.pump();
    expect(find.byType(ChartTooltip), findsOneWidget);

    await _pump(
      tester,
      ChartSelectionReset(resetKey: 'filter-a', child: _chart()),
    );
    expect(find.byType(ChartTooltip), findsOneWidget, reason: 'same filter');

    await _pump(
      tester,
      ChartSelectionReset(resetKey: 'filter-b', child: _chart()),
    );
    expect(find.byType(ChartTooltip), findsNothing);
  });

  testWidgets('the tooltip sits above the plot, inside the bounds', (
    tester,
  ) async {
    const boundsKey = Key('bounds');
    await _pump(
      tester,
      ChartTooltipBounds(
        key: boundsKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [const SizedBox(height: 160), _chart()],
        ),
      ),
    );
    await tester.tap(_slot(1));
    await tester.pump();

    final tooltip = tester.getRect(find.byType(ChartTooltip));
    final chart = tester.getRect(find.byType(ChartFrame));
    final bounds = tester.getRect(find.byKey(boundsKey));
    expect(tooltip.bottom, lessThanOrEqualTo(chart.top));
    expect(tooltip.top, greaterThanOrEqualTo(bounds.top));
  });

  testWidgets('without room above, the tooltip is clamped inside the bounds', (
    tester,
  ) async {
    const boundsKey = Key('bounds');
    await _pump(tester, ChartTooltipBounds(key: boundsKey, child: _chart()));
    await tester.tap(_slot(1));
    await tester.pump();

    final tooltip = tester.getRect(find.byType(ChartTooltip));
    final bounds = tester.getRect(find.byKey(boundsKey));
    expect(tooltip.top, greaterThanOrEqualTo(bounds.top));
    expect(tooltip.bottom, lessThanOrEqualTo(bounds.bottom));
  });

  testWidgets('fewer than 2 buckets draw nothing', (tester) async {
    await _pump(
      tester,
      _chart(
        buckets: const [ChartBucket(label: 'dic', fullLabel: 'dicembre 2026')],
        fuel: const [1],
        services: const [2],
      ),
    );
    expect(find.byType(BarChart), findsNothing);
    expect(find.byType(ChartFrame), findsNothing);
  });

  testWidgets('reduced motion turns chart animations off', (tester) async {
    await _pump(tester, _chart(), disableAnimations: true);
    expect(
      tester.widget<BarChart>(find.byType(BarChart)).duration,
      Duration.zero,
    );
    await _pump(tester, _chart());
    expect(
      tester.widget<BarChart>(find.byType(BarChart)).duration,
      greaterThan(Duration.zero),
    );
  });

  testWidgets('labels are thinned on narrow slots', (tester) async {
    final many = [
      for (var m = 1; m <= 24; m++)
        ChartBucket(label: 'm$m', fullLabel: 'month $m'),
    ];
    await _pump(
      tester,
      SizedBox(
        width: 360,
        child: _chart(
          buckets: many,
          fuel: List.filled(24, 10),
          services: List.filled(24, 5),
        ),
      ),
    );
    expect(find.text('m1'), findsOneWidget);
    expect(find.text('m2'), findsNothing);
  });

  testWidgets('text scale 2: the plot keeps its height, the axis band grows', (
    tester,
  ) async {
    await _pump(tester, _chart());
    final normal = tester.getSize(find.byType(ChartFrame)).height;
    expect(normal, greaterThanOrEqualTo(ChartMetrics.height));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(body: SizedBox(width: 328, child: _chart())),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(BarChart)).height,
      ChartMetrics.plotHeight - ChartMetrics.topPadding,
    );
    expect(tester.getSize(find.byType(ChartFrame)).height, greaterThan(normal));
  });
}
