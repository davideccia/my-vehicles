import 'package:drift/drift.dart';

import '../../../../domain/epoch_day.dart';
import '../../../../domain/models/service_type_last_service.dart';
import '../../../../domain/models/vehicle_count.dart';
import '../../../../domain/models/vehicle_max_odometer.dart';
import '../app_database.dart';
import '../tables.dart';

part 'vehicle_service_dao.g.dart';

/// The latest service per (vehicle, service type).
///
/// "Latest" is the reports' chronological order (`docs/06-reports.md`
/// §3.2): date, then odometer (a null one lowest), then id. So the
/// Reminders screen and the Reports reminders summary agree on same-day
/// services; the Kotlin DAO's bare-column GROUP BY picked one arbitrarily.
/// A null odometer is reported as 0.
const String _lastServiceSql = '''
SELECT vs.vehicle_id AS vehicleId,
       vs.vehicle_service_type_id AS vehicleServiceTypeId,
       COALESCE(vs.odometer, 0) AS lastOdometer,
       vs.date AS lastDate,
       vs.amount AS lastAmount
FROM vehicle_services vs
WHERE vs.id = (
    SELECT s2.id
    FROM vehicle_services s2
    WHERE s2.vehicle_id = vs.vehicle_id
      AND s2.vehicle_service_type_id = vs.vehicle_service_type_id
    ORDER BY s2.date DESC, COALESCE(s2.odometer, -1) DESC, s2.id DESC
    LIMIT 1
)''';

/// Queries on `vehicle_services`; reach it as `db.vehicleServiceDao`.
@DriftAccessor(tables: [VehicleServices])
class VehicleServiceDao extends DatabaseAccessor<AppDatabase>
    with _$VehicleServiceDaoMixin {
  /// Creates the DAO on [db].
  VehicleServiceDao(super.db);

  /// Inserts [service]; throws a `SqliteException` if its id already exists.
  Future<void> insert(Insertable<VehicleServiceRow> service) =>
      into(vehicleServices).insert(service);

  /// Overwrites the row with [service]'s id; returns whether one existed.
  Future<bool> replace(Insertable<VehicleServiceRow> service) =>
      update(vehicleServices).replace(service);

  /// Deletes the service with [id]; returns the rows deleted (0 or 1).
  Future<int> deleteById(String id) =>
      (delete(vehicleServices)..where((s) => s.id.equals(id))).go();

  /// The first [limit] services of [vehicleId] (all vehicles when null),
  /// newest first; re-emits on every change to `vehicle_services`.
  ///
  /// Paging grows [limit]; `id` breaks ties between equal dates so pages
  /// stay stable.
  Stream<List<VehicleServiceRow>> watchPage({
    String? vehicleId,
    required int limit,
  }) {
    final query = select(vehicleServices);
    if (vehicleId != null) query.where((s) => s.vehicleId.equals(vehicleId));
    query
      ..orderBy([
        (s) => OrderingTerm.desc(s.date),
        (s) => OrderingTerm.asc(s.id),
      ])
      ..limit(limit);
    return query.watch();
  }

  /// Every service, unpaged, ordered `vehicle_id, date, odometer, id`
  /// (a null odometer first); re-emits on every change to the table.
  ///
  /// The reports read these rows and aggregate them in Dart
  /// (`docs/06-reports.md` §3.1).
  Stream<List<VehicleServiceRow>> watchAllChronological() =>
      (select(vehicleServices)..orderBy([
            (s) => OrderingTerm.asc(s.vehicleId),
            (s) => OrderingTerm.asc(s.date),
            (s) => OrderingTerm.asc(s.odometer),
            (s) => OrderingTerm.asc(s.id),
          ]))
          .watch();

  /// The number of services of [vehicleId].
  Future<int> countByVehicleId(String vehicleId) => customSelect(
    'SELECT COUNT(*) AS count FROM vehicle_services WHERE vehicle_id = ?1',
    variables: [Variable<String>(vehicleId)],
    readsFrom: {vehicleServices},
  ).map((row) => row.read<int>('count')).getSingle();

  /// The number of services of service type [typeId] (guards service-type
  /// deletion, roadmap D4).
  Future<int> countByServiceTypeId(String typeId) {
    final count = vehicleServices.id.count();
    final query = selectOnly(vehicleServices)
      ..addColumns([count])
      ..where(vehicleServices.vehicleServiceTypeId.equals(typeId));
    return query.map((row) => row.read(count)!).getSingle();
  }

  /// The number of services per vehicle; vehicles with none are absent.
  Stream<List<VehicleCount>> watchCountByVehicle() =>
      customSelect(
        'SELECT vehicle_id AS vehicleId, COUNT(*) AS count '
        'FROM vehicle_services GROUP BY vehicle_id',
        readsFrom: {vehicleServices},
      ).map((row) {
        return VehicleCount(
          vehicleId: row.read<String>('vehicleId'),
          count: row.read<int>('count'),
        );
      }).watch();

  /// The highest odometer per vehicle, ignoring services without one.
  Stream<List<VehicleMaxOdometer>> watchMaxOdometerByVehicle() =>
      customSelect(
        'SELECT vehicle_id AS vehicleId, MAX(odometer) AS maxOdometer '
        'FROM vehicle_services WHERE odometer IS NOT NULL GROUP BY vehicle_id',
        readsFrom: {vehicleServices},
      ).map((row) {
        return VehicleMaxOdometer(
          vehicleId: row.read<String>('vehicleId'),
          maxOdometer: row.read<int>('maxOdometer'),
        );
      }).watch();

  /// The highest odometer of [vehicleId]'s services, or null if none has
  /// one.
  Future<int?> getMaxOdometerForVehicle(String vehicleId) => customSelect(
    'SELECT MAX(odometer) AS maxOdometer FROM vehicle_services '
    'WHERE vehicle_id = ?1 AND odometer IS NOT NULL',
    variables: [Variable<String>(vehicleId)],
    readsFrom: {vehicleServices},
  ).map((row) => row.read<int?>('maxOdometer')).getSingle();

  /// The latest service per (vehicle, service type); re-emits on every
  /// change to `vehicle_services`.
  Stream<List<ServiceTypeLastService>> watchLastServiceByVehicleAndType() =>
      _lastService().watch();

  /// A one-shot snapshot of [watchLastServiceByVehicleAndType].
  Future<List<ServiceTypeLastService>> getLastServiceByVehicleAndType() =>
      _lastService().get();

  Selectable<ServiceTypeLastService> _lastService() =>
      customSelect(_lastServiceSql, readsFrom: {vehicleServices}).map((row) {
        final lastDate = row.read<int?>('lastDate');
        return ServiceTypeLastService(
          vehicleId: row.read<String>('vehicleId'),
          vehicleServiceTypeId: row.read<String>('vehicleServiceTypeId'),
          lastOdometer: row.read<int>('lastOdometer'),
          lastDate: lastDate == null ? null : fromEpochDay(lastDate),
          lastAmount: row.read<double?>('lastAmount'),
        );
      });
}
