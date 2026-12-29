import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_labels.dart';

import '../../../core/widgets/widget_test_app.dart';
import '../../report_fixtures.dart';

final _otherPanda = panda.copyWith(id: 'v3', plateNumber: 'CC222CC');

/// Shows the label of each of [shown], with a [ReportVehicleLabels] over
/// [fleet] when given.
Widget _labels(List<Vehicle> shown, {List<Vehicle>? fleet}) {
  final column = Builder(
    builder: (context) => Column(
      children: [
        for (final v in shown) Text(ReportVehicleLabels.of(context, v)),
      ],
    ),
  );
  if (fleet == null) return column;
  return Builder(
    builder: (context) =>
        ReportVehicleLabels(l10n: context.l10n, vehicles: fleet, child: column),
  );
}

void main() {
  testWidgets('same brand and model in the fleet: the plate tells them apart', (
    tester,
  ) async {
    final fleet = [panda, golf, _otherPanda];
    await pumpInApp(tester, _labels(fleet, fleet: fleet));
    expect(find.text('Fiat Panda (AA000AA)'), findsOneWidget);
    expect(find.text('Fiat Panda (CC222CC)'), findsOneWidget);
    expect(find.text('Volkswagen Golf'), findsOneWidget);
  });

  testWidgets('without the scope: brand and model, no plate', (tester) async {
    await pumpInApp(tester, _labels([panda, _otherPanda]));
    expect(find.text('Fiat Panda'), findsNWidgets(2));
    expect(find.textContaining('AA000AA'), findsNothing);
  });
}
