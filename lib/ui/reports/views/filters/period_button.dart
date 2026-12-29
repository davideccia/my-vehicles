import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_period.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../report_icons.dart';
import 'report_period_labels.dart';

/// The period selector button (`docs/07-design-system.md` §11.1): an
/// outlined field-like button at least 56dp high, radius 12, with
/// `date_range`, the [period]'s name over its resolved [bounds]
/// (`dd/MM/yyyy – dd/MM/yyyy`, Nessun dato when null) and `expand_more`.
///
/// It fills the width it is given; at large text scales the lines wrap and
/// the button grows.
class PeriodButton extends StatelessWidget {
  /// Creates the button for [period] showing [bounds].
  const PeriodButton({
    required this.period,
    required this.bounds,
    required this.onPressed,
    super.key,
  });

  /// The minimum height.
  static const double minHeight = 56;

  /// The selected period.
  final ReportPeriod period;

  /// The day range to show: the effective range for All time, null when
  /// there is none.
  final PeriodBounds? bounds;

  /// Opens the period picker.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = period.label(l10n);
    final range = periodRangeLabel(l10n, context.formatters, bounds);
    return Semantics(
      label: l10n.reportsPeriodButtonSemantics(name, range),
      excludeSemantics: true,
      button: true,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, minHeight),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.xs,
          ),
          alignment: AlignmentDirectional.centerStart,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        ),
        child: Row(
          children: [
            Icon(
              ReportIcons.period,
              size: AppIconSize.dense,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    range,
                    style: AppTextStyles.tabular(theme.textTheme.bodySmall!)
                        .copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Icon(ReportIcons.expand, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
