import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/themes/typography.dart';
import 'package:my_vehicles/ui/reports/views/widgets/meter_bars.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_row.dart';
import 'package:my_vehicles/ui/reports/views/widgets/series_keys.dart';

import '../../../core/widgets/widget_test_app.dart';

void main() {
  testWidgets('ReportRow shows leading, title, subtitle and end figures', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const ReportRow(
        leading: SeriesSwatch(Color(0xFF2F6FA8)),
        title: 'Carburante',
        subtitle: Text('12 rifornimenti'),
        value: '€1.712,40',
        valueDetail: '62%',
      ),
    );
    expect(find.byType(SeriesSwatch), findsOneWidget);
    expect(find.text('Carburante'), findsOneWidget);
    expect(find.text('12 rifornimenti'), findsOneWidget);
    final value = tester.widget<Text>(find.text('€1.712,40'));
    expect(value.style, AppTextStyles.figureSmall);
    expect(find.text('62%'), findsOneWidget);
    expect(
      tester.getSize(find.byType(ReportRow)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getTopRight(find.text('€1.712,40')).dx,
      closeTo(tester.getTopRight(find.byType(ReportRow)).dx, 0.01),
    );
  });

  testWidgets('ReportRowList puts dividers between rows only', (tester) async {
    await pumpInApp(
      tester,
      const ReportRowList(
        children: [
          ReportRow(title: 'A'),
          ReportRow(title: 'B'),
          ReportRow(title: 'C'),
        ],
      ),
    );
    expect(
      find.descendant(
        of: find.byType(ReportRowList),
        matching: find.byType(DecoratedBox),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('ReportEmptyLine is muted body text', (tester) async {
    await pumpInApp(tester, const ReportEmptyLine('Nessun promemoria'));
    final text = tester.widget<Text>(find.text('Nessun promemoria'));
    final context = tester.element(find.text('Nessun promemoria'));
    expect(text.style!.color, Theme.of(context).colorScheme.onSurfaceVariant);
    expect(text.style!.fontSize, 14);
  });

  testWidgets('a "–" value is read as Non disponibile', (tester) async {
    await pumpInApp(
      tester,
      const Column(
        children: [
          ReportRow(title: 'Fiat Panda', value: '–'),
          MeterRow(label: 'VW Golf', value: '–', segments: [], scaleMax: 0),
        ],
      ),
    );
    expect(find.text('–'), findsNWidgets(2));
    expect(find.bySemanticsLabel('Non disponibile'), findsNWidgets(2));
  });
}
