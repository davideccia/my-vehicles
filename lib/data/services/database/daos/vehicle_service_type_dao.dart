import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'vehicle_service_type_dao.g.dart';

/// Queries on `vehicle_service_types`; reach it as
/// `db.vehicleServiceTypeDao`.
@DriftAccessor(tables: [VehicleServiceTypes])
class VehicleServiceTypeDao extends DatabaseAccessor<AppDatabase>
    with _$VehicleServiceTypeDaoMixin {
  /// Creates the DAO on [db].
  VehicleServiceTypeDao(super.db);

  /// Every service type ordered `label ASC, id` (the Kotlin order plus `id`
  /// as a tie-breaker), re-emitted on each change.
  Stream<List<VehicleServiceTypeRow>> watchAll() =>
      (select(vehicleServiceTypes)..orderBy([
            (t) => OrderingTerm.asc(t.label),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .watch();

  /// The service type with [id], or `null`.
  Future<VehicleServiceTypeRow?> getById(String id) => (select(
    vehicleServiceTypes,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Inserts [type], failing on a conflict (Room's `ABORT`).
  ///
  /// Throws a `SqliteException` when the id is taken.
  Future<void> insert(Insertable<VehicleServiceTypeRow> type) =>
      into(vehicleServiceTypes).insert(type);

  /// Overwrites the service type with the same id as [type].
  ///
  /// Returns `false` when no such service type exists.
  Future<bool> replace(Insertable<VehicleServiceTypeRow> type) =>
      update(vehicleServiceTypes).replace(type);

  /// Deletes the service type with [id]; returns the number of rows deleted.
  Future<int> deleteById(String id) =>
      (delete(vehicleServiceTypes)..where((t) => t.id.equals(id))).go();
}
