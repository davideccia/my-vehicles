import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/widgets/empty_state.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('shows icon and message, no button without an action', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const EmptyState(
        icon: AppIcons.refuels,
        message: 'Nessun rifornimento aggiunto',
      ),
    );

    expect(find.text('Nessun rifornimento aggiunto'), findsOneWidget);
    expect(find.byIcon(AppIcons.refuels), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('the tonal add button calls onAction', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      EmptyState(
        icon: AppIcons.refuels,
        message: 'Nessun rifornimento aggiunto',
        actionLabel: 'Aggiungi rifornimento',
        onAction: () => taps++,
      ),
    );

    await tester.tap(find.text('Aggiungi rifornimento'));
    expect(taps, 1);
    expect(find.byIcon(AppIcons.add), findsOneWidget);
  });

  testWidgets('first run: illustration replaces the circle', (tester) async {
    await pumpInApp(
      tester,
      EmptyState(
        icon: AppIcons.vehicles,
        message: 'Nessun veicolo aggiunto',
        actionLabel: 'Aggiungi veicolo',
        onAction: () {},
        primaryAction: true,
        illustration: const Text('brand'),
      ),
    );

    expect(find.text('brand'), findsOneWidget);
    expect(find.byIcon(AppIcons.vehicles), findsNothing);
    expect(find.text('Aggiungi veicolo'), findsOneWidget);
  });
}
