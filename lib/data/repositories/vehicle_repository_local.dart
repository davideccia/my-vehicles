import 'package:uuid/uuid.dart';

import '../../domain/epoch_day.dart';
import '../../domain/models/delete_vehicle_error.dart';
import '../../domain/models/save_vehicle_error.dart';
import '../../domain/models/vehicle.dart';
import '../../utils/result.dart';
import '../services/database/app_database.dart';
import 'guarded.dart';
import 'vehicle_repository.dart';

/// [VehicleRepository] on the local drift database.
class VehicleRepositoryLocal implements VehicleRepository {
  /// Creates the repository on [database]; [newId] makes ids for [add]
  /// (UUID v4 by default).
  VehicleRepositoryLocal({
    required AppDatabase database,
    String Function()? newId,
  }) : _db = database,
       _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final String Function() _newId;

  @override
  Stream<List<Vehicle>> watchPage({required int limit}) =>
      _db.vehicleDao.watchPage(limit: limit).map(_toModels);

  @override
  Stream<List<Vehicle>> watchAll() => _db.vehicleDao.watchAll().map(_toModels);

  @override
  Future<Result<Vehicle?>> getById(String id) => guarded(() async {
    final row = await _db.vehicleDao.getById(id);
    return row == null ? null : _toModel(row);
  });

  @override
  Future<Result<Vehicle>> add(Vehicle vehicle) {
    final stored = vehicle.copyWith(id: _newId());
    return _save(() async {
      await _db.vehicleDao.insert(_toRow(stored));
      return stored;
    });
  }

  @override
  Future<Result<void>> update(Vehicle vehicle) =>
      _save(() => _db.vehicleDao.replace(_toRow(vehicle)));

  @override
  Future<Result<void>> delete(String id) async {
    // One transaction, so no record can sneak in between check and delete.
    final result = await guarded(
      () => _db.transaction(() async {
        final blocker = await _deleteBlocker(id);
        if (blocker == null) await _db.vehicleDao.deleteById(id);
        return blocker;
      }),
    );
    return switch (result) {
      Ok(value: final DeleteVehicleError blocker) => Result.error(blocker),
      Ok() => const Result.ok(null),
      Error(:final error) => Result.error(error),
    };
  }

  /// The first record kind still referencing vehicle [id], in the Kotlin
  /// check order, or `null` when it can be deleted.
  Future<DeleteVehicleError?> _deleteBlocker(String id) async {
    if (await _db.vehicleRefuelDao.countByVehicleId(id) > 0) {
      return const VehicleHasRefuelsError();
    }
    if (await _db.vehicleServiceDao.countByVehicleId(id) > 0) {
      return const VehicleHasServicesError();
    }
    if (await _db.vehicleServiceReminderDao.countByVehicleId(id) > 0) {
      return const VehicleHasServiceRemindersError();
    }
    return null;
  }

  /// Runs [body] mapping every failure to a [SaveVehicleError].
  Future<Result<T>> _save<T>(Future<T> Function() body) async {
    try {
      return Result.ok(await body());
    } catch (e, stackTrace) {
      return Result.error(
        _isDuplicatePlate(e)
            ? const DuplicatePlateError()
            : UnknownSaveVehicleError(e, stackTrace),
      );
    }
  }
}

/// Whether [error] is the unique-index violation on `plate_number`.
///
/// Matched on SQLite's message rather than on the `SqliteException` type:
/// that type lives in `package:drift/native.dart` (FFI, not on the web),
/// and with the background-isolate or web database drift rethrows it
/// wrapped in a `DriftRemoteException` whose `toString` is the original
/// message.
bool _isDuplicatePlate(Object error) => error.toString().contains(
  'UNIQUE constraint failed: vehicles.plate_number',
);

List<Vehicle> _toModels(List<VehicleRow> rows) => [
  for (final row in rows) _toModel(row),
];

Vehicle _toModel(VehicleRow row) => Vehicle(
  id: row.id,
  plateNumber: row.plateNumber,
  brand: row.brand,
  model: row.model,
  year: row.year,
  fuelType: row.fuelType,
  fuelUnit: row.fuelUnit,
  purchaseDate: row.purchaseDate == null
      ? null
      : fromEpochDay(row.purchaseDate!),
  purchaseOdometer: row.purchaseOdometer,
  color: row.color,
);

VehicleRow _toRow(Vehicle vehicle) => VehicleRow(
  id: vehicle.id,
  plateNumber: vehicle.plateNumber,
  brand: vehicle.brand,
  model: vehicle.model,
  year: vehicle.year,
  fuelType: vehicle.fuelType,
  fuelUnit: vehicle.fuelUnit,
  purchaseDate: vehicle.purchaseDate == null
      ? null
      : toEpochDay(vehicle.purchaseDate!),
  purchaseOdometer: vehicle.purchaseOdometer,
  color: vehicle.color,
);
