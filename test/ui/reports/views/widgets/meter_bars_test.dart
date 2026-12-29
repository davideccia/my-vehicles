import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/themes/chart_colors.dart';
import 'package:my_vehicles/ui/core/widgets/color_dot.dart';
import 'package:my_vehicles/ui/reports/views/widgets/meter_bars.dart';

import '../../../core/widgets/widget_test_app.dart';

final _fuel = ChartColors.light.series1;
final _services = ChartColors.light.series2;

/// The painted bar parts, left to right.
List<Rect> _parts(WidgetTester tester, Color color) => [
  for (final element
      in find
          .byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).color == color,
          )
          .evaluate())
    tester.getRect(find.byWidget(element.widget)),
];

void main() {
  testWidgets('MeterRow sizes its bar on the shared scale', (tester) async {
    await pumpInApp(
      tester,
      SizedBox(
        width: 302,
        child: MeterRow(
          leading: const ColorDot(color: Color(0xFFFF0000)),
          label: 'Fiat Panda',
          value: '€500,00',
          segments: [
            MeterSegment(value: 300, color: _fuel),
            MeterSegment(value: 200, color: _services),
          ],
          scaleMax: 1000,
          caption: 'Carburante €300,00 · Manutenzioni €200,00',
          semanticsLabel: 'Fiat Panda: carburante €300,00',
        ),
      ),
    );
    expect(find.text('Fiat Panda'), findsOneWidget);
    expect(find.text('€500,00'), findsOneWidget);
    expect(find.byType(ColorDot), findsOneWidget);
    final fuel = _parts(tester, _fuel).single;
    final services = _parts(tester, _services).single;
    // 302 - 2dp gap = 300 available: 30% and 20%.
    expect(fuel.width, closeTo(90, 0.01));
    expect(services.width, closeTo(60, 0.01));
    expect(services.left - fuel.right, closeTo(2, 0.01));
    expect(fuel.height, 8);
    expect(find.bySemanticsLabel('Fiat Panda: carburante €300,00'), findsOne);
  });

  testWidgets('MeterRow without a positive segment omits the bar', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const MeterRow(
        label: 'Alfa Giulia',
        value: '–',
        segments: [],
        scaleMax: 100,
        caption: 'Nessuna lettura del contachilometri nel periodo',
      ),
    );
    expect(_parts(tester, _fuel), isEmpty);
    expect(
      find.text('Nessuna lettura del contachilometri nel periodo'),
      findsOneWidget,
    );
  });

  testWidgets('SegmentedBar splits the whole width with a gap', (tester) async {
    await pumpInApp(
      tester,
      SizedBox(
        width: 202,
        child: SegmentedBar(
          segments: [
            MeterSegment(value: 75, color: _fuel),
            MeterSegment(value: 25, color: _services),
          ],
          semanticsLabel: 'Carburante 75%, Manutenzioni 25%',
        ),
      ),
    );
    final fuel = _parts(tester, _fuel).single;
    final services = _parts(tester, _services).single;
    expect(fuel.width, closeTo(150, 0.01));
    expect(services.width, closeTo(50, 0.01));
    expect(services.right - fuel.left, closeTo(202, 0.01));
    expect(
      find.bySemanticsLabel('Carburante 75%, Manutenzioni 25%'),
      findsOneWidget,
    );
  });

  testWidgets('SegmentedBar keeps a tiny part visible without overflow', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      SizedBox(
        width: 100,
        child: SegmentedBar(
          segments: [
            MeterSegment(value: 9999, color: _fuel),
            MeterSegment(value: 0.01, color: _services),
          ],
          semanticsLabel: 'x',
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(_parts(tester, _services).single.width, 2);
  });

  testWidgets('SegmentedBar with a zero total draws nothing', (tester) async {
    await pumpInApp(
      tester,
      SegmentedBar(
        segments: [MeterSegment(value: 0, color: _fuel)],
        semanticsLabel: 'x',
      ),
    );
    expect(_parts(tester, _fuel), isEmpty);
  });
}
