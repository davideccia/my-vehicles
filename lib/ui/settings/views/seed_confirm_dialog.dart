import 'package:material_ui/material_ui.dart';

import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/confirm_dialog.dart';

/// Asks to confirm replacing every record with the demo data: "Reset dati
/// demo", confirm "Reimposta" in `error`, cancel "Annulla"
/// (`docs/04-ui.md` §3.6). Opened by the hidden 5-tap gesture on the
/// Settings title (`SecretTapDetector`).
///
/// Pops `true` on Reimposta, `false` on Annulla, `null` when dismissed.
class SeedConfirmDialog extends StatelessWidget {
  const SeedConfirmDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConfirmDialog(
      icon: AppIcons.warning,
      title: l10n.dialogSeedTitle,
      message: l10n.dialogSeedMessage,
      confirmLabel: l10n.actionSeedConfirm,
    );
  }
}

/// Shows [SeedConfirmDialog]; completes with `true` only when the user
/// confirms the reset.
Future<bool?> showSeedConfirmDialog(BuildContext context) => showDialog<bool>(
  context: context,
  builder: (_) => const SeedConfirmDialog(),
);
