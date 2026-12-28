import 'package:material_ui/material_ui.dart';

import '../app_icons.dart';
import '../l10n/l10n.dart';
import 'confirm_dialog.dart';

/// Asks to confirm deleting a record: "Conferma eliminazione", confirm
/// "Elimina" in `error`, cancel "Annulla" (`docs/04-ui.md` §3.6).
///
/// Pops `true` on Elimina, `false` on Annulla, `null` when dismissed.
class DeleteConfirmationDialog extends StatelessWidget {
  const DeleteConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConfirmDialog(
      icon: AppIcons.delete,
      title: l10n.dialogDeleteTitle,
      message: l10n.dialogDeleteMessage,
      confirmLabel: l10n.actionDelete,
    );
  }
}

/// Shows [DeleteConfirmationDialog]; completes with `true` only when the user
/// confirms the deletion.
Future<bool?> showDeleteConfirmationDialog(BuildContext context) =>
    showDialog<bool>(
      context: context,
      builder: (_) => const DeleteConfirmationDialog(),
    );
