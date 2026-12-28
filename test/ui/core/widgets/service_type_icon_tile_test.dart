import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/service_icons.dart';
import 'package:my_vehicles/ui/core/widgets/service_type_icon_tile.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('shows the icon of the key in a 40dp tile', (tester) async {
    await pumpInApp(
      tester,
      const Center(child: ServiceTypeIconTile(iconKey: 'tire_repair')),
    );

    expect(find.byIcon(serviceIconForKey('tire_repair')), findsOneWidget);
    expect(
      tester.getSize(find.byType(ServiceTypeIconTile)),
      const Size.square(40),
    );
  });

  testWidgets('unknown or missing keys show the build icon', (tester) async {
    final build = serviceIconForKey(defaultServiceIconKey);
    await pumpInApp(tester, const ServiceTypeIconTile(iconKey: 'nope'));
    expect(find.byIcon(build), findsOneWidget);
    await pumpInApp(tester, const ServiceTypeIconTile(iconKey: null));
    expect(find.byIcon(build), findsOneWidget);
  });
}
