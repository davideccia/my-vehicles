import 'package:material_ui/material_ui.dart';

import '../../../domain/reminder_progress.dart';
import '../app_icons.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import '../themes/status_colors.dart';

/// The colours of a [ReminderStatus] in the current theme: `accent` for the
/// progress fill and the distance text, `container`/`onContainer` for the
/// chip.
typedef ReminderStatusColors = ({
  Color accent,
  Color container,
  Color onContainer,
});

/// The colours of [status] in [context]'s theme: `primary`/`ok` for OK,
/// the warning palette when due soon, the error palette when overdue.
ReminderStatusColors reminderStatusColors(
  BuildContext context,
  ReminderStatus status,
) {
  final scheme = Theme.of(context).colorScheme;
  final statusColors = StatusColors.of(context);
  return switch (status) {
    ReminderStatus.ok => (
      accent: statusColors.ok,
      container: statusColors.okContainer,
      onContainer: statusColors.onOkContainer,
    ),
    ReminderStatus.dueSoon => (
      accent: statusColors.warning,
      container: statusColors.warningContainer,
      onContainer: statusColors.onWarningContainer,
    ),
    ReminderStatus.overdue => (
      accent: scheme.error,
      container: scheme.errorContainer,
      onContainer: scheme.onErrorContainer,
    ),
  };
}

/// The glyph of [status] (drawn filled), from `AppIcons`.
IconData reminderStatusIcon(ReminderStatus status) => switch (status) {
  ReminderStatus.ok => AppIcons.statusOk,
  ReminderStatus.dueSoon => AppIcons.statusDueSoon,
  ReminderStatus.overdue => AppIcons.statusOverdue,
};

/// The chip at the end of a reminder card's title line: `schedule` "In
/// scadenza" on `warningContainer`, or `error` "Scaduto" on
/// `errorContainer`. Shows nothing for [ReminderStatus.ok] (the green
/// distance text says it), so status is always icon plus text.
class ReminderStatusChip extends StatelessWidget {
  /// Creates the chip for [status].
  const ReminderStatusChip({required this.status, super.key});

  /// The chip's icon size.
  static const double iconSize = 16;

  /// The reminder's status.
  final ReminderStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (status) {
      ReminderStatus.ok => null,
      ReminderStatus.dueSoon => l10n.reminderDueSoon,
      ReminderStatus.overdue => l10n.reminderOverdueBadge,
    };
    if (label == null) return const SizedBox.shrink();
    final colors = reminderStatusColors(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: colors.container,
        borderRadius: AppRadius.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Icon(
            reminderStatusIcon(status),
            size: iconSize,
            fill: 1,
            color: colors.onContainer,
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: colors.onContainer),
          ),
        ],
      ),
    );
  }
}
