import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/inline_spinner.dart';

import 'widget_test_app.dart';

Future<void> _pump(WidgetTester tester, Widget child) =>
    pumpInApp(tester, Center(child: child));

void main() {
  testWidgets('is a thin spinner of the default size', (tester) async {
    await _pump(tester, const InlineSpinner());

    expect(
      tester.getSize(find.byType(InlineSpinner)),
      const Size.square(InlineSpinner.defaultSize),
    );
    final indicator = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(indicator.strokeWidth, InlineSpinner.strokeWidth);
    expect(indicator.value, isNull);
  });

  testWidgets('takes a custom size', (tester) async {
    await _pump(tester, const InlineSpinner(size: 16));

    expect(tester.getSize(find.byType(InlineSpinner)), const Size.square(16));
  });
}
