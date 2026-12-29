import 'package:uuid/uuid.dart';

import '../../domain/models/service_type_last_service.dart';
import '../../domain/models/vehicle_count.dart';
import '../../domain/models/vehicle_max_odometer.dart';
import '../../domain/models/vehicle_service.dart';
import '../../utils/result.dart';
import '../services/database/app_database.dart';
import 'guarded.dart';
import 'row_mappers.dart';
import 'vehicle_service_repository.dart';

/// [VehicleServiceRepository] on the local drift database.
class VehicleServiceRepositoryLocal implements VehicleServiceRepository {
  /// Creates the repository on [database]; [newId] makes ids for [add]
  /// (UUID v4 by default).
  VehicleServiceRepositoryLocal({
    required AppDatabase database,
    String Function()? newId,
  }) : _db = database,
       _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final String Function() _newId;

  @override
  Stream<List<VehicleService>> watchPage({
    String? vehicleId,
    required int limit,
  }) => _db.vehicleServiceDao
      .watchPage(vehicleId: vehicleId, limit: limit)
      .map((rows) => [for (final row in rows) serviceFromRow(row)]);

  @override
  Stream<List<VehicleCount>> watchCountByVehicle() =>
      _db.vehicleServiceDao.watchCountByVehicle();

  @override
  Stream<List<VehicleMaxOdometer>> watchMaxOdometerByVehicle() =>
      _db.vehicleServiceDao.watchMaxOdometerByVehicle();

  @override
  Stream<List<ServiceTypeLastService>> watchLastServiceByVehicleAndType() =>
      _db.vehicleServiceDao.watchLastServiceByVehicleAndType();

  @override
  Future<Result<int?>> getMaxOdometerForVehicle(String vehicleId) =>
      guarded(() => _db.vehicleServiceDao.getMaxOdometerForVehicle(vehicleId));

  @override
  Future<Result<VehicleService>> add(VehicleService service) {
    final stored = service.copyWith(id: _newId());
    return guarded(() async {
      await _db.vehicleServiceDao.insert(serviceToRow(stored));
      return stored;
    });
  }

  @override
  Future<Result<void>> update(VehicleService service) =>
      guarded(() => _db.vehicleServiceDao.replace(serviceToRow(service)));

  @override
  Future<Result<void>> delete(String id) =>
      guarded(() => _db.vehicleServiceDao.deleteById(id));
}
