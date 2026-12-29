import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../../domain/models/fuel_type.dart';
import '../../../domain/models/fuel_unit.dart';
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
/// It is the Kotlin app's Room version and independent of drift's
/// [AppDatabase.schemaVersion]: the server answers 409 to any other value.
const int kBackupSchemaVersion = 6;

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

/// The local SQLite database: the v6 layout of the Kotlin app.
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
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openDefault());

  static QueryExecutor _openDefault() => driftDatabase(
    name: 'myvehicles',
    native: DriftNativeOptions(
      databaseDirectory: databaseInSupportDirectory(defaultTargetPlatform)
          ? getApplicationSupportDirectory
          : getApplicationDocumentsDirectory,
    ),
    // Web only: both files sit in web/ and must match the locked sqlite3 and
    // drift versions (docs/05-platform-build.md, Step 5.12).
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  /// Fresh install: version 1 creates the v6 layout directly.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());
}
