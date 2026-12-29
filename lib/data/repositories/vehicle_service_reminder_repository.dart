import '../../domain/models/vehicle_service_reminder.dart';
import '../../utils/result.dart';

/// The single source of truth for service reminders.
abstract class VehicleServiceReminderRepository {
  /// The first [limit] reminders of [vehicleId] (of every vehicle when
  /// null), live; grow [limit] to load the next page.
  Stream<List<VehicleServiceReminder>> watchPage({
    String? vehicleId,
    required int limit,
  });

  /// Every reminder of every vehicle, live (the reminder notifications
  /// plan them all at once).
  Stream<List<VehicleServiceReminder>> watchAll();

  /// Stores [reminder] under a new UUID v4 id (its `id` is ignored) and
  /// returns the stored copy.
  Future<Result<VehicleServiceReminder>> add(VehicleServiceReminder reminder);

  /// Overwrites the reminder with the id of [reminder], keeping its stored
  /// `createdAt`; a missing id is a no-op.
  Future<Result<void>> update(VehicleServiceReminder reminder);

  /// Deletes the reminder with [id]; a missing id is a no-op.
  Future<Result<void>> delete(String id);
}
