import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/ui/core/themes/chart_colors.dart';
import 'package:my_vehicles/ui/reports/views/sections/service_type_spend_section.dart';
import 'package:my_vehicles/ui/reports/views/widgets/meter_bars.dart';

import '../../../core/widgets/widget_test_app.dart';
import '../../report_fixtures.dart';

void main() {
  testWidgets('Ready: ranked meter rows in the services colour', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const ServiceTypeSpendSection(
        section: SectionReady([
          ServiceTypeSpend(
            typeId: 't2',
            type: tyres,
            total: 1712.4,
            count: 2,
            share: 0.75,
          ),
          ServiceTypeSpend(
            typeId: 't1',
            type: oilChange,
            total: 420,
            count: 3,
            share: 0.184,
          ),
          ServiceTypeSpend(
            typeId: 'gone',
            type: null,
            total: 150,
            count: 1,
            share: 0.066,
          ),
        ]),
      ),
    );

    expect(find.text('Spesa per tipo'), findsOneWidget);
    final rows = tester.widgetList<MeterRow>(find.byType(MeterRow)).toList();
    expect(rows.map((r) => r.label), [
      'Gomme',
      'Cambio olio',
      'Tipo sconosciuto',
    ]);
    expect(rows.map((r) => r.value), ['€1.712,40', '€420,00', '€150,00']);
    expect(rows.map((r) => r.valueDetail), ['75%', '18%', '7%']);
    expect(rows.every((r) => r.scaleMax == 1712.4), isTrue);
    final context = tester.element(find.byType(ServiceTypeSpendSection));
    final series2 = ChartColors.of(context).series2;
    expect(rows.every((r) => r.segments.single.color == series2), isTrue);
    expect(rows.first.semanticsLabel, 'Gomme: €1.712,40, 75%, 2 manutenzioni');
  });

  testWidgets('Empty shows the no-services line', (tester) async {
    await pumpInApp(
      tester,
      const ServiceTypeSpendSection(section: SectionEmpty()),
    );
    expect(find.text('Nessuna manutenzione nel periodo'), findsOneWidget);
    expect(find.byType(MeterRow), findsNothing);
  });
}
