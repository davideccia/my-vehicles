// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_service_dao.dart';

// ignore_for_file: type=lint
mixin _$VehicleServiceDaoMixin on DatabaseAccessor<AppDatabase> {
  $VehicleServicesTable get vehicleServices => attachedDatabase.vehicleServices;
  VehicleServiceDaoManager get managers => VehicleServiceDaoManager(this);
}

class VehicleServiceDaoManager {
  final _$VehicleServiceDaoMixin _db;
  VehicleServiceDaoManager(this._db);
  $$VehicleServicesTableTableManager get vehicleServices =>
      $$VehicleServicesTableTableManager(
        _db.attachedDatabase,
        _db.vehicleServices,
      );
}
