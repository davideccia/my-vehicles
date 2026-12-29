import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/themes/dimens.dart';
import '../report_icons.dart';

/// The neutral "Stimato" chip of a naive consumption figure
/// (`docs/07-design-system.md` §11.6): 24dp outlined, radius 8, `info` 16 +
/// the label in `labelMedium onSurfaceVariant`, in a 48dp touch target.
/// Tapping it opens the consumption help (pass
/// `() => showConsumptionHelpDialog(context)`). Not a warning colour: an
/// estimate is not a fault.
class EstimatedChip extends StatelessWidget {
  /// Creates the chip.
  const EstimatedChip({required this.onPressed, super.key});

  /// The height of the outlined chip inside its touch target.
  static const double height = 24;

  /// Called on tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    return Semantics(
      button: true,
      hint: l10n.reportsConsumptionHelp,
      child: Tooltip(
        message: l10n.reportsConsumptionHelp,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadius.smAll,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Container(
                constraints: const BoxConstraints(minHeight: height),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outline),
                  borderRadius: AppRadius.smAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      ReportIcons.info,
                      size: AppIconSize.small,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      l10n.reportsEstimated,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
