import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/vehicle_colors.dart';
import 'package:my_vehicles/ui/core/widgets/color_dot.dart';
import 'package:my_vehicles/ui/core/widgets/vehicle_avatar.dart';

import 'widget_test_app.dart';

void main() {
  Future<(Color, Color?)> pumpAvatar(WidgetTester tester, String? hex) async {
    await pumpInApp(tester, Center(child: VehicleAvatar(colorHex: hex)));
    final dot = tester.widget<ColorDot>(find.byType(ColorDot));
    final icon = tester.widget<Icon>(find.byIcon(AppIcons.vehicles));
    return (dot.color, icon.color);
  }

  testWidgets('is a 40dp dot in the vehicle colour', (tester) async {
    final (fill, _) = await pumpAvatar(tester, '#0000FF');
    expect(fill, const Color(0xFF0000FF));
    expect(tester.getSize(find.byType(VehicleAvatar)), const Size.square(40));
  });

  testWidgets('glyph is black on light colours, white on dark ones', (
    tester,
  ) async {
    expect((await pumpAvatar(tester, '#FFFF00')).$2, Colors.black);
    expect((await pumpAvatar(tester, '#800080')).$2, Colors.white);
  });

  testWidgets('missing or malformed colour falls back to #4CAF50', (
    tester,
  ) async {
    expect((await pumpAvatar(tester, null)).$1, vehicleColorFallback);
    expect((await pumpAvatar(tester, 'red')).$1, vehicleColorFallback);
  });
}
