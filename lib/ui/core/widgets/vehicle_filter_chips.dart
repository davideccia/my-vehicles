import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import '../vehicle_colors.dart';
import 'color_dot.dart';

/// The "all vehicles / one vehicle" filter of the Refuels, Services and
/// Reminders lists as a row of single-choice filter chips
/// (`docs/07-design-system.md` §6.8, decision 4; the Kotlin vehicle
/// `LabeledDropdown`).
///
/// The first chip, "Tutti i veicoli", selects null; then one chip per
/// vehicle with its 12dp `ColorDot` and short label, plus the plate only
/// when another vehicle has the same brand and model. On compact windows
/// the row scrolls horizontally; from 600dp it wraps.
class VehicleFilterChips extends StatelessWidget {
  /// Creates the filter over [vehicles] with [selectedVehicleId] chosen.
  const VehicleFilterChips({
    required this.vehicles,
    required this.selectedVehicleId,
    required this.onSelected,
    super.key,
  });

  /// Window width from which the chips wrap instead of scrolling.
  static const double wrapBreakpoint = AppBreakpoints.medium;

  /// The vehicles to offer, in display order.
  final List<Vehicle> vehicles;

  /// The id of the filtered vehicle, or null for all vehicles.
  final String? selectedVehicleId;

  /// Called with the chosen vehicle id, or null for all vehicles.
  final ValueChanged<String?> onSelected;

  /// The chip label of each vehicle: brand and model, with the plate when
  /// two vehicles share them.
  static Map<String, String> labelsFor(
    AppLocalizations l10n,
    List<Vehicle> vehicles,
  ) {
    final counts = <(String, String), int>{};
    for (final v in vehicles) {
      counts.update((v.brand, v.model), (n) => n + 1, ifAbsent: () => 1);
    }
    return {
      for (final v in vehicles)
        v.id: vehicleLabel(l10n, v, withPlate: counts[(v.brand, v.model)]! > 1),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = labelsFor(l10n, vehicles);
    final chips = [
      FilterChip(
        label: Text(l10n.reminderFilterAllVehicles),
        selected: selectedVehicleId == null,
        onSelected: (_) => onSelected(null),
      ),
      for (final v in vehicles)
        FilterChip(
          avatar: ColorDot(color: parseVehicleColor(v.color)),
          label: Text(labels[v.id]!),
          selected: selectedVehicleId == v.id,
          onSelected: (_) => onSelected(v.id),
        ),
    ];
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
    if (MediaQuery.sizeOf(context).width >= wrapBreakpoint) {
      return Padding(
        padding: padding,
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: chips,
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(spacing: AppSpacing.sm, children: chips),
    );
  }
}
