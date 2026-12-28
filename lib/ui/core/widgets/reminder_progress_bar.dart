import 'package:material_ui/material_ui.dart';

import '../../../domain/reminder_progress.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import '../themes/typography.dart';
import 'reminder_status_chip.dart';

/// A reminder's way towards its next service
/// (`docs/07-design-system.md` §6.4): a linear bar filled to
/// [ReminderProgress.progress] over "Mancano 1.460 km" / "Scaduto di
/// 210 km" (weight 600, tabular) and "Ogni 15.000 km".
///
/// Fill and distance text follow [ReminderStatus.of]: `primary` fill with
/// the `ok` text, the warning colour from 90%, `error` once overdue. The
/// status chip and the "last service" line belong to the card.
class ReminderProgressBar extends StatelessWidget {
  /// Creates the bar for [progress] of a reminder every [everyKm] km.
  const ReminderProgressBar({
    required this.progress,
    required this.everyKm,
    super.key,
  });

  /// The reminder's computed progress.
  final ReminderProgress progress;

  /// The reminder's interval in km.
  final int everyKm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final status = ReminderStatus.of(progress);
    final colors = reminderStatusColors(context, status);
    final distance = progress.isOverdue
        ? l10n.reminderOverdueBy(progress.overdueByKm)
        : l10n.reminderRemaining(progress.remainingKm);
    final fill = status == ReminderStatus.ok
        ? theme.colorScheme.primary
        : colors.accent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: progress.progress),
          duration: AppMotion.durationOf(context, AppMotion.gauge),
          curve: AppMotion.standard,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            color: fill,
            semanticsLabel: distance,
            semanticsValue: '${(progress.progress * 100).round()}%',
          ),
        ),
        // The interval moves under the distance when both do not fit
        // (large text).
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: AppSpacing.sm,
          children: [
            Text(
              distance,
              style: AppTextStyles.figureSmall.copyWith(color: colors.accent),
            ),
            Text(
              l10n.reminderEveryKm(everyKm),
              style: AppTextStyles.tabular(theme.textTheme.labelMedium!)
                  .copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}
