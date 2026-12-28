import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle_color_palette.dart';
import '../app_icons.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import '../vehicle_colors.dart';
import 'color_dot.dart';

/// The vehicle colour picker (`docs/07-design-system.md` §6.6, decision 9):
/// a labelled row of the 9 [kVehicleColorPalette] swatches, 36dp in 48dp
/// touch targets, scrolling horizontally when the window is narrow.
///
/// The selected swatch gets a check and the `primary` ring. A stored colour
/// that is not in the palette (older data, the demo seeder) is shown first
/// as a selected "Colore personalizzato" swatch so editing keeps it; picking
/// a palette colour replaces it. Each swatch is a radio button for screen
/// readers, labelled with the colour name.
class VehicleColorPicker extends StatelessWidget {
  /// Creates a picker with [selected] (`#RRGGBB`) chosen.
  const VehicleColorPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  /// Diameter of a swatch.
  static const double swatchSize = 36;

  /// The stored colour, compared ignoring letter case.
  final String selected;

  /// Called with the `#RRGGBB` of the tapped palette swatch.
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final current = selected.toUpperCase();
    final isCustom = !kVehicleColorPalette.contains(current);
    return Semantics(
      container: true,
      label: l10n.labelColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          ExcludeSemantics(
            child: Text(
              l10n.labelColor,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (isCustom)
                  _Swatch(
                    color: parseVehicleColor(selected),
                    label: l10n.labelCustomColor,
                    selected: true,
                    onTap: null,
                  ),
                for (final hex in kVehicleColorPalette)
                  _Swatch(
                    color: parseVehicleColor(hex),
                    label: vehicleColorName(l10n, hex) ?? hex,
                    selected: hex == current,
                    onTap: () => onChanged(hex),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;

  /// Null for the custom swatch, which is only ever shown selected.
  final VoidCallback? onTap;

  static const double _checkSize = 20;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: AppSpacing.minTouchTarget / 2,
        child: SizedBox.square(
          dimension: AppSpacing.minTouchTarget,
          child: Center(
            child: ColorDot(
              color: color,
              size: VehicleColorPicker.swatchSize,
              selected: selected,
              child: selected
                  ? Icon(
                      AppIcons.check,
                      size: _checkSize,
                      color: contentColorForVehicleColor(color),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
