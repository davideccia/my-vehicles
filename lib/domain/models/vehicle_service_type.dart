/// A kind of service, such as an oil change, shared by all vehicles.
///
/// Mirrors a row of the `vehicle_service_types` table.
class const VehicleServiceType({
  /// The UUID v4 identifier, generated app-side.
  required final String id,

  /// The icon key, e.g. `mdi-car-wrench`, resolved to an icon by the UI.
  required final String icon,

  /// The name shown to the user. Not unique.
  required final String label,
}) {
  /// Returns a copy of this service type with the given fields replaced.
  VehicleServiceType copyWith({String? id, String? icon, String? label}) =>
      VehicleServiceType(
        id: id ?? this.id,
        icon: icon ?? this.icon,
        label: label ?? this.label,
      );

  @override
  bool operator ==(Object other) =>
      other is VehicleServiceType &&
      other.id == id &&
      other.icon == icon &&
      other.label == label;

  @override
  int get hashCode => Object.hash(id, icon, label);

  @override
  String toString() =>
      'VehicleServiceType(id: $id, icon: $icon, label: $label)';
}
