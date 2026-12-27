import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'vehicle_service_type_dao.g.dart';

/// Queries on `vehicle_service_types`; reach it as
/// `db.vehicleServiceTypeDao`.
@DriftAccessor(tables: [VehicleServiceTypes])
class VehicleServiceTypeDao extends DatabaseAccessor<AppDatabase>
    with _$VehicleServiceTypeDaoMixin {
  /// Creates the DAO on [db].
  VehicleServiceTypeDao(super.db);
}
