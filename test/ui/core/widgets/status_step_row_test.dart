import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/themes/status_colors.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/status_step_row.dart';
import 'package:my_vehicles/ui/core/widgets/step_progress.dart';

import 'widget_test_app.dart';

void main() {
  const label = 'Verifica connessione al server';

  testWidgets('running: spinner and "In corso" state', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      const StatusStepRow(label: label, status: StepRunning()),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(StatusStepRow)),
      isSemantics(label: label, value: 'In corso'),
    );
    handle.dispose();
  });

  testWidgets('success: ok check icon, detail and "Completato" state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      StatusStepRow.fromStep(
        const ProgressStep(
          label: 'Caricamento dati',
          status: StepSuccess(),
          detail: '87 record aggiornati',
        ),
      ),
    );

    final icon = tester.widget<Icon>(find.byIcon(AppIcons.statusOk));
    expect(icon.color, StatusColors.light.ok);
    expect(find.text('87 record aggiornati'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      tester.getSemantics(find.byType(StatusStepRow)),
      isSemantics(
        label: 'Caricamento dati\n87 record aggiornati',
        value: 'Completato',
      ),
    );
    handle.dispose();
  });

  testWidgets('error: error icon, message in error and "Non riuscito"', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      const StatusStepRow(label: label, status: StepError('Timeout')),
    );

    final error = AppTheme.light().colorScheme.error;
    expect(tester.widget<Icon>(find.byIcon(AppIcons.statusError)).color, error);
    expect(tester.widget<Text>(find.text('Timeout')).style?.color, error);
    expect(
      tester.getSemantics(find.byType(StatusStepRow)),
      isSemantics(label: '$label\nTimeout', value: 'Non riuscito'),
    );
    handle.dispose();
  });
}
