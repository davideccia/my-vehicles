import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/toggle_row.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('tapping the row label toggles', (tester) async {
    final changes = <bool>[];
    await pumpInApp(
      tester,
      ToggleRow(
        label: 'Livello serbatoio',
        value: false,
        onChanged: changes.add,
      ),
    );

    await tester.tap(find.text('Livello serbatoio'));
    expect(changes, [true]);
  });

  testWidgets('tapping the switch toggles off', (tester) async {
    final changes = <bool>[];
    await pumpInApp(
      tester,
      ToggleRow(
        label: 'Livello serbatoio',
        value: true,
        onChanged: changes.add,
      ),
    );

    await tester.tap(find.byType(Switch));
    expect(changes, [false]);
  });

  testWidgets('disabled: taps do nothing', (tester) async {
    final changes = <bool>[];
    await pumpInApp(
      tester,
      ToggleRow(
        label: 'Livello serbatoio',
        value: false,
        onChanged: changes.add,
        enabled: false,
      ),
    );

    await tester.tap(find.text('Livello serbatoio'));
    await tester.tap(find.byType(Switch));
    expect(changes, isEmpty);
  });

  testWidgets('is one 48dp+ switch with the label in semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      ToggleRow(label: 'Livello serbatoio', value: true, onChanged: (_) {}),
    );

    expect(
      tester.getSize(find.byType(ToggleRow)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSemantics(find.byType(ToggleRow)),
      isSemantics(
        label: 'Livello serbatoio',
        hasToggledState: true,
        isToggled: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}
