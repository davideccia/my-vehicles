// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_service_reminder_dao.dart';

// ignore_for_file: type=lint
mixin _$VehicleServiceReminderDaoMixin on DatabaseAccessor<AppDatabase> {
  $VehicleServiceRemindersTable get vehicleServiceReminders =>
      attachedDatabase.vehicleServiceReminders;
  VehicleServiceReminderDaoManager get managers =>
      VehicleServiceReminderDaoManager(this);
}

class VehicleServiceReminderDaoManager {
  final _$VehicleServiceReminderDaoMixin _db;
  VehicleServiceReminderDaoManager(this._db);
  $$VehicleServiceRemindersTableTableManager get vehicleServiceReminders =>
      $$VehicleServiceRemindersTableTableManager(
        _db.attachedDatabase,
        _db.vehicleServiceReminders,
      );
}
