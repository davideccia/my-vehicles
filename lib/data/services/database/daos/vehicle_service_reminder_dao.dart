import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'vehicle_service_reminder_dao.g.dart';

/// Queries on `vehicle_service_reminders`; reach it as
/// `db.vehicleServiceReminderDao`.
@DriftAccessor(tables: [VehicleServiceReminders])
class VehicleServiceReminderDao extends DatabaseAccessor<AppDatabase>
    with _$VehicleServiceReminderDaoMixin {
  /// Creates the DAO on [db].
  VehicleServiceReminderDao(super.db);
}
