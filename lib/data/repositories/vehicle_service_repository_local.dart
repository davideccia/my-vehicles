import 'package:uuid/uuid.dart';

import '../../domain/epoch_day.dart';
import '../../domain/models/service_type_last_service.dart';
import '../../domain/models/vehicle_count.dart';
import '../../domain/models/vehicle_max_odometer.dart';
import '../../domain/models/vehicle_service.dart';
import '../../utils/result.dart';
import '../services/database/app_database.dart';
import 'guarded.dart';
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
      .map((rows) => [for (final row in rows) _toModel(row)]);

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
      await _db.vehicleServiceDao.insert(_toRow(stored));
      return stored;
    });
  }

  @override
  Future<Result<void>> update(VehicleService service) =>
      guarded(() => _db.vehicleServiceDao.replace(_toRow(service)));

  @override
  Future<Result<void>> delete(String id) =>
      guarded(() => _db.vehicleServiceDao.deleteById(id));
}

VehicleService _toModel(VehicleServiceRow row) => VehicleService(
  id: row.id,
  vehicleId: row.vehicleId,
  vehicleServiceTypeId: row.vehicleServiceTypeId,
  date: fromEpochDay(row.date),
  amount: row.amount,
  place: row.place,
  notes: row.notes,
  odometer: row.odometer,
);

VehicleServiceRow _toRow(VehicleService service) => VehicleServiceRow(
  id: service.id,
  vehicleId: service.vehicleId,
  vehicleServiceTypeId: service.vehicleServiceTypeId,
  date: toEpochDay(service.date),
  amount: service.amount,
  place: service.place,
  notes: service.notes,
  odometer: service.odometer,
);
