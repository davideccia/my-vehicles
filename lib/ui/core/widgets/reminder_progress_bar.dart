import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle_service_reminder.dart';
import '../../../domain/reminder_progress.dart';
import '../l10n/l10n.dart';
import '../reminder_texts.dart';
import '../themes/dimens.dart';
import '../themes/typography.dart';
import 'reminder_status_chip.dart';

/// One threshold of a reminder on its way towards the next service: a
/// linear bar filled to [ThresholdProgress.progress] over the distance
/// ("Mancano 1.460 km", "Scaduto di 210 km", "Mancano 40 giorni", "Scaduto
/// da 2 mesi"; weight 600, tabular) and a muted [trailing] text ("Ogni
/// 15.000 km", "Scade il 12/03/2027").
///
/// Fill and distance text follow the threshold's own status: `primary`
/// fill with the `ok` text, the warning colour from 90%, `error` once
/// overdue. The status chip and the "last service" line belong to the card.
class ReminderProgressBar extends StatelessWidget {
  /// Creates the bar of [threshold] with [trailing] at the end of its line.
  const ReminderProgressBar({
    required this.threshold,
    required this.trailing,
    super.key,
  });

  /// The threshold's computed progress.
  final ThresholdProgress threshold;

  /// The muted text after the distance: the interval or the due point.
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = threshold.status;
    final colors = reminderStatusColors(context, status);
    final distance = thresholdDistanceText(context.l10n, threshold);
    final fill = status == ReminderStatus.ok
        ? theme.colorScheme.primary
        : colors.accent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: threshold.progress),
          duration: AppMotion.durationOf(context, AppMotion.gauge),
          curve: AppMotion.standard,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            color: fill,
            semanticsLabel: distance,
            semanticsValue: '${(threshold.progress * 100).round()}%',
          ),
        ),
        // The trailing text moves under the distance when both do not fit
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
              trailing,
              style: AppTextStyles.tabular(theme.textTheme.labelMedium!)
                  .copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}

/// The thresholds of a reminder, km first: one [ReminderProgressBar] each.
///
/// - km only: "Mancano 3.200 km" with "Ogni 15.000 km", as before time
///   thresholds existed;
/// - with a time threshold, its row shows "Scade il 12/03/2027", a km row
///   next to it "Scade a 30.000 km", and a muted line below says how often
///   the reminder repeats ("Ogni 2 anni", "Ogni 15.000 km o 1 anno").
class ReminderThresholds extends StatelessWidget {
  /// Creates the threshold rows of [reminder] at [progress].
  const ReminderThresholds({
    required this.reminder,
    required this.progress,
    super.key,
  });

  /// The reminder shown.
  final VehicleServiceReminder reminder;

  /// Its progress, one entry per threshold.
  final ReminderProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final kmOnly = progress.time == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        for (final threshold in progress.thresholds)
          ReminderProgressBar(
            threshold: threshold,
            trailing: switch (threshold) {
              KmProgress() when kmOnly => reminderEveryText(l10n, reminder),
              KmProgress(:final recommendedOdometer) => l10n.reminderDueAtKm(
                recommendedOdometer,
              ),
              TimeProgress(:final dueDate) => l10n.reminderDueOn(
                context.formatters.date(dueDate),
              ),
            },
          ),
        if (!kmOnly)
          Text(
            reminderEveryText(l10n, reminder),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
