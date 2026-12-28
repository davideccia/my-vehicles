import 'package:material_ui/material_ui.dart';

import '../service_icons.dart';
import '../themes/dimens.dart';

/// The 40dp rounded tile with a service type's icon that leads service,
/// service type and reminder cards (`docs/07-design-system.md` §6.2):
/// `secondaryContainer` fill, `onSecondaryContainer` glyph, radius 12.
///
/// Unknown or missing keys show the default `build` icon.
class ServiceTypeIconTile extends StatelessWidget {
  /// Creates a tile for the stored icon key [iconKey].
  const ServiceTypeIconTile({required this.iconKey, super.key});

  /// The tile side.
  static const double size = 40;

  /// The glyph size.
  static const double iconSize = 24;

  /// The service type's stored icon key, e.g. `oil_barrel`.
  final String? iconKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: AppRadius.mdAll,
        ),
        child: Icon(
          serviceIconForKey(iconKey),
          size: iconSize,
          color: scheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
