import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'vehicle_service_dao.g.dart';

/// Queries on `vehicle_services`; reach it as `db.vehicleServiceDao`.
@DriftAccessor(tables: [VehicleServices])
class VehicleServiceDao extends DatabaseAccessor<AppDatabase>
    with _$VehicleServiceDaoMixin {
  /// Creates the DAO on [db].
  VehicleServiceDao(super.db);
}
