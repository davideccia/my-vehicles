import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/reports/views/widgets/series_keys.dart';

import '../../../core/widgets/widget_test_app.dart';

void main() {
  testWidgets('keys have their spec sizes', (tester) async {
    await pumpInApp(
      tester,
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SeriesSwatch(Color(0xFF2F6FA8)),
          SeriesLineKey(Color(0xFF2F6FA8)),
          SeriesLineKey(Color(0xFF4D575C), dashed: true),
        ],
      ),
    );
    expect(tester.getSize(find.byType(SeriesSwatch)), const Size(12, 12));
    expect(tester.getSize(find.byType(SeriesLineKey).first), const Size(16, 3));
    // The dashed key matches the reference line: 1.5dp, dash 6 / gap 4.
    final dashed = find.byType(SeriesLineKey).last;
    expect(tester.getSize(dashed), const Size(16, 1.5));
    final dashes = find.descendant(
      of: dashed,
      matching: find.byType(Container),
    );
    expect(tester.getSize(dashes.first).width, 6);
    expect(
      tester.getTopLeft(dashes.last).dx - tester.getTopRight(dashes.first).dx,
      4,
    );
  });

  testWidgets('ChartLegend names every series next to its key', (tester) async {
    await pumpInApp(
      tester,
      const ChartLegend(
        items: [
          ChartLegendItem(
            marker: SeriesSwatch(Color(0xFF2F6FA8)),
            label: 'Carburante',
          ),
          ChartLegendItem(
            marker: SeriesSwatch(Color(0xFFC4622D)),
            label: 'Manutenzioni',
          ),
        ],
      ),
    );
    expect(find.text('Carburante'), findsOneWidget);
    expect(find.text('Manutenzioni'), findsOneWidget);
    expect(find.byType(SeriesSwatch), findsNWidgets(2));
    final context = tester.element(find.text('Carburante'));
    expect(
      tester.widget<Text>(find.text('Carburante')).style!.color,
      Theme.of(context).colorScheme.onSurfaceVariant,
    );
  });
}
