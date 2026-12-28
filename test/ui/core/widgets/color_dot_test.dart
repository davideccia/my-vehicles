import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/color_dot.dart';

import 'widget_test_app.dart';

void main() {
  const red = Color(0xFFFF0000);

  List<BoxDecoration> decorations(WidgetTester tester) => tester
      .widgetList<Container>(
        find.descendant(
          of: find.byType(ColorDot),
          matching: find.byType(Container),
        ),
      )
      .map((c) => c.decoration! as BoxDecoration)
      .toList();

  testWidgets('unselected: colour fill with a 1dp onSurface hairline', (
    tester,
  ) async {
    await pumpInApp(tester, const Center(child: ColorDot(color: red)));

    final [fill] = decorations(tester);
    expect(fill.color, red);
    expect(fill.shape, BoxShape.circle);
    final border = fill.border! as Border;
    expect(border.top.width, ColorDot.hairlineWidth);
    expect(
      border.top.color,
      AppTheme.light().colorScheme.onSurface.withValues(alpha: 0.16),
    );
    expect(tester.getSize(find.byType(ColorDot)), const Size.square(12));
  });

  testWidgets('selected: adds a 2dp primary ring outside a 2dp gap', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const Center(child: ColorDot(color: red, size: 36, selected: true)),
    );

    final [ring, fill] = decorations(tester);
    expect(fill.color, red);
    final border = ring.border! as Border;
    expect(border.top.width, ColorDot.selectedRingWidth);
    expect(border.top.color, AppTheme.light().colorScheme.primary);
    expect(ring.color, isNull);
    expect(tester.getSize(find.byType(ColorDot)), const Size.square(36 + 8));
  });

  testWidgets('centres its child', (tester) async {
    await pumpInApp(
      tester,
      const Center(
        child: ColorDot(color: red, size: 40, child: Text('x')),
      ),
    );

    expect(
      tester.getCenter(find.text('x')),
      tester.getCenter(find.byType(ColorDot)),
    );
  });
}
