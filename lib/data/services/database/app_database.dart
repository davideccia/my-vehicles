import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../../domain/epoch_day.dart';
import '../../../domain/models/fuel_type.dart';
import '../../../domain/models/fuel_unit.dart';
import '../../../domain/models/interval_unit.dart';
import 'converters.dart';
import 'daos/vehicle_dao.dart';
import 'daos/vehicle_refuel_dao.dart';
import 'daos/vehicle_service_dao.dart';
import 'daos/vehicle_service_reminder_dao.dart';
import 'daos/vehicle_service_type_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The schema version sent to and checked by the backup server.
///
/// Version 6 was the Kotlin app's Room version; version 7 adds the
/// time-based reminder fields. Independent of drift's
/// [AppDatabase.schemaVersion]: the server answers 409 to any other value.
const int kBackupSchemaVersion = 7;

/// Whether the database file lives in the app support directory.
///
/// True on desktop, where the documents directory is the user's visible
/// Documents folder; mobile keeps drift_flutter's default (the documents
/// directory is private to the app there). Not used on web.
bool databaseInSupportDirectory(TargetPlatform platform) => switch (platform) {
  TargetPlatform.macOS ||
  TargetPlatform.windows ||
  TargetPlatform.linux => true,
  TargetPlatform.android ||
  TargetPlatform.iOS ||
  TargetPlatform.fuchsia => false,
};

/// The local SQLite database: the v6 layout of the Kotlin app plus the
/// time-based reminder columns (backup schema v7).
@DriftDatabase(
  tables: [
    Vehicles,
    VehicleRefuels,
    VehicleServiceTypes,
    VehicleServices,
    VehicleServiceReminders,
  ],
  daos: [
    VehicleDao,
    VehicleRefuelDao,
    VehicleServiceTypeDao,
    VehicleServiceDao,
    VehicleServiceReminderDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the database on [executor] (e.g. `NativeDatabase.memory()` in
  /// tests), or by default the app database `myvehicles.sqlite`: in the app
  /// support directory on desktop, drift_flutter's default location
  /// (the app documents directory) on mobile, wasm storage on web.
  ///
  /// [today] returns the epoch day of the device's local calendar date
  /// (the real clock by default); the upgrade to schema 2 stamps it as the
  /// `created_at` of the existing reminders.
  AppDatabase([QueryExecutor? executor, int Function() today = _localToday])
    : _today = today,
      super(executor ?? _openDefault());

  static int _localToday() => toEpochDay(DateTime.now());

  final int Function() _today;

  static QueryExecutor _openDefault() => driftDatabase(
    name: 'myvehicles',
    native: DriftNativeOptions(
      databaseDirectory: databaseInSupportDirectory(defaultTargetPlatform)
          ? getApplicationSupportDirectory
          : getApplicationDocumentsDirectory,
    ),
    // Web only: both files sit in web/ and must match the locked sqlite3 and
    // drift versions.
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  /// Version 1 is the v6 layout; version 2 adds the time-based reminder
  /// columns. A fresh install creates the latest layout directly.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await _addReminderIntervals(m);
    },
  );

  /// Rebuilds `vehicle_service_reminders`, as SQLite can't drop the
  /// NOT NULL of `every`: existing rows keep `every` (always km in v6),
  /// get no calendar interval and today as `created_at`.
  Future<void> _addReminderIntervals(Migrator m) {
    final table = vehicleServiceReminders;
    return m.alterTable(
      TableMigration(
        table,
        columnTransformer: {table.createdAt: Constant(_today())},
        newColumns: [table.intervalValue, table.intervalUnit, table.createdAt],
      ),
    );
  }
}
