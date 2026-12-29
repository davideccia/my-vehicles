import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_table.dart';
import 'package:my_vehicles/ui/reports/views/charts/trend_line_chart.dart';
import 'package:my_vehicles/ui/reports/views/sections/consumption_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/consumption_help.dart';
import 'package:my_vehicles/ui/reports/views/widgets/estimated_chip.dart';

import '../../../core/widgets/widget_test_app.dart';
import '../../report_fixtures.dart';

const _full = Consumption(
  km: 1538,
  liters: 100,
  method: ConsumptionMethod.fullToFull,
  sampleCount: 17,
);

const _naive = Consumption(
  km: 1538,
  liters: 100,
  method: ConsumptionMethod.naive,
  sampleCount: 15,
);

ReportSection<ConsumptionReport> _single(
  Consumption c, {
  List<double?> trend = const [15.1, null, 16.2],
}) => SectionReady(
  ConsumptionReport(
    rows: [VehicleConsumptionRow(vehicle: panda, consumption: SectionReady(c))],
    trend: trend,
  ),
);

void main() {
  testWidgets('single vehicle: km/L first and bigger, L/100 km below it', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      ConsumptionSection(section: _single(_full), buckets: monthlyPlan(3)),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    final kmL = find.text('15,38 km/L');
    final l100 = find.text('6,5 L/100 km');
    expect(kmL, findsOneWidget);
    expect(l100, findsOneWidget);
    // km/L comes first in reading order: above, or on the same line and
    // to the left.
    final kmLTop = tester.getTopLeft(kmL);
    final l100Top = tester.getTopLeft(l100);
    expect(kmLTop.dy, lessThanOrEqualTo(l100Top.dy));
    if (tester.getBottomLeft(kmL).dy > l100Top.dy) {
      expect(kmLTop.dx, lessThan(l100Top.dx));
    }
    double fontSize(Finder f) => tester.widget<Text>(f).style!.fontSize!;
    expect(fontSize(kmL), greaterThan(fontSize(l100)));
    expect(find.text('Da pieno a pieno · 17 tratti'), findsOneWidget);
    expect(find.byType(EstimatedChip), findsNothing);
    expect(find.byType(TrendLineChart), findsOneWidget);
    expect(find.text('Media del periodo'), findsOneWidget);
    expect(find.byType(ConsumptionHelpButton), findsOneWidget);
  });

  testWidgets('the figure line sits above the method line and the chart', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      ConsumptionSection(section: _single(_full), buckets: monthlyPlan(3)),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expectAbove(
      tester,
      find.text('15,38 km/L'),
      find.text('Da pieno a pieno · 17 tratti'),
    );
    expectAbove(
      tester,
      find.text('Da pieno a pieno · 17 tratti'),
      find.byType(TrendLineChart),
    );
  });

  testWidgets('naive consumption shows Stimato and the pairs count', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      ConsumptionSection(section: _single(_naive), buckets: monthlyPlan(3)),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(EstimatedChip), findsOneWidget);
    expect(find.text('Stimato'), findsOneWidget);
    expect(find.text('15 coppie di rifornimenti'), findsOneWidget);

    await tester.tap(find.byType(EstimatedChip));
    await tester.pumpAndSettle();
    expect(find.byType(ConsumptionHelpDialog), findsOneWidget);
  });

  testWidgets('table toggle swaps the chart for the table', (tester) async {
    await pumpInApp(
      tester,
      ConsumptionSection(section: _single(_full), buckets: monthlyPlan(3)),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mostra tabella'));
    await tester.pumpAndSettle();

    expect(find.byType(TrendLineChart), findsNothing);
    expect(find.byType(ChartTable), findsOneWidget);
    expect(find.text('gennaio 2026'), findsOneWidget);
    expect(find.text('15,10'), findsOneWidget);
    expect(find.text('Periodo'), findsOneWidget);
    expect(find.text('15,38'), findsOneWidget);
    expect(find.text('6,5'), findsOneWidget);
  });

  testWidgets('fewer than 2 buckets: note instead of chart, no toggle', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      ConsumptionSection(
        section: _single(_full, trend: const [15.38]),
        buckets: monthlyPlan(1),
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(TrendLineChart), findsNothing);
    expect(
      find.text('Andamento disponibile con un periodo di almeno 2 mesi'),
      findsOneWidget,
    );
    expect(find.byTooltip('Mostra tabella'), findsNothing);
  });

  testWidgets('English formats', (tester) async {
    await pumpInApp(
      tester,
      ConsumptionSection(section: _single(_naive), buckets: monthlyPlan(3)),
      locale: const Locale('en'),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('15.38 km/L'), findsOneWidget);
    expect(find.text('6.5 L/100 km'), findsOneWidget);
    expect(find.text('Estimated'), findsOneWidget);
    expect(find.text('15 pairs of refuels'), findsOneWidget);
  });

  testWidgets('fleet: rows with own method, no chart, select-vehicle note', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      ConsumptionSection(
        section: SectionReady(
          ConsumptionReport(
            rows: [
              const VehicleConsumptionRow(
                vehicle: panda,
                consumption: SectionReady(_full),
              ),
              const VehicleConsumptionRow(
                vehicle: golf,
                consumption: SectionReady(_naive),
              ),
              VehicleConsumptionRow(
                vehicle: vehicle('v3', brand: 'Toyota', model: 'Yaris'),
                consumption: const SectionInsufficient(
                  InsufficientReason.noConsumptionPair,
                ),
              ),
            ],
            trend: null,
          ),
        ),
        buckets: monthlyPlan(3),
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(TrendLineChart), findsNothing);
    expect(find.byTooltip('Mostra tabella'), findsNothing);
    expect(find.text('15,38 km/L'), findsNWidgets(2));
    expect(find.text('6,5 L/100 km · 17 tratti'), findsOneWidget);
    expect(find.byType(EstimatedChip), findsOneWidget);
    expect(
      find.text('Servono due rifornimenti con chilometraggio'),
      findsOneWidget,
    );
    expect(find.text('–'), findsOneWidget);
    expect(
      find.text("Seleziona un veicolo per vedere l'andamento"),
      findsOneWidget,
    );
    expectAbove(tester, find.text('Fiat Panda'), find.text('Volkswagen Golf'));
  });

  testWidgets('Insufficient shows the dash and the reason', (tester) async {
    await pumpInApp(
      tester,
      ConsumptionSection(
        section: const SectionInsufficient(
          InsufficientReason.noConsumptionPair,
        ),
        buckets: monthlyPlan(3),
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('–'), findsOneWidget);
    expect(
      find.text('Servono due rifornimenti con chilometraggio'),
      findsOneWidget,
    );
  });

  testWidgets('Empty shows the no-refuels line', (tester) async {
    await pumpInApp(
      tester,
      ConsumptionSection(
        section: const SectionEmpty(),
        buckets: monthlyPlan(3),
      ),
      size: phoneSize,
      scrollable: true,
    );
    await tester.pumpAndSettle();

    expect(find.text('Nessun rifornimento nel periodo'), findsOneWidget);
  });
}
