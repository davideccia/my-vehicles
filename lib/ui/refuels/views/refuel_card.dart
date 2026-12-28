import 'package:material_ui/material_ui.dart';

import '../../../domain/formatters.dart';
import '../../../domain/models/fuel_unit.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_refuel.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/widgets/record_card.dart';
import '../../core/widgets/tank_gauge.dart';
import '../../core/widgets/vehicle_avatar.dart';

/// One refuel in the Rifornimenti list (`docs/07-design-system.md` §6.2).
///
/// Header: the vehicle's avatar, its [vehicleLabel] over
/// `date · odometer`, the total price over the quantity in the vehicle's
/// unit. Under it the place (when set) and the [TankGauge] (only when the
/// refuel has a tank level). A refuel of a deleted vehicle ([vehicle] null)
/// falls back to the raw vehicle id, colour `#4CAF50` and unit "L"
/// (`docs/04-ui.md` §2).
class RefuelCard extends StatelessWidget {
  /// Creates the card of [refuel].
  const RefuelCard({
    required this.refuel,
    required this.vehicle,
    required this.vehicleLabel,
    required this.formatters,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  /// The refuel shown.
  final VehicleRefuel refuel;

  /// The refuel's vehicle, or null when it no longer exists.
  final Vehicle? vehicle;

  /// The vehicle's short label; null falls back to the raw vehicle id.
  final String? vehicleLabel;

  /// The display formats of the app locale.
  final Formatters formatters;

  /// Opens the edit form.
  final VoidCallback onEdit;

  /// Asks to delete the refuel.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final unit = (vehicle?.fuelUnit ?? FuelUnit.liters).physicalUnit;
    final odometer = refuel.odometer;
    final place = refuel.place;
    final tank = refuel.tankStatus;
    return RecordCard(
      leading: VehicleAvatar(colorHex: vehicle?.color),
      title: Text(vehicleLabel ?? refuel.vehicleId),
      subtitle: Text(
        [
          formatters.date(refuel.date),
          if (odometer != null) formatters.km(odometer),
        ].join(' · '),
      ),
      figure: formatters.money(refuel.totalPrice),
      secondaryFigure: '${formatters.decimal2(refuel.liters)} $unit',
      editLabel: context.l10n.cdEditRefuel,
      onEdit: onEdit,
      onDelete: onDelete,
      children: [
        if (place != null && place.isNotEmpty)
          Row(
            children: [
              Icon(AppIcons.place, size: TankGauge.iconSize, color: muted),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  place,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        if (tank != null) TankGauge(level: tank),
      ],
    );
  }
}
