import 'package:uuid/uuid.dart';

import '../../domain/models/vehicle_service_type.dart';
import '../../utils/result.dart';
import '../services/database/app_database.dart';
import 'guarded.dart';
import 'vehicle_service_type_repository.dart';

/// [VehicleServiceTypeRepository] on the local drift database.
class VehicleServiceTypeRepositoryLocal
    implements VehicleServiceTypeRepository {
  /// Creates the repository on [database]; [newId] makes ids for [add]
  /// (UUID v4 by default).
  VehicleServiceTypeRepositoryLocal({
    required AppDatabase database,
    String Function()? newId,
  }) : _db = database,
       _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final String Function() _newId;

  @override
  Stream<List<VehicleServiceType>> watchAll() => _db.vehicleServiceTypeDao
      .watchAll()
      .map((rows) => [for (final row in rows) _toModel(row)]);

  @override
  Future<Result<VehicleServiceType>> add(VehicleServiceType type) {
    final stored = type.copyWith(id: _newId());
    return guarded(() async {
      await _db.vehicleServiceTypeDao.insert(_toRow(stored));
      return stored;
    });
  }

  @override
  Future<Result<void>> update(VehicleServiceType type) =>
      guarded(() => _db.vehicleServiceTypeDao.replace(_toRow(type)));

  @override
  Future<Result<void>> delete(String id) =>
      guarded(() => _db.vehicleServiceTypeDao.deleteById(id));
}

VehicleServiceType _toModel(VehicleServiceTypeRow row) =>
    VehicleServiceType(id: row.id, icon: row.icon, label: row.label);

VehicleServiceTypeRow _toRow(VehicleServiceType type) =>
    VehicleServiceTypeRow(id: type.id, icon: type.icon, label: type.label);
