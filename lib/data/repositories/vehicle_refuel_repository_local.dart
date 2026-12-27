import 'package:uuid/uuid.dart';

import '../../domain/epoch_day.dart';
import '../../domain/models/vehicle_count.dart';
import '../../domain/models/vehicle_max_odometer.dart';
import '../../domain/models/vehicle_refuel.dart';
import '../../utils/result.dart';
import '../services/database/app_database.dart';
import 'guarded.dart';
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
      .map((rows) => [for (final row in rows) _toModel(row)]);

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
      await _db.vehicleRefuelDao.insert(_toRow(stored));
      return stored;
    });
  }

  @override
  Future<Result<void>> update(VehicleRefuel refuel) =>
      guarded(() => _db.vehicleRefuelDao.replace(_toRow(refuel)));

  @override
  Future<Result<void>> delete(String id) =>
      guarded(() => _db.vehicleRefuelDao.deleteById(id));
}

VehicleRefuel _toModel(VehicleRefuelRow row) => VehicleRefuel(
  id: row.id,
  vehicleId: row.vehicleId,
  date: fromEpochDay(row.date),
  unitPrice: row.unitPrice,
  liters: row.liters,
  totalPrice: row.totalPrice,
  tankStatus: row.tankStatus,
  place: row.place,
  odometer: row.odometer,
);

VehicleRefuelRow _toRow(VehicleRefuel refuel) => VehicleRefuelRow(
  id: refuel.id,
  vehicleId: refuel.vehicleId,
  date: toEpochDay(refuel.date),
  unitPrice: refuel.unitPrice,
  liters: refuel.liters,
  totalPrice: refuel.totalPrice,
  tankStatus: refuel.tankStatus,
  place: refuel.place,
  odometer: refuel.odometer,
);
