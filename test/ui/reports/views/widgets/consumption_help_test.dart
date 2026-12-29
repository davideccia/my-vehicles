import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/reports/views/widgets/consumption_help.dart';
import 'package:my_vehicles/ui/reports/views/widgets/estimated_chip.dart';

import '../../../core/widgets/widget_test_app.dart';

void main() {
  testWidgets('the help button opens the explanation; OK closes it', (
    tester,
  ) async {
    await pumpInApp(tester, const ConsumptionHelpButton());
    expect(find.byTooltip('Come si calcola il consumo'), findsOneWidget);
    await tester.tap(find.byType(ConsumptionHelpButton));
    await tester.pumpAndSettle();
    expect(find.byType(ConsumptionHelpDialog), findsOneWidget);
    expect(find.textContaining('Da pieno a pieno.'), findsOneWidget);
    expect(find.textContaining('Stimato.'), findsOneWidget);
    expect(
      find.textContaining('Un rifornimento non registrato'),
      findsOneWidget,
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(ConsumptionHelpDialog), findsNothing);
  });

  testWidgets('the dialog is translated', (tester) async {
    await pumpInApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showConsumptionHelpDialog(context),
          child: const Text('open'),
        ),
      ),
      locale: const Locale('en'),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('How fuel economy is calculated'), findsOneWidget);
    expect(find.textContaining('Full to full.'), findsOneWidget);
  });

  testWidgets('EstimatedChip: labelled, 48dp target, opens the help', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpInApp(tester, EstimatedChip(onPressed: () => taps++));
    expect(find.text('Stimato'), findsOneWidget);
    expect(tester.getSize(find.byType(EstimatedChip)).height, 48);
    expect(
      tester.getSemantics(find.byType(EstimatedChip)),
      isSemantics(
        label: 'Stimato',
        hint: 'Come si calcola il consumo',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byType(EstimatedChip));
    expect(taps, 1);
    handle.dispose();
  });
}
