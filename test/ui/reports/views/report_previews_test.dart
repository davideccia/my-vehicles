import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/reports/views/report_previews.dart';

import '../../core/widgets/widget_test_app.dart';

void main() {
  for (final (name, preview) in [
    ('spend columns', spendColumnsChartPreview),
    ('trend line', trendLineChartPreview),
    ('chart table', chartTablePreview),
    ('figures', figuresPreview),
    ('stat tiles', statTilesPreview),
  ]) {
    testWidgets('the $name preview builds on a phone width', (tester) async {
      tester.view.physicalSize = const Size(360, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpInApp(tester, SingleChildScrollView(child: preview()));
      expect(tester.takeException(), isNull);
    });
  }
}
