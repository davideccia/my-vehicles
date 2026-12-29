import 'package:uuid/uuid.dart';

import '../../domain/models/vehicle_count.dart';
import '../../domain/models/vehicle_max_odometer.dart';
import '../../domain/models/vehicle_refuel.dart';
import '../../utils/result.dart';
import '../services/database/app_database.dart';
import 'guarded.dart';
import 'row_mappers.dart';
import 'vehicle_refuel_repository.dart';

/// [VehicleRefuelRepository] on the local drift database.
class VehicleRefuelRepositoryLocal implements VehicleRefuelRepository {
  /// Creates the repository on [database]; [newId] makes ids for [add]
  /// (UUID v4 by default).
  VehicleRefuelRepositoryLocal({
    required AppDatabase database,
    String Function()? newId,
  }) : _db = database,
       _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final String Function() _newId;

  @override
  Stream<List<VehicleRefuel>> watchPage({
    String? vehicleId,
    required int limit,
  }) => _db.vehicleRefuelDao
      .watchPage(vehicleId: vehicleId, limit: limit)
      .map((rows) => [for (final row in rows) refuelFromRow(row)]);

  @override
  Stream<List<VehicleCount>> watchCountByVehicle() =>
      _db.vehicleRefuelDao.watchCountByVehicle();

  @override
  Stream<List<VehicleMaxOdometer>> watchMaxOdometerByVehicle() =>
      _db.vehicleRefuelDao.watchMaxOdometerByVehicle();

  @override
  Future<Result<int?>> getMaxOdometerForVehicle(String vehicleId) =>
      guarded(() => _db.vehicleRefuelDao.getMaxOdometerForVehicle(vehicleId));

  @override
  Future<Result<VehicleRefuel>> add(VehicleRefuel refuel) {
    final stored = refuel.copyWith(id: _newId());
    return guarded(() async {
      await _db.vehicleRefuelDao.insert(refuelToRow(stored));
      return stored;
    });
  }

  @override
  Future<Result<void>> update(VehicleRefuel refuel) =>
      guarded(() => _db.vehicleRefuelDao.replace(refuelToRow(refuel)));

  @override
  Future<Result<void>> delete(String id) =>
      guarded(() => _db.vehicleRefuelDao.deleteById(id));
}
