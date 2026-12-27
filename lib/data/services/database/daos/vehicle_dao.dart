import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'vehicle_dao.g.dart';

/// Queries on `vehicles`; reach it as `db.vehicleDao`.
@DriftAccessor(tables: [Vehicles])
class VehicleDao extends DatabaseAccessor<AppDatabase> with _$VehicleDaoMixin {
  /// Creates the DAO on [db].
  VehicleDao(super.db);
}
