import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import '../vehicle_colors.dart';
import 'color_dot.dart';

/// A record's vehicle on one line: a [ColorDot] in its colour and its
/// label, ellipsized (`docs/07-design-system.md` §6.2).
///
/// A deleted vehicle ([vehicle] null) shows its raw [vehicleId] on the
/// fallback colour `#4CAF50` (`docs/04-ui.md` §2).
class VehicleNameLine extends StatelessWidget {
  /// Creates the line of [vehicle], whose id is [vehicleId].
  const VehicleNameLine({
    required this.vehicle,
    required this.vehicleId,
    this.withPlate = false,
    super.key,
  });

  /// The record's vehicle, null when it no longer exists.
  final Vehicle? vehicle;

  /// The record's vehicle id, shown when [vehicle] is gone.
  final String vehicleId;

  /// Whether the label ends with the plate: `Brand Model (PLATE)`.
  final bool withPlate;

  /// The label of [vehicle], or [vehicleId] when it no longer exists.
  static String nameOf(
    AppLocalizations l10n,
    Vehicle? vehicle,
    String vehicleId, {
    bool withPlate = false,
  }) => vehicle == null
      ? vehicleId
      : vehicleLabel(l10n, vehicle, withPlate: withPlate);

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.sm,
    children: [
      ColorDot(color: parseVehicleColor(vehicle?.color)),
      Flexible(
        child: Text(
          nameOf(context.l10n, vehicle, vehicleId, withPlate: withPlate),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
