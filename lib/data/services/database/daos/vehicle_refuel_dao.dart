import 'package:drift/drift.dart';

import '../../../../domain/models/vehicle_count.dart';
import '../../../../domain/models/vehicle_max_odometer.dart';
import '../app_database.dart';
import '../tables.dart';

part 'vehicle_refuel_dao.g.dart';

/// Queries on `vehicle_refuels` (report queries also join `vehicles`);
/// reach it as `db.vehicleRefuelDao`.
@DriftAccessor(tables: [VehicleRefuels, Vehicles])
class VehicleRefuelDao extends DatabaseAccessor<AppDatabase>
    with _$VehicleRefuelDaoMixin {
  /// Creates the DAO on [db].
  VehicleRefuelDao(super.db);

  /// Inserts [refuel]; throws a `SqliteException` if its id already exists.
  Future<void> insert(Insertable<VehicleRefuelRow> refuel) =>
      into(vehicleRefuels).insert(refuel);

  /// Overwrites the row with [refuel]'s id; returns whether one existed.
  Future<bool> replace(Insertable<VehicleRefuelRow> refuel) =>
      update(vehicleRefuels).replace(refuel);

  /// Deletes the refuel with [id]; returns the rows deleted (0 or 1).
  Future<int> deleteById(String id) =>
      (delete(vehicleRefuels)..where((r) => r.id.equals(id))).go();

  /// The first [limit] refuels of [vehicleId] (all vehicles when null),
  /// newest first; re-emits on every change to `vehicle_refuels`.
  ///
  /// Paging grows [limit]; `id` breaks ties between equal dates so pages
  /// stay stable.
  Stream<List<VehicleRefuelRow>> watchPage({
    String? vehicleId,
    required int limit,
  }) {
    final query = select(vehicleRefuels);
    if (vehicleId != null) query.where((r) => r.vehicleId.equals(vehicleId));
    query
      ..orderBy([
        (r) => OrderingTerm.desc(r.date),
        (r) => OrderingTerm.asc(r.id),
      ])
      ..limit(limit);
    return query.watch();
  }

  /// Every refuel, unpaged, ordered `vehicle_id, date, odometer, id`
  /// (a null odometer first); re-emits on every change to the table.
  ///
  /// The reports read these rows and aggregate them in Dart
  /// (`docs/06-reports.md` §3.1).
  Stream<List<VehicleRefuelRow>> watchAllChronological() =>
      (select(vehicleRefuels)..orderBy([
            (r) => OrderingTerm.asc(r.vehicleId),
            (r) => OrderingTerm.asc(r.date),
            (r) => OrderingTerm.asc(r.odometer),
            (r) => OrderingTerm.asc(r.id),
          ]))
          .watch();

  /// The number of refuels of [vehicleId].
  Future<int> countByVehicleId(String vehicleId) => customSelect(
    'SELECT COUNT(*) AS count FROM vehicle_refuels WHERE vehicle_id = ?1',
    variables: [Variable<String>(vehicleId)],
    readsFrom: {vehicleRefuels},
  ).map((row) => row.read<int>('count')).getSingle();

  /// The number of refuels per vehicle; vehicles with none are absent.
  Stream<List<VehicleCount>> watchCountByVehicle() => customSelect(
    'SELECT vehicle_id AS vehicleId, COUNT(*) AS count '
    'FROM vehicle_refuels GROUP BY vehicle_id',
    readsFrom: {vehicleRefuels},
  ).map(_vehicleCount).watch();

  /// The highest odometer per vehicle, ignoring refuels without one.
  Stream<List<VehicleMaxOdometer>> watchMaxOdometerByVehicle() => customSelect(
    'SELECT vehicle_id AS vehicleId, MAX(odometer) AS maxOdometer '
    'FROM vehicle_refuels WHERE odometer IS NOT NULL GROUP BY vehicle_id',
    readsFrom: {vehicleRefuels},
  ).map(_vehicleMaxOdometer).watch();

  /// The highest odometer of [vehicleId]'s refuels, or null if none has one.
  Future<int?> getMaxOdometerForVehicle(String vehicleId) => customSelect(
    'SELECT MAX(odometer) AS maxOdometer FROM vehicle_refuels '
    'WHERE vehicle_id = ?1 AND odometer IS NOT NULL',
    variables: [Variable<String>(vehicleId)],
    readsFrom: {vehicleRefuels},
  ).map((row) => row.read<int?>('maxOdometer')).getSingle();
}

VehicleCount _vehicleCount(QueryRow row) => VehicleCount(
  vehicleId: row.read<String>('vehicleId'),
  count: row.read<int>('count'),
);

VehicleMaxOdometer _vehicleMaxOdometer(QueryRow row) => VehicleMaxOdometer(
  vehicleId: row.read<String>('vehicleId'),
  maxOdometer: row.read<int>('maxOdometer'),
);
