import 'package:material_ui/material_ui.dart';

import '../../../domain/formatters.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_service.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/themes/typography.dart';
import '../../core/vehicle_colors.dart';
import '../../core/widgets/color_dot.dart';
import '../../core/widgets/record_card.dart';
import '../../core/widgets/service_type_icon_tile.dart';

/// One service in the Manutenzioni list (`docs/07-design-system.md` §6.2,
/// `docs/04-ui.md` §2.3).
///
/// Type-icon tile, type label (the vehicle name when the type is gone) over
/// a `ColorDot` and the vehicle's short label; amount with the date under
/// it; then the km, the first line of the notes and the place, each when
/// present. A deleted vehicle shows its raw id and `#4CAF50`.
class ServiceCard extends StatelessWidget {
  /// Creates the card of [service], whose [vehicle] and [serviceType] may
  /// be gone.
  const ServiceCard({
    required this.service,
    required this.vehicle,
    required this.serviceType,
    required this.formatters,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  /// The service shown.
  final VehicleService service;

  /// The service's vehicle, null when it no longer exists.
  final Vehicle? vehicle;

  /// The service's type, null when it no longer exists.
  final VehicleServiceType? serviceType;

  /// Number and date formats of the app locale.
  final Formatters formatters;

  /// Opens the edit form.
  final VoidCallback onEdit;

  /// Asks to delete the service.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vehicle = this.vehicle;
    final vehicleName = vehicle == null
        ? service.vehicleId
        : vehicleLabel(l10n, vehicle, withPlate: false);
    final notes = firstLineOf(service.notes);
    final place = service.place?.trim();
    final odometer = service.odometer;
    return RecordCard(
      leading: ServiceTypeIconTile(iconKey: serviceType?.icon),
      title: Text(serviceType?.label ?? vehicleName),
      subtitle: Row(
        spacing: AppSpacing.xs + AppSpacing.xxs,
        children: [
          ColorDot(color: parseVehicleColor(vehicle?.color), size: 10),
          Flexible(
            child: Text(
              vehicleName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      figure: formatters.money(service.amount),
      secondaryFigure: formatters.date(service.date),
      editLabel: l10n.cdEditService,
      onEdit: onEdit,
      onDelete: onDelete,
      children: [
        if (odometer != null)
          _DetailLine(
            icon: AppIcons.odometer,
            text: formatters.km(odometer),
            tabular: true,
          ),
        if (notes != null) _DetailLine(icon: AppIcons.notes, text: notes),
        if (place != null && place.isNotEmpty)
          _DetailLine(icon: AppIcons.place, text: place),
      ],
    );
  }

  /// The first line of [notes], trimmed, or null when it is blank.
  static String? firstLineOf(String? notes) {
    if (notes == null) return null;
    final line = notes.split(RegExp(r'\r?\n')).first.trim();
    return line.isEmpty ? null : line;
  }
}

/// A 16dp icon and one line of muted text under a card header.
class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.text,
    this.tabular = false,
  });

  final IconData icon;
  final String text;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final style = theme.textTheme.bodySmall!.copyWith(color: color);
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Icon(icon, size: 16, color: color),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tabular ? AppTextStyles.tabular(style) : style,
          ),
        ),
      ],
    );
  }
}
