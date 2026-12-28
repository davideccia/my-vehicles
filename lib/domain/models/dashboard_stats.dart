/// The row counts of the remote backup, per table (`GET /dashboard/stats`,
/// `docs/03-backup-settings-i18n.md` §1.2).
class const DashboardStats({
  /// Backed-up vehicles.
  required final int vehicles,

  /// Backed-up refuels.
  required final int refuels,

  /// Backed-up services.
  required final int services,

  /// Backed-up service types.
  required final int serviceTypes,

  /// Backed-up service reminders.
  required final int serviceReminders,
}) {
  @override
  bool operator ==(Object other) =>
      other is DashboardStats &&
      other.vehicles == vehicles &&
      other.refuels == refuels &&
      other.services == services &&
      other.serviceTypes == serviceTypes &&
      other.serviceReminders == serviceReminders;

  @override
  int get hashCode =>
      Object.hash(vehicles, refuels, services, serviceTypes, serviceReminders);

  @override
  String toString() =>
      'DashboardStats(vehicles: $vehicles, refuels: $refuels, '
      'services: $services, serviceTypes: $serviceTypes, '
      'serviceReminders: $serviceReminders)';
}
