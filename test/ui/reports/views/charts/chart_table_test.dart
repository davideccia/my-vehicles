import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_table.dart';
import 'package:my_vehicles/ui/reports/views/report_icons.dart';

import '../../../core/widgets/widget_test_app.dart';

void main() {
  testWidgets('ChartTable shows header, one row per bucket and the footer', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const ChartTable(
        bucketHeader: 'Mese',
        columns: ['Carburante', 'Manutenzioni', 'Totale'],
        rows: [
          ['marzo 2026', '€93,05', '€119,90', '€212,95'],
          ['aprile 2026', '€0,00', '€0,00', '€0,00'],
        ],
        footer: ['Totale', '€93,05', '€119,90', '€212,95'],
      ),
    );
    final table = tester.widget<Table>(find.byType(Table));
    expect(table.children, hasLength(4));
    expect(find.text('Mese'), findsOneWidget);
    expect(find.text('marzo 2026'), findsOneWidget);
    expect(find.text('€212,95'), findsNWidgets(2));
    final amount = tester.widget<Text>(find.text('€119,90').first);
    expect(amount.textAlign, TextAlign.end);
    expect(
      amount.style!.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  testWidgets('ChartTable without footer', (tester) async {
    await pumpInApp(
      tester,
      const ChartTable(
        bucketHeader: 'Anno',
        columns: ['Benzina €/L'],
        rows: [
          ['2025', '1,800'],
          ['2026', '–'],
        ],
      ),
    );
    expect(tester.widget<Table>(find.byType(Table)).children, hasLength(3));
  });

  testWidgets('TableToggleButton swaps icon and tooltip', (tester) async {
    var pressed = 0;
    await pumpInApp(
      tester,
      TableToggleButton(showingTable: false, onPressed: () => pressed++),
    );
    expect(find.byIcon(ReportIcons.showTable), findsOneWidget);
    expect(find.byTooltip('Mostra tabella'), findsOneWidget);
    await tester.tap(find.byType(IconButton));
    expect(pressed, 1);

    await pumpInApp(
      tester,
      TableToggleButton(showingTable: true, onPressed: () {}),
      locale: const Locale('en'),
    );
    expect(find.byIcon(ReportIcons.showChart), findsOneWidget);
    expect(find.byTooltip('Show chart'), findsOneWidget);
    expect(
      tester.getSize(find.byType(IconButton)).height,
      greaterThanOrEqualTo(48),
    );
  });
}
