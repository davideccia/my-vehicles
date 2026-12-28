import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/themes/typography.dart';
import '../../core/vehicle_colors.dart';
import '../../core/widgets/record_card.dart';
import '../../core/widgets/vehicle_avatar.dart';
import 'vehicle_form.dart';

/// A vehicle's record card (`docs/07-design-system.md` §6.2): avatar in the
/// vehicle colour, `Brand Model`, then plate tag · year · fuel type, and a
/// stat strip with the current odometer (or `—`), the refuel count and the
/// service count.
///
/// Tapping the card edits the vehicle; its `⋮` menu offers Modifica and
/// Elimina ([onDelete] only reports the choice, the screen confirms).
class VehicleCard extends StatelessWidget {
  /// Creates the card of [vehicle].
  const VehicleCard({
    required this.vehicle,
    required this.currentOdometer,
    required this.refuelCount,
    required this.serviceCount,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  /// The vehicle shown.
  final Vehicle vehicle;

  /// The highest recorded odometer, or null when none (shown as `—`).
  final int? currentOdometer;

  /// The number of refuels of [vehicle].
  final int refuelCount;

  /// The number of services of [vehicle].
  final int serviceCount;

  /// Called when the card or the menu's Modifica is tapped.
  final VoidCallback onEdit;

  /// Called when the menu's Elimina is tapped.
  final VoidCallback onDelete;

  /// Shown in place of the odometer when no record has one.
  static const missingValue = '—';

  @override
  Widget build(BuildContext context) {
    final formatters = context.formatters;
    final l10n = context.l10n;
    final odometer = currentOdometer;
    return RecordCard(
      leading: VehicleAvatar(colorHex: vehicle.color),
      title: Text(vehicleLabel(l10n, vehicle, withPlate: false)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        // Year and fuel type move under the plate when both do not fit
        // (large text, narrow grid columns).
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _PlateTag(plate: vehicle.plateNumber),
            Text(
              '${vehicle.year} · ${fuelTypeLabel(l10n, vehicle.fuelType)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      editLabel: l10n.cdEditVehicle,
      deleteLabel: l10n.cdDeleteVehicle,
      onEdit: onEdit,
      onDelete: onDelete,
      children: [
        _StatStrip(
          stats: [
            (
              odometer == null ? missingValue : formatters.km(odometer),
              l10n.reminderOdometerCurrent,
            ),
            (
              formatters.distance(refuelCount),
              l10n.settingsBackupStatsLabelRefuels,
            ),
            (
              formatters.distance(serviceCount),
              l10n.settingsBackupStatsLabelServices,
            ),
          ],
        ),
      ],
    );
  }
}

/// The plate in an outlined tag: radius 8, `labelMedium`, letter-spacing 1.
class _PlateTag extends StatelessWidget {
  const _PlateTag({required this.plate});

  final String plate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm - AppSpacing.xxs,
        vertical: AppSpacing.xxs / 2,
      ),
      decoration: BoxDecoration(
        borderRadius: AppRadius.smAll,
        border: Border.all(color: scheme.outline),
      ),
      child: Text(
        plate,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelMedium?.copyWith(
          letterSpacing: 1,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Equal-width stats on a `surfaceContainer` strip (radius 12), split by
/// vertical dividers: value (600, tabular) over label (`labelMedium`).
class _StatStrip extends StatelessWidget {
  const _StatStrip({required this.stats});

  /// `(value, label)` pairs.
  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (final (index, (value, label)) in stats.indexed) ...[
                if (index > 0) const VerticalDivider(width: 1),
                Expanded(
                  child: MergeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              value,
                              style: AppTextStyles.figureMedium,
                              maxLines: 1,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(label, style: labelStyle, maxLines: 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
