import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/delete_confirmation_dialog.dart';
import 'package:my_vehicles/ui/core/widgets/restore_confirm_dialog.dart';
import 'package:my_vehicles/ui/core/widgets/seed_confirm_dialog.dart';

import 'dialog_test_app.dart';

void main() {
  group('DeleteConfirmationDialog', () {
    // Port of Kotlin DeleteConfirmationDialogTest.
    testWidgets('Elimina confirms', (tester) async {
      final launcher = await pumpDialogLauncher(
        tester,
        showDeleteConfirmationDialog,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Conferma eliminazione'), findsOneWidget);
      expect(
        find.textContaining('Sei sicuro di voler eliminare'),
        findsOneWidget,
      );
      await tester.tap(find.text('Elimina'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(launcher.result(), isTrue);
    });

    testWidgets('Annulla dismisses without confirming', (tester) async {
      final launcher = await pumpDialogLauncher(
        tester,
        showDeleteConfirmationDialog,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(launcher.result(), isFalse);
    });

    testWidgets('barrier tap dismisses with null', (tester) async {
      final launcher = await pumpDialogLauncher(
        tester,
        showDeleteConfirmationDialog,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(launcher.completed(), isTrue);
      expect(launcher.result(), isNull);
    });

    testWidgets('confirm button uses the error colour', (tester) async {
      await pumpDialogLauncher(tester, showDeleteConfirmationDialog);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(AlertDialog));
      final error = Theme.of(context).colorScheme.error;
      final label = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Elimina'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(label.style.color, error);
    });
  });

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
