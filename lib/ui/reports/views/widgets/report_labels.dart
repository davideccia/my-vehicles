import 'package:flutter/foundation.dart' show mapEquals;
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/vehicle.dart';
import '../../../../domain/models/vehicle_service_type.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/vehicle_colors.dart';
import '../../../core/widgets/color_dot.dart';

/// How every report section names a vehicle: the short labels of the whole
/// fleet (`vehicleShortLabels`, as the vehicle filter chips), computed once
/// by the Reports screen and provided to the sections below it.
class ReportVehicleLabels extends InheritedWidget {
  /// Provides the labels of [vehicles] to [child].
  ReportVehicleLabels({
    required AppLocalizations l10n,
    required List<Vehicle> vehicles,
    required super.child,
    super.key,
  }) : _labels = vehicleShortLabels(l10n, vehicles);

  final Map<String, String> _labels;

  /// The label of [vehicle] for [context]: its fleet label, or brand and
  /// model when no [ReportVehicleLabels] above knows it.
  static String of(BuildContext context, Vehicle vehicle) =>
      context
          .dependOnInheritedWidgetOfExactType<ReportVehicleLabels>()
          ?._labels[vehicle.id] ??
      vehicleLabel(context.l10n, vehicle, withPlate: false);

  @override
  bool updateShouldNotify(ReportVehicleLabels oldWidget) =>
      !mapEquals(_labels, oldWidget._labels);
}

/// The 12dp ColorDot of [vehicle], leading its report rows and headings.
class VehicleDot extends StatelessWidget {
  /// Creates the dot of [vehicle].
  const VehicleDot(this.vehicle, {super.key});

  /// The vehicle whose colour fills the dot.
  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) =>
      ColorDot(color: parseVehicleColor(vehicle.color));
}

/// The label of [type], or "Tipo sconosciuto" for a service whose type row
/// is missing.
String serviceTypeName(AppLocalizations l10n, VehicleServiceType? type) =>
    type?.label ?? l10n.reportsUnknownType;
