import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/settings/views/restore_confirm_dialog.dart';
import 'package:my_vehicles/ui/settings/views/seed_confirm_dialog.dart';

import '../../core/widgets/dialog_test_app.dart';

void main() {
  group('RestoreConfirmDialog', () {
    testWidgets('shows the warning and confirms with a filled button', (
      tester,
    ) async {
      final launcher = await pumpDialogLauncher(
        tester,
        showRestoreConfirmDialog,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.textContaining('non è reversibile'), findsOneWidget);
      final confirm = find.widgetWithText(FilledButton, 'Ripristina dati');
      expect(confirm, findsOneWidget);
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(launcher.result(), isTrue);
    });

    testWidgets('Annulla returns false', (tester) async {
      final launcher = await pumpDialogLauncher(
        tester,
        showRestoreConfirmDialog,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      expect(launcher.result(), isFalse);
    });
  });

  group('SeedConfirmDialog', () {
    testWidgets('Reimposta confirms', (tester) async {
      final launcher = await pumpDialogLauncher(tester, showSeedConfirmDialog);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Reset dati demo'), findsOneWidget);
      await tester.tap(find.text('Reimposta'));
      await tester.pumpAndSettle();

      expect(launcher.result(), isTrue);
    });

    testWidgets('Annulla returns false', (tester) async {
      final launcher = await pumpDialogLauncher(tester, showSeedConfirmDialog);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      expect(launcher.result(), isFalse);
    });
  });
}
