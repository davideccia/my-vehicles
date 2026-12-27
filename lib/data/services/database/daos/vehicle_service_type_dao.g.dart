// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_service_type_dao.dart';

// ignore_for_file: type=lint
mixin _$VehicleServiceTypeDaoMixin on DatabaseAccessor<AppDatabase> {
  $VehicleServiceTypesTable get vehicleServiceTypes =>
      attachedDatabase.vehicleServiceTypes;
  VehicleServiceTypeDaoManager get managers =>
      VehicleServiceTypeDaoManager(this);
}

class VehicleServiceTypeDaoManager {
  final _$VehicleServiceTypeDaoMixin _db;
  VehicleServiceTypeDaoManager(this._db);
  $$VehicleServiceTypesTableTableManager get vehicleServiceTypes =>
      $$VehicleServiceTypesTableTableManager(
        _db.attachedDatabase,
        _db.vehicleServiceTypes,
      );
}
