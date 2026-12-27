import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'vehicle_dao.g.dart';

/// Queries on `vehicles`; reach it as `db.vehicleDao`.
///
/// Lists are ordered `brand ASC, model ASC, id`: the Kotlin order plus `id`
/// as a tie-breaker, so pages stay stable when two vehicles share brand and
/// model.
@DriftAccessor(tables: [Vehicles])
class VehicleDao extends DatabaseAccessor<AppDatabase> with _$VehicleDaoMixin {
  /// Creates the DAO on [db].
  VehicleDao(super.db);

  SimpleSelectStatement<$VehiclesTable, VehicleRow> _ordered() =>
      select(vehicles)..orderBy([
        (v) => OrderingTerm.asc(v.brand),
        (v) => OrderingTerm.asc(v.model),
        (v) => OrderingTerm.asc(v.id),
      ]);

  /// Every vehicle, re-emitted on each change to `vehicles`.
  Stream<List<VehicleRow>> watchAll() => _ordered().watch();

  /// The first [limit] vehicles; grow [limit] to load the next page.
  Stream<List<VehicleRow>> watchPage({required int limit}) =>
      (_ordered()..limit(limit)).watch();

  /// The vehicle with [id], or `null`.
  Future<VehicleRow?> getById(String id) =>
      (select(vehicles)..where((v) => v.id.equals(id))).getSingleOrNull();

  /// Inserts [vehicle], failing on a conflict (Room's `ABORT`).
  ///
  /// Throws a `SqliteException` when the id or the plate number is taken.
  Future<void> insert(Insertable<VehicleRow> vehicle) =>
      into(vehicles).insert(vehicle);

  /// Overwrites the vehicle with the same id as [vehicle].
  ///
  /// Returns `false` when no such vehicle exists. Throws a
  /// `SqliteException` when the new plate number belongs to another vehicle.
  Future<bool> replace(Insertable<VehicleRow> vehicle) =>
      update(vehicles).replace(vehicle);

  /// Deletes the vehicle with [id]; returns the number of rows deleted.
  Future<int> deleteById(String id) =>
      (delete(vehicles)..where((v) => v.id.equals(id))).go();
}
