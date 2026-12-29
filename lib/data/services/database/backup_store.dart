import 'package:drift/drift.dart';

import '../../../domain/epoch_day.dart';
import '../backup/backup_api_models.dart';
import 'app_database.dart';
import 'backup_mappers.dart';

export '../backup/backup_api_models.dart' show BackupRows;

/// The five backed-up tables, in the order the Kotlin app uploads them.
enum BackupTable {
  vehicles('vehicles'),
  vehicleRefuels('vehicle_refuels'),
  vehicleServices('vehicle_services'),
  vehicleServiceTypes('vehicle_service_types'),
  vehicleServiceReminders('vehicle_service_reminders');

  const BackupTable(this.tableName);

  /// The SQL table name, also the backup endpoint path `backup/<tableName>`.
  final String tableName;
}

/// Every database operation of backup and restore, on whole tables in backup
/// JSON form.
class BackupStore {
  /// Creates a store over the database `db`.
  ///
  /// [today] returns the epoch day of the device's local calendar date (the
  /// real clock by default): the `created_at` of restored reminders that
  /// have none.
  BackupStore(this._db, {int Function()? today})
    : _today = today ?? _localToday;

  static int _localToday() => toEpochDay(DateTime.now());

  final AppDatabase _db;
  final int Function() _today;

  /// All rows of every [BackupTable], as one consistent snapshot, keyed in
  /// upload order.
  Future<Map<BackupTable, BackupRows>> readAll() => _db.transaction(
    () async => {
      for (final table in BackupTable.values)
        table: await switch (table) {
          BackupTable.vehicles => _rows(_db.vehicles),
          BackupTable.vehicleRefuels => _rows(_db.vehicleRefuels),
          BackupTable.vehicleServices => _rows(_db.vehicleServices),
          BackupTable.vehicleServiceTypes => _rows(_db.vehicleServiceTypes),
          BackupTable.vehicleServiceReminders => _rows(
            _db.vehicleServiceReminders,
          ),
        },
    },
  );

  /// Replaces the content of all five tables with [backup] and returns the
  /// number of rows restored.
  ///
  /// A table missing from [backup] is restored empty. Every row is parsed
  /// first, so an invalid one throws a [FormatException] before anything
  /// changes. Then, in one transaction, the tables are emptied (reminders,
  /// services, refuels, vehicles, service types) and refilled (service
  /// types, vehicles, refuels, services, reminders) replacing rows with the
  /// same id; if any statement fails, the previous content is kept.
  Future<int> restoreAll(Map<BackupTable, BackupRows> backup) async {
    List<T> parse<T>(BackupTable table, T Function(Map<String, Object?>) f) => [
      for (final json in backup[table] ?? const <Map<String, Object?>>[])
        f(json),
    ];

    final types = parse(
      BackupTable.vehicleServiceTypes,
      serviceTypeFromBackupJson,
    );
    final vehicles = parse(BackupTable.vehicles, vehicleFromBackupJson);
    final refuels = parse(BackupTable.vehicleRefuels, refuelFromBackupJson);
    final services = parse(BackupTable.vehicleServices, serviceFromBackupJson);
    final today = _today();
    final reminders = parse(
      BackupTable.vehicleServiceReminders,
      (json) => reminderFromBackupJson(json, today: today),
    );

    final db = _db;
    await db.transaction(() async {
      await db.delete(db.vehicleServiceReminders).go();
      await db.delete(db.vehicleServices).go();
      await db.delete(db.vehicleRefuels).go();
      await db.delete(db.vehicles).go();
      await db.delete(db.vehicleServiceTypes).go();

      await db.batch((batch) {
        const mode = InsertMode.insertOrReplace;
        batch
          ..insertAll(db.vehicleServiceTypes, types, mode: mode)
          ..insertAll(db.vehicles, vehicles, mode: mode)
          ..insertAll(db.vehicleRefuels, refuels, mode: mode)
          ..insertAll(db.vehicleServices, services, mode: mode)
          ..insertAll(db.vehicleServiceReminders, reminders, mode: mode);
      });
    });
    return types.length +
        vehicles.length +
        refuels.length +
        services.length +
        reminders.length;
  }

  Future<BackupRows> _rows<T extends Table, R extends DataClass>(
    TableInfo<T, R> table,
  ) async => [
    for (final row in await _db.select(table).get()) toBackupJson(row),
  ];
}
