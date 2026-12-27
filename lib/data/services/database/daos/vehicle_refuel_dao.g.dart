// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_refuel_dao.dart';

// ignore_for_file: type=lint
mixin _$VehicleRefuelDaoMixin on DatabaseAccessor<AppDatabase> {
  $VehicleRefuelsTable get vehicleRefuels => attachedDatabase.vehicleRefuels;
  $VehiclesTable get vehicles => attachedDatabase.vehicles;
  VehicleRefuelDaoManager get managers => VehicleRefuelDaoManager(this);
}

class VehicleRefuelDaoManager {
  final _$VehicleRefuelDaoMixin _db;
  VehicleRefuelDaoManager(this._db);
  $$VehicleRefuelsTableTableManager get vehicleRefuels =>
      $$VehicleRefuelsTableTableManager(
        _db.attachedDatabase,
        _db.vehicleRefuels,
      );
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db.attachedDatabase, _db.vehicles);
}
