import 'package:material_ui/material_ui.dart';

import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/confirm_dialog.dart';

/// Asks to confirm a restore from the backup server, which deletes and
/// replaces every local record: title and confirm "Ripristina dati", cancel
/// "Annulla" (`docs/03-backup-settings-i18n.md` §1.7).
///
/// Pops `true` on confirm, `false` on Annulla, `null` when dismissed. The
/// caller starts the restore after the dialog has closed.
class RestoreConfirmDialog extends StatelessWidget {
  const RestoreConfirmDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConfirmDialog(
      icon: AppIcons.restore,
      title: l10n.settingsRestoreDialogTitle,
      message: l10n.settingsRestoreConfirmMessage,
      confirmLabel: l10n.settingsRestoreRun,
      confirmStyle: ConfirmStyle.filled,
    );
  }
}

/// Shows [RestoreConfirmDialog]; completes with `true` only when the user
/// confirms the restore.
Future<bool?> showRestoreConfirmDialog(BuildContext context) =>
    showDialog<bool>(
      context: context,
      builder: (_) => const RestoreConfirmDialog(),
    );
