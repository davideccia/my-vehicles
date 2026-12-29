import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/models/report_period.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/reports/views/filters/period_button.dart';
import 'package:my_vehicles/ui/reports/views/filters/report_period_selector.dart';

import '../../../core/widgets/widget_test_app.dart';

final _today = toEpochDay(DateTime.utc(2026, 12, 28));

void main() {
  void setWidth(WidgetTester tester, double width) {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<List<ReportPeriod>> pump(
    WidgetTester tester, {
    ReportPeriod period = ReportPeriod.last12Months,
  }) async {
    final picks = <ReportPeriod>[];
    await pumpInApp(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: ReportPeriodSelector(
          period: period,
          bounds: period.resolve(_today),
          today: _today,
          firstRecordDay: toEpochDay(DateTime.utc(2021, 3, 5)),
          onChanged: picks.add,
        ),
      ),
    );
    return picks;
  }

  testWidgets('compact: a bottom sheet with presets, ranges and a check', (
    tester,
  ) async {
    setWidth(tester, 400);
    final picks = await pump(tester);

    await tester.tap(find.byType(PeriodButton));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(MenuItemButton), findsNothing);
    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.text('Periodo')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sheet,
        matching: find.text('01/12/2026 – 28/12/2026'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sheet,
        matching: find.text('01/01/2025 – 31/12/2025'),
      ),
      findsOneWidget,
    );
    expect(find.text('Dal primo record a oggi'), findsOneWidget);
    expect(find.text('Intervallo personalizzato…'), findsOneWidget);
    expect(find.text('Scegli data di inizio e fine'), findsOneWidget);
    // One check, on the selected preset (Ultimi 12 mesi).
    final check = find.descendant(
      of: sheet,
      matching: find.byIcon(AppIcons.check),
    );
    expect(check, findsOneWidget);
    expect(
      tester.getCenter(check).dy,
      closeTo(tester.getCenter(find.text('Ultimi 12 mesi').last).dy, 12),
    );

    await tester.tap(
      find.descendant(of: sheet, matching: find.text('Anno scorso')),
    );
    await tester.pumpAndSettle();
    expect(picks, [ReportPeriod.lastYear]);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('medium and wider: a menu under the button', (tester) async {
    setWidth(tester, 1000);
    final picks = await pump(tester);

    await tester.tap(find.byType(PeriodButton));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(MenuItemButton), findsNWidgets(6));
    final menuTop = tester.getTopLeft(find.byType(MenuItemButton).first).dy;
    final buttonBottom = tester.getBottomLeft(find.byType(PeriodButton)).dy;
    expect(menuTop, greaterThanOrEqualTo(buttonBottom));

    await tester.tap(find.widgetWithText(MenuItemButton, 'Questo mese'));
    await tester.pumpAndSettle();
    expect(picks, [ReportPeriod.thisMonth]);
    expect(find.byType(MenuItemButton), findsNothing);
  });

  testWidgets('custom range opens the date range picker and applies it', (
    tester,
  ) async {
    setWidth(tester, 400);
    final current = CustomPeriod(
      from: DateTime.utc(2026, 3, 1),
      to: DateTime.utc(2026, 6, 30),
    );
    final picks = await pump(tester, period: current);

    await tester.tap(find.byType(PeriodButton));
    await tester.pumpAndSettle();
    // The custom row shows the current custom range.
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('01/03/2026 – 30/06/2026'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Intervallo personalizzato…'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    expect(find.text('Seleziona intervallo'), findsOneWidget);
    final dialog = tester.widget<DateRangePickerDialog>(
      find.byType(DateRangePickerDialog),
    );
    expect(dialog.firstDate, DateTime(2021, 3, 5));
    expect(dialog.lastDate, DateTime(2027, 12, 28));

    final context = tester.element(find.byType(DateRangePickerDialog));
    await tester.tap(
      find.text(MaterialLocalizations.of(context).saveButtonLabel),
    );
    await tester.pumpAndSettle();
    expect(picks, [current]);
  });
}
