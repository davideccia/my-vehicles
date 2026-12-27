import 'package:uuid/uuid.dart';

import '../../domain/models/vehicle_service_reminder.dart';
import '../../utils/result.dart';
import '../services/database/app_database.dart';
import 'guarded.dart';
import 'vehicle_service_reminder_repository.dart';

/// [VehicleServiceReminderRepository] on the local drift database.
class VehicleServiceReminderRepositoryLocal
    implements VehicleServiceReminderRepository {
  /// Creates the repository on [database]; [newId] makes ids for [add]
  /// (UUID v4 by default).
  VehicleServiceReminderRepositoryLocal({
    required AppDatabase database,
    String Function()? newId,
  }) : _db = database,
       _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final String Function() _newId;

  @override
  Stream<List<VehicleServiceReminder>> watchPage({
    String? vehicleId,
    required int limit,
  }) => _db.vehicleServiceReminderDao
      .watchPage(vehicleId: vehicleId, limit: limit)
      .map((rows) => [for (final row in rows) _toModel(row)]);

  @override
  Future<Result<VehicleServiceReminder>> add(VehicleServiceReminder reminder) {
    final stored = reminder.copyWith(id: _newId());
    return guarded(() async {
      await _db.vehicleServiceReminderDao.insert(_toRow(stored));
      return stored;
    });
  }

  @override
  Future<Result<void>> update(VehicleServiceReminder reminder) =>
      guarded(() => _db.vehicleServiceReminderDao.replace(_toRow(reminder)));

  @override
  Future<Result<void>> delete(String id) =>
      guarded(() => _db.vehicleServiceReminderDao.deleteById(id));
}

VehicleServiceReminder _toModel(VehicleServiceReminderRow row) =>
    VehicleServiceReminder(
      id: row.id,
      vehicleId: row.vehicleId,
      vehicleServiceTypeId: row.vehicleServiceTypeId,
      every: row.every,
    );

VehicleServiceReminderRow _toRow(VehicleServiceReminder reminder) =>
    VehicleServiceReminderRow(
      id: reminder.id,
      vehicleId: reminder.vehicleId,
      vehicleServiceTypeId: reminder.vehicleServiceTypeId,
      every: reminder.every,
    );
