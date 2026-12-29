import 'package:uuid/uuid.dart';

import '../../domain/models/vehicle_service_reminder.dart';
import '../../utils/result.dart';
import '../services/database/app_database.dart';
import 'guarded.dart';
import 'row_mappers.dart';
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
      .map((rows) => [for (final row in rows) reminderFromRow(row)]);

  @override
  Stream<List<VehicleServiceReminder>> watchAll() => _db
      .vehicleServiceReminderDao
      .watchAll()
      .map((rows) => [for (final row in rows) reminderFromRow(row)]);

  @override
  Future<Result<VehicleServiceReminder>> add(VehicleServiceReminder reminder) {
    final stored = reminder.copyWith(id: _newId());
    return guarded(() async {
      await _db.vehicleServiceReminderDao.insert(reminderToRow(stored));
      return stored;
    });
  }

  @override
  Future<Result<void>> update(VehicleServiceReminder reminder) => guarded(
    () => _db.vehicleServiceReminderDao.updateKeepingCreatedAt(
      reminderToRow(reminder),
    ),
  );

  @override
  Future<Result<void>> delete(String id) =>
      guarded(() => _db.vehicleServiceReminderDao.deleteById(id));
}
