/// Drift rows <-> domain models, shared by the local repositories.
///
/// Dates are stored as epoch days and held as UTC midnights.
library;

import '../../domain/epoch_day.dart';
import '../../domain/models/vehicle.dart';
import '../../domain/models/vehicle_refuel.dart';
import '../../domain/models/vehicle_service.dart';
import '../../domain/models/vehicle_service_reminder.dart';
import '../../domain/models/vehicle_service_type.dart';
import '../services/database/app_database.dart';

/// The domain model of [row].
Vehicle vehicleFromRow(VehicleRow row) => Vehicle(
  id: row.id,
  plateNumber: row.plateNumber,
  brand: row.brand,
  model: row.model,
  year: row.year,
  fuelType: row.fuelType,
  fuelUnit: row.fuelUnit,
  purchaseDate: row.purchaseDate == null
      ? null
      : fromEpochDay(row.purchaseDate!),
  purchaseOdometer: row.purchaseOdometer,
  color: row.color,
);

/// The row of [vehicle].
VehicleRow vehicleToRow(Vehicle vehicle) => VehicleRow(
  id: vehicle.id,
  plateNumber: vehicle.plateNumber,
  brand: vehicle.brand,
  model: vehicle.model,
  year: vehicle.year,
  fuelType: vehicle.fuelType,
  fuelUnit: vehicle.fuelUnit,
  purchaseDate: vehicle.purchaseDate == null
      ? null
      : toEpochDay(vehicle.purchaseDate!),
  purchaseOdometer: vehicle.purchaseOdometer,
  color: vehicle.color,
);

/// The domain model of [row].
VehicleRefuel refuelFromRow(VehicleRefuelRow row) => VehicleRefuel(
  id: row.id,
  vehicleId: row.vehicleId,
  date: fromEpochDay(row.date),
  unitPrice: row.unitPrice,
  liters: row.liters,
  totalPrice: row.totalPrice,
  tankStatus: row.tankStatus,
  place: row.place,
  odometer: row.odometer,
);

/// The row of [refuel].
VehicleRefuelRow refuelToRow(VehicleRefuel refuel) => VehicleRefuelRow(
  id: refuel.id,
  vehicleId: refuel.vehicleId,
  date: toEpochDay(refuel.date),
  unitPrice: refuel.unitPrice,
  liters: refuel.liters,
  totalPrice: refuel.totalPrice,
  tankStatus: refuel.tankStatus,
  place: refuel.place,
  odometer: refuel.odometer,
);

/// The domain model of [row].
VehicleService serviceFromRow(VehicleServiceRow row) => VehicleService(
  id: row.id,
  vehicleId: row.vehicleId,
  vehicleServiceTypeId: row.vehicleServiceTypeId,
  date: fromEpochDay(row.date),
  amount: row.amount,
  place: row.place,
  notes: row.notes,
  odometer: row.odometer,
);

/// The row of [service].
VehicleServiceRow serviceToRow(VehicleService service) => VehicleServiceRow(
  id: service.id,
  vehicleId: service.vehicleId,
  vehicleServiceTypeId: service.vehicleServiceTypeId,
  date: toEpochDay(service.date),
  amount: service.amount,
  place: service.place,
  notes: service.notes,
  odometer: service.odometer,
);

/// The domain model of [row].
VehicleServiceType serviceTypeFromRow(VehicleServiceTypeRow row) =>
    VehicleServiceType(id: row.id, icon: row.icon, label: row.label);

/// The row of [type].
VehicleServiceTypeRow serviceTypeToRow(VehicleServiceType type) =>
    VehicleServiceTypeRow(id: type.id, icon: type.icon, label: type.label);

/// The domain model of [row]; its interval is null unless both
/// `interval_value` and `interval_unit` are set.
VehicleServiceReminder reminderFromRow(VehicleServiceReminderRow row) =>
    VehicleServiceReminder(
      id: row.id,
      vehicleId: row.vehicleId,
      vehicleServiceTypeId: row.vehicleServiceTypeId,
      every: row.every,
      interval: switch ((row.intervalValue, row.intervalUnit)) {
        (final int value, final IntervalUnit unit) => ReminderInterval(
          value: value,
          unit: unit,
        ),
        _ => null,
      },
      createdAt: fromEpochDay(row.createdAt),
    );

/// The row of [reminder].
VehicleServiceReminderRow reminderToRow(VehicleServiceReminder reminder) =>
    VehicleServiceReminderRow(
      id: reminder.id,
      vehicleId: reminder.vehicleId,
      vehicleServiceTypeId: reminder.vehicleServiceTypeId,
      every: reminder.every,
      intervalValue: reminder.interval?.value,
      intervalUnit: reminder.interval?.unit,
      createdAt: toEpochDay(reminder.createdAt),
    );
