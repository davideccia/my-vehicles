import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/themes/dimens.dart';
import '../report_icons.dart';

/// Shows "Come si calcola il consumo" (`docs/07-design-system.md` §11.6):
/// full-to-full vs estimated, and the missing-refuel limit (`06` §4.5).
/// Opened by the Consumo header's [ConsumptionHelpButton] and by the
/// `EstimatedChip`.
Future<void> showConsumptionHelpDialog(BuildContext context) =>
    showDialog<void>(
      context: context,
      builder: (_) => const ConsumptionHelpDialog(),
    );

/// The consumption explanation dialog; show it with
/// [showConsumptionHelpDialog].
class ConsumptionHelpDialog extends StatelessWidget {
  /// Creates the dialog.
  const ConsumptionHelpDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AlertDialog(
      icon: const Icon(ReportIcons.info),
      title: Text(l10n.reportsConsumptionHelp, textAlign: TextAlign.center),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.reportsConsumptionHelpFull, style: body),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.reportsConsumptionHelpEstimated, style: body),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.reportsConsumptionHelpMissing, style: body),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionOk),
        ),
      ],
    );
  }
}

/// The Consumo header's `info` button (40dp, 20dp glyph, tooltip "Come si
/// calcola il consumo") that opens [showConsumptionHelpDialog].
class ConsumptionHelpButton extends StatelessWidget {
  /// Creates the button.
  const ConsumptionHelpButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => showConsumptionHelpDialog(context),
    iconSize: AppIconSize.dense,
    tooltip: context.l10n.reportsConsumptionHelp,
    icon: const Icon(ReportIcons.info),
  );
}
