import 'vehicle.dart';
import 'vehicle_refuel.dart';
import 'vehicle_service.dart';
import 'vehicle_service_reminder.dart';
import 'vehicle_service_type.dart';

/// One snapshot of every row the reports read (`docs/06-reports.md` §3.1).
///
/// Unfiltered and in no guaranteed order: the report calculations filter
/// and sort it themselves.
class const ReportData({
  /// Every vehicle.
  required final List<Vehicle> vehicles,

  /// Every refuel, of every vehicle.
  required final List<VehicleRefuel> refuels,

  /// Every service, of every vehicle.
  required final List<VehicleService> services,

  /// Every service type.
  required final List<VehicleServiceType> serviceTypes,

  /// Every reminder, of every vehicle.
  required final List<VehicleServiceReminder> reminders,
}) {
  /// A snapshot with no rows.
  static const empty = ReportData(
    vehicles: [],
    refuels: [],
    services: [],
    serviceTypes: [],
    reminders: [],
  );

  @override
  String toString() =>
      'ReportData(vehicles: ${vehicles.length}, refuels: ${refuels.length}, '
      'services: ${services.length}, serviceTypes: ${serviceTypes.length}, '
      'reminders: ${reminders.length})';
}
