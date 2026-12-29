import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'vehicle_service_reminder_dao.g.dart';

/// Queries on `vehicle_service_reminders`; reach it as
/// `db.vehicleServiceReminderDao`.
///
/// Lists are ordered by `id`: the Kotlin query has no `ORDER BY` (rowid
/// order), which is not a stable basis for paging. Ids are random UUIDs, so
/// the visible order is arbitrary but deterministic, as before.
@DriftAccessor(tables: [VehicleServiceReminders])
class VehicleServiceReminderDao extends DatabaseAccessor<AppDatabase>
    with _$VehicleServiceReminderDaoMixin {
  /// Creates the DAO on [db].
  VehicleServiceReminderDao(super.db);

  SimpleSelectStatement<
    $VehicleServiceRemindersTable,
    VehicleServiceReminderRow
  >
  _filtered(String? vehicleId) {
    final query = select(vehicleServiceReminders)
      ..orderBy([(r) => OrderingTerm.asc(r.id)]);
    if (vehicleId != null) {
      query.where((r) => r.vehicleId.equals(vehicleId));
    }
    return query;
  }

  /// Every reminder of [vehicleId], or of all vehicles when it is `null`,
  /// re-emitted on each change (e.g. for reminder progress in reports).
  Stream<List<VehicleServiceReminderRow>> watchAll({String? vehicleId}) =>
      _filtered(vehicleId).watch();

  /// The first [limit] reminders of [vehicleId], or of all vehicles when it
  /// is `null`; grow [limit] to load the next page.
  Stream<List<VehicleServiceReminderRow>> watchPage({
    String? vehicleId,
    required int limit,
  }) => (_filtered(vehicleId)..limit(limit)).watch();

  /// The number of reminders of [vehicleId] (guards vehicle deletion).
  Future<int> countByVehicleId(String vehicleId) {
    final count = vehicleServiceReminders.id.count();
    final query = selectOnly(vehicleServiceReminders)
      ..addColumns([count])
      ..where(vehicleServiceReminders.vehicleId.equals(vehicleId));
    return query.map((row) => row.read(count)!).getSingle();
  }

  /// The number of reminders of service type [typeId] (guards service-type
  /// deletion).
  Future<int> countByServiceTypeId(String typeId) {
    final count = vehicleServiceReminders.id.count();
    final query = selectOnly(vehicleServiceReminders)
      ..addColumns([count])
      ..where(vehicleServiceReminders.vehicleServiceTypeId.equals(typeId));
    return query.map((row) => row.read(count)!).getSingle();
  }

  /// Inserts [reminder], failing on a conflict (Room's `ABORT`).
  ///
  /// Throws a `SqliteException` when the id is taken.
  Future<void> insert(Insertable<VehicleServiceReminderRow> reminder) =>
      into(vehicleServiceReminders).insert(reminder);

  /// Overwrites the reminder with the same id as [reminder].
  ///
  /// Returns `false` when no such reminder exists.
  Future<bool> replace(Insertable<VehicleServiceReminderRow> reminder) =>
      update(vehicleServiceReminders).replace(reminder);

  /// Overwrites the reminder with the same id as [reminder], except its
  /// `created_at`, which is set once on insert.
  ///
  /// Returns `false` when no such reminder exists.
  Future<bool> updateKeepingCreatedAt(
    VehicleServiceReminderRow reminder,
  ) async {
    final changes = reminder
        .toCompanion(false)
        .copyWith(createdAt: const Value.absent());
    final updated = await (update(
      vehicleServiceReminders,
    )..where((r) => r.id.equals(reminder.id))).write(changes);
    return updated > 0;
  }

  /// Deletes the reminder with [id]; returns the number of rows deleted.
  Future<int> deleteById(String id) =>
      (delete(vehicleServiceReminders)..where((r) => r.id.equals(id))).go();
}
