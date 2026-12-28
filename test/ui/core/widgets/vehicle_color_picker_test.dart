import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/widgets/vehicle_color_picker.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('shows the 9 palette swatches as a radio group', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      VehicleColorPicker(selected: '#FF0000', onChanged: (_) {}),
    );

    expect(find.text('Colore'), findsOneWidget);
    for (final name in [
      'Bianco',
      'Rosso',
      'Blu',
      'Verde',
      'Giallo',
      'Marrone',
      'Arancione',
      'Rosa',
      'Viola',
    ]) {
      expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
    }
    expect(
      tester.getSemantics(find.bySemanticsLabel('Rosso')),
      isSemantics(
        label: 'Rosso',
        isChecked: true,
        hasCheckedState: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Blu')),
      isSemantics(
        label: 'Blu',
        isChecked: false,
        hasCheckedState: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(find.byIcon(AppIcons.check), findsOneWidget);
    handle.dispose();
  });

  testWidgets('tapping a swatch reports its hex', (tester) async {
    String? picked;
    await pumpInApp(
      tester,
      VehicleColorPicker(selected: '#FFFFFF', onChanged: (c) => picked = c),
    );
    await tester.tap(find.bySemanticsLabel('Verde'));
    expect(picked, '#008000');
  });

  testWidgets('selection ignores letter case', (tester) async {
    await pumpInApp(
      tester,
      VehicleColorPicker(selected: '#ffa500', onChanged: (_) {}),
    );
    expect(find.bySemanticsLabel('Colore personalizzato'), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Arancione')),
      isSemantics(label: 'Arancione', isChecked: true, hasCheckedState: true),
    );
  });

  testWidgets('a colour outside the palette shows as a selected custom '
      'swatch', (tester) async {
    await pumpInApp(
      tester,
      VehicleColorPicker(selected: '#2196F3', onChanged: (_) {}),
    );
    expect(find.bySemanticsLabel('Colore personalizzato'), findsOneWidget);
    expect(find.byIcon(AppIcons.check), findsOneWidget);
  });

  testWidgets('swatches are 48dp touch targets', (tester) async {
    await pumpInApp(
      tester,
      VehicleColorPicker(selected: '#FFFFFF', onChanged: (_) {}),
    );
    expect(
      tester.getSize(find.bySemanticsLabel('Bianco')),
      const Size.square(48),
    );
  });
}
