import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_service_reminder.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../../domain/reminder_progress.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/vehicle_colors.dart';
import '../../core/widgets/color_dot.dart';
import '../../core/widgets/record_card.dart';
import '../../core/widgets/reminder_progress_bar.dart';
import '../../core/widgets/reminder_status_chip.dart';
import '../../core/widgets/service_type_icon_tile.dart';

/// One reminder in the Promemoria list (`docs/07-design-system.md` §6.4,
/// `docs/04-ui.md` §2.5).
///
/// Type-icon tile, type label (the vehicle name when the type is gone) with
/// the status chip, `ColorDot` + vehicle label with plate; the progress bar
/// with the km left / overdue and the interval; then the last service date
/// when there is one. Overdue cards get an `error` outline.
class ReminderCard extends StatelessWidget {
  /// Creates the card of [reminder] at [progress].
  const ReminderCard({
    required this.reminder,
    required this.progress,
    required this.vehicle,
    required this.serviceType,
    required this.lastServiceDate,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  /// The reminder shown.
  final VehicleServiceReminder reminder;

  /// How far its vehicle has gone towards the next service.
  final ReminderProgress progress;

  /// The reminder's vehicle, null when it no longer exists.
  final Vehicle? vehicle;

  /// The reminder's service type, null when it no longer exists.
  final VehicleServiceType? serviceType;

  /// The date of the last service of this kind, null when unknown.
  final DateTime? lastServiceDate;

  /// Opens the edit form.
  final VoidCallback onEdit;

  /// Asks to delete the reminder.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final status = ReminderStatus.of(progress);
    final lastDate = lastServiceDate;
    return RecordCard(
      leading: ServiceTypeIconTile(iconKey: serviceType?.icon),
      title: _ReminderTitle(
        label: serviceType?.label ?? _vehicleName(l10n, vehicle, reminder),
        status: status,
      ),
      subtitle: _VehicleLine(vehicle: vehicle, reminder: reminder),
      borderColor: status == ReminderStatus.overdue
          ? theme.colorScheme.error
          : null,
      editLabel: l10n.cdEditServiceReminder,
      deleteLabel: l10n.cdDeleteServiceReminder,
      onEdit: onEdit,
      onDelete: onDelete,
      children: [
        ReminderProgressBar(progress: progress, everyKm: reminder.every),
        if (lastDate != null)
          Text(
            '${l10n.reminderLastServicePrefix} ${context.formatters.date(lastDate)}',
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}

/// A reminder in the Manutenzioni supporting pane
/// (`docs/07-design-system.md` §7): the [ReminderCard] header and progress
/// bar without the menu or the last-service line; tapping it calls [onTap]
/// (opens the Promemoria list).
class ReminderSummaryCard extends StatelessWidget {
  /// Creates the summary of [reminder] at [progress].
  const ReminderSummaryCard({
    required this.reminder,
    required this.progress,
    required this.vehicle,
    required this.serviceType,
    required this.onTap,
    super.key,
  });

  /// The reminder shown.
  final VehicleServiceReminder reminder;

  /// How far its vehicle has gone towards the next service.
  final ReminderProgress progress;

  /// The reminder's vehicle, null when it no longer exists.
  final Vehicle? vehicle;

  /// The reminder's service type, null when it no longer exists.
  final VehicleServiceType? serviceType;

  /// Called when the card is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final status = ReminderStatus.of(progress);
    final label = serviceType?.label ?? _vehicleName(l10n, vehicle, reminder);
    return Card(
      shape: status == ReminderStatus.overdue
          ? RoundedRectangleBorder(
              borderRadius: AppRadius.lgAll,
              side: BorderSide(color: theme.colorScheme.error),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Row(
                spacing: AppSpacing.md,
                children: [
                  ServiceTypeIconTile(iconKey: serviceType?.icon),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DefaultTextStyle.merge(
                          style: theme.textTheme.titleMedium,
                          child: _ReminderTitle(label: label, status: status),
                        ),
                        DefaultTextStyle.merge(
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          child: _VehicleLine(
                            vehicle: vehicle,
                            reminder: reminder,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ReminderProgressBar(progress: progress, everyKm: reminder.every),
            ],
          ),
        ),
      ),
    );
  }
}

String _vehicleName(
  AppLocalizations l10n,
  Vehicle? vehicle,
  VehicleServiceReminder reminder,
) => vehicle == null
    ? reminder.vehicleId
    : vehicleLabel(l10n, vehicle, withPlate: false);

/// The type label with the status chip at the end of the line.
class _ReminderTitle extends StatelessWidget {
  const _ReminderTitle({required this.label, required this.status});

  final String label;
  final ReminderStatus status;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.sm,
    children: [
      Expanded(
        child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
      // Large text on a narrow card: the chip gets at most half the line
      // and scales down rather than overflowing.
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerEnd,
          child: ReminderStatusChip(status: status),
        ),
      ),
    ],
  );
}

/// `ColorDot` + "Brand Model (PLATE)", or the raw id and `#4CAF50` for a
/// deleted vehicle.
class _VehicleLine extends StatelessWidget {
  const _VehicleLine({required this.vehicle, required this.reminder});

  final Vehicle? vehicle;
  final VehicleServiceReminder reminder;

  @override
  Widget build(BuildContext context) {
    final vehicle = this.vehicle;
    return Row(
      spacing: AppSpacing.xs + AppSpacing.xxs,
      children: [
        ColorDot(color: parseVehicleColor(vehicle?.color), size: 10),
        Flexible(
          child: Text(
            vehicle == null
                ? reminder.vehicleId
                : vehicleLabel(context.l10n, vehicle),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
