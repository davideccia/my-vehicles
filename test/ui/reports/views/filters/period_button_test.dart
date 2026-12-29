import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/report_period.dart';
import 'package:my_vehicles/ui/reports/views/filters/period_button.dart';

import '../../../core/widgets/widget_test_app.dart';

final _today = toEpochDay(DateTime.utc(2026, 12, 28));

void main() {
  Future<void> pump(
    WidgetTester tester,
    ReportPeriod period,
    PeriodBounds? bounds, {
    VoidCallback? onPressed,
  }) => pumpInApp(
    tester,
    PeriodButton(period: period, bounds: bounds, onPressed: onPressed ?? () {}),
  );

  testWidgets('shows each preset name and its range as dd/MM/yyyy', (
    tester,
  ) async {
    final expected = {
      ReportPeriod.thisMonth: ('Questo mese', '01/12/2026 – 28/12/2026'),
      ReportPeriod.last12Months: ('Ultimi 12 mesi', '01/01/2026 – 28/12/2026'),
      ReportPeriod.thisYear: ('Da inizio anno', '01/01/2026 – 28/12/2026'),
      ReportPeriod.lastYear: ('Anno scorso', '01/01/2025 – 31/12/2025'),
    };
    for (final MapEntry(key: period, value: (name, range))
        in expected.entries) {
      await pump(tester, period, period.resolve(_today));
      expect(find.text(name), findsOneWidget);
      expect(find.text(range), findsOneWidget);
    }
  });

  testWidgets('All time shows the effective range, or "Nessun dato"', (
    tester,
  ) async {
    await pump(
      tester,
      ReportPeriod.allTime,
      PeriodBounds(from: toEpochDay(DateTime.utc(2021, 3, 5)), to: _today),
    );
    expect(find.text('Tutto il periodo'), findsOneWidget);
    expect(find.text('05/03/2021 – 28/12/2026'), findsOneWidget);

    await pump(tester, ReportPeriod.allTime, null);
    expect(find.text('Nessun dato'), findsOneWidget);
  });

  testWidgets('a custom period is "Personalizzato" with its dates', (
    tester,
  ) async {
    final period = CustomPeriod(
      from: DateTime.utc(2026, 3, 1),
      to: DateTime.utc(2026, 6, 30),
    );
    await pump(tester, period, period.resolve(_today));
    expect(find.text('Personalizzato'), findsOneWidget);
    expect(find.text('01/03/2026 – 30/06/2026'), findsOneWidget);
  });

  testWidgets('is at least 56dp high, labelled, and tappable', (tester) async {
    var taps = 0;
    await pump(
      tester,
      ReportPeriod.thisMonth,
      ReportPeriod.thisMonth.resolve(_today),
      onPressed: () => taps++,
    );
    expect(
      tester.getSize(find.byType(PeriodButton)).height,
      greaterThanOrEqualTo(56),
    );
    expect(
      find.bySemanticsLabel('Periodo: Questo mese, 01/12/2026 – 28/12/2026'),
      findsOneWidget,
    );
    await tester.tap(find.byType(PeriodButton));
    expect(taps, 1);
  });
}
