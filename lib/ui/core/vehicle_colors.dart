/// Presentation helpers for vehicle colours.
///
/// A vehicle's colour is user data stored as a `#RRGGBB` string
/// (`Vehicle.color`, also in backups). These helpers turn it into a [Color]
/// without ever throwing, pick a readable foreground for it and give the
/// predefined swatches their localized names.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/vehicle.dart';
import '../../domain/models/vehicle_color_palette.dart';
import 'l10n/l10n.dart';

/// The colour shown when a stored colour is missing or malformed, and for
/// records whose vehicle no longer exists: `#4CAF50`, the entity default
/// ([Vehicle.defaultColor]).
const Color vehicleColorFallback = Color(0xFF4CAF50);

final RegExp _hexColor = RegExp(r'^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$');

/// Parses a stored vehicle colour, returning [fallback] when [hex] is null
/// or malformed.
///
/// Accepts `#RRGGBB` and `#AARRGGBB` in any letter case, as Android's
/// `Color.parseColor` did for the Kotlin app. Stored values can be corrupt
/// (an old migration, a hand-edited backup), so this never throws.
Color parseVehicleColor(String? hex, {Color fallback = vehicleColorFallback}) {
  if (hex == null || !_hexColor.hasMatch(hex)) return fallback;
  final value = int.parse(hex.substring(1), radix: 16);
  return Color(hex.length == 7 ? 0xFF000000 | value : value);
}

/// Formats [color] as the stored `#RRGGBB` form, upper case, alpha dropped.
String vehicleColorToHex(Color color) {
  final rgb = color.toARGB32() & 0x00FFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// The foreground to draw on top of a vehicle colour: black on light
/// colours (relative luminance above 0.5, e.g. white and yellow), white
/// otherwise.
///
/// The colour is arbitrary user data, so a fixed tint would vanish on part
/// of the palette.
Color contentColorForVehicleColor(Color color) =>
    color.computeLuminance() > 0.5 ? Colors.black : Colors.white;

/// The localized name of a predefined swatch in [kVehicleColorPalette], for
/// screen readers, or null when [hex] is not one of them.
///
/// Matching ignores letter case.
String? vehicleColorName(AppLocalizations l10n, String hex) =>
    switch (hex.toUpperCase()) {
      '#FFFFFF' => l10n.colorWhite,
      '#FF0000' => l10n.colorRed,
      '#0000FF' => l10n.colorBlue,
      '#008000' => l10n.colorGreen,
      '#FFFF00' => l10n.colorYellow,
      '#A52A2A' => l10n.colorBrown,
      '#FFA500' => l10n.colorOrange,
      '#FFC0CB' => l10n.colorPink,
      '#800080' => l10n.colorPurple,
      _ => null,
    };

/// The picker label of [vehicle]: `Brand Model (PLATE)`, or `Brand Model`
/// when [withPlate] is false (rows that show the plate elsewhere).
String vehicleLabel(
  AppLocalizations l10n,
  Vehicle vehicle, {
  bool withPlate = true,
}) => withPlate
    ? l10n.vehicleLabelWithPlate(
        vehicle.brand,
        vehicle.model,
        vehicle.plateNumber,
      )
    : l10n.vehicleLabel(vehicle.brand, vehicle.model);

/// The short label of each vehicle in [vehicles], by id: brand and model,
/// with the plate only when another vehicle in [vehicles] has the same
/// brand and model (filter chips, Reports rows).
Map<String, String> vehicleShortLabels(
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
