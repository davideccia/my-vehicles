import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'vehicle_refuel_dao.g.dart';

/// Queries on `vehicle_refuels` (report queries also join `vehicles`);
/// reach it as `db.vehicleRefuelDao`.
@DriftAccessor(tables: [VehicleRefuels, Vehicles])
class VehicleRefuelDao extends DatabaseAccessor<AppDatabase>
    with _$VehicleRefuelDaoMixin {
  /// Creates the DAO on [db].
  VehicleRefuelDao(super.db);
}
