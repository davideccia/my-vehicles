import 'package:material_ui/material_ui.dart';

import '../app_icons.dart';
import '../vehicle_colors.dart';
import 'color_dot.dart';

/// The 40dp circle that leads a vehicle's or refuel's record card: the
/// vehicle colour with a `directions_car` glyph in black or white by
/// luminance (`docs/07-design-system.md` §2.6, §6.2).
///
/// Takes the stored hex so a malformed or missing value (deleted vehicle)
/// falls back to `#4CAF50` like everywhere else.
class VehicleAvatar extends StatelessWidget {
  /// Creates an avatar for a vehicle whose stored colour is [colorHex].
  const VehicleAvatar({required this.colorHex, super.key});

  /// The avatar diameter.
  static const double size = 40;

  /// The glyph size.
  static const double iconSize = 24;

  /// The vehicle's stored `#RRGGBB` colour, or null when unknown.
  final String? colorHex;

  @override
  Widget build(BuildContext context) {
    final color = parseVehicleColor(colorHex);
    return ExcludeSemantics(
      child: ColorDot(
        color: color,
        size: size,
        child: Icon(
          AppIcons.vehicles,
          size: iconSize,
          color: contentColorForVehicleColor(color),
        ),
      ),
    );
  }
}
