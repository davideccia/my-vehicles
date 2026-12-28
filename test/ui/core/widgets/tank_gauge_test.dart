import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/tank_gauge.dart';

import 'widget_test_app.dart';

void main() {
  List<double> fills(WidgetTester tester) => [
    for (var i = 0; i < 4; i++)
      tester
          .widget<FractionallySizedBox>(
            find.descendant(
              of: find.byKey(ValueKey('tankSegment$i')),
              matching: find.byType(FractionallySizedBox),
            ),
          )
          .widthFactor!,
  ];

  const cases = {
    0: [0.0, 0.0, 0.0, 0.0],
    10: [0.4, 0.0, 0.0, 0.0],
    25: [1.0, 0.0, 0.0, 0.0],
    60: [1.0, 1.0, 0.4, 0.0],
    100: [1.0, 1.0, 1.0, 1.0],
  };
  for (final MapEntry(key: level, value: expected) in cases.entries) {
    testWidgets('level $level fills segments $expected', (tester) async {
      await pumpInApp(tester, TankGauge(level: level));
      await tester.pumpAndSettle();

      expect(fills(tester), expected);
      expect(find.text('$level%'), findsOneWidget);
    });
  }

  testWidgets('fill changes animate to the new level', (tester) async {
    await pumpInApp(tester, const TankGauge(level: 0));
    await pumpInApp(tester, const TankGauge(level: 25));
    await tester.pump(const Duration(milliseconds: 100));
    expect(fills(tester).first, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(fills(tester).first, 1);
  });

  testWidgets('out-of-range levels are clamped', (tester) async {
    await pumpInApp(tester, const TankGauge(level: 140));
    await tester.pumpAndSettle();
    expect(fills(tester), [1, 1, 1, 1]);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('semantics: "Livello serbatoio: N%" with the level as value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, const TankGauge(level: 75));

    expect(
      tester.getSemantics(find.byType(TankGauge)),
      matchesSemantics(label: 'Livello serbatoio: 75%', value: '75%'),
    );
    handle.dispose();
  });

  testWidgets('semantics in English: "Tank level: N%"', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      const TankGauge(level: 60),
      locale: const Locale('en'),
    );

    expect(
      tester.getSemantics(find.byType(TankGauge)),
      matchesSemantics(label: 'Tank level: 60%', value: '60%'),
    );
    handle.dispose();
  });
}
