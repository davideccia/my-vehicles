/// The vehicle and service type selects shared by the record forms
/// (`docs/07-design-system.md` §6.6).
library;

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../l10n/l10n.dart';
import '../service_icons.dart';
import '../vehicle_colors.dart';
import 'color_dot.dart';
import 'labeled_dropdown.dart';

/// The vehicle a new record's form starts on: [preferred] (e.g. the
/// screen's vehicle filter) when it is one of [vehicles], else the first
/// vehicle, else `''`.
String initialVehicleId(List<Vehicle> vehicles, String? preferred) =>
    vehicles.any((v) => v.id == preferred)
    ? preferred!
    : vehicles.firstOrNull?.id ?? '';

/// The vehicle select of the record forms: `Brand Model
/// (PLATE)` entries led by the vehicle's 12dp colour dot.
class VehicleDropdown extends StatelessWidget {
  /// Creates the select over [vehicles] with [selectedId] chosen.
  const VehicleDropdown({
    required this.vehicles,
    required this.selectedId,
    required this.onSelected,
    this.errorText,
    super.key,
  });

  /// The choices, in menu order.
  final List<Vehicle> vehicles;

  /// The selected vehicle's id, or empty for none.
  final String selectedId;

  /// Called with the chosen vehicle's id.
  final ValueChanged<String> onSelected;

  /// The error under the field, or null when valid.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LabeledDropdown<String>(
      label: l10n.labelVehicle,
      selected: selectedId,
      isError: errorText != null,
      errorText: errorText,
      options: [
        for (final v in vehicles)
          DropdownOption(
            value: v.id,
            label: vehicleLabel(l10n, v),
            leading: ColorDot(color: parseVehicleColor(v.color)),
          ),
      ],
      onSelected: onSelected,
    );
  }
}

/// The service type select of the record forms: entries led
/// by the type's icon.
class ServiceTypeDropdown extends StatelessWidget {
  /// Creates the select over [serviceTypes] with [selectedId] chosen.
  const ServiceTypeDropdown({
    required this.serviceTypes,
    required this.selectedId,
    required this.onSelected,
    this.errorText,
    super.key,
  });

  /// The size of the leading icons.
  static const double iconSize = 20;

  /// The choices, in menu order.
  final List<VehicleServiceType> serviceTypes;

  /// The selected type's id, or empty for none.
  final String selectedId;

  /// Called with the chosen type's id.
  final ValueChanged<String> onSelected;

  /// The error under the field, or null when valid.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return LabeledDropdown<String>(
      label: context.l10n.labelServiceType,
      selected: selectedId,
      isError: errorText != null,
      errorText: errorText,
      options: [
        for (final type in serviceTypes)
          DropdownOption(
            value: type.id,
            label: type.label,
            leading: Icon(serviceIconForKey(type.icon), size: iconSize),
          ),
      ],
      onSelected: onSelected,
    );
  }
}
