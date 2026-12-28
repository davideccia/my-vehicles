import 'package:drift/native.dart';
import 'package:my_vehicles/data/repositories/vehicle_refuel_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_repository_local.dart';
import 'package:my_vehicles/data/repositories/vehicle_service_repository_local.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_refuel.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';

/// In-memory drift database with the three repositories the odometer guard
/// reads, as in the Kotlin `*ViewModelOdometerTest` setups.
class OdometerFixture {
  OdometerFixture() : db = AppDatabase(NativeDatabase.memory()) {
    vehicles = VehicleRepositoryLocal(database: db);
    refuels = VehicleRefuelRepositoryLocal(database: db);
    services = VehicleServiceRepositoryLocal(database: db);
  }

  final AppDatabase db;
  late final VehicleRepositoryLocal vehicles;
  late final VehicleRefuelRepositoryLocal refuels;
  late final VehicleServiceRepositoryLocal services;

  Future<List<VehicleRefuel>> allRefuels() =>
      refuels.watchPage(limit: 100).first;

  Future<List<VehicleService>> allServices() =>
      services.watchPage(limit: 100).first;
}

/// The Kotlin test vehicle: Fiat 500 AA000AA, PETROL, LITERS.
Vehicle testVehicle({int? purchaseOdometer}) => Vehicle(
  id: '',
  plateNumber: 'AA000AA',
  brand: 'Fiat',
  model: '500',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
  purchaseOdometer: purchaseOdometer,
);

/// The Kotlin test refuel: 2024-01-15, 1.85 €/L, 40 L, 74 €.
VehicleRefuel testRefuel({String vehicleId = 'v1', int? odometer = 10000}) =>
    VehicleRefuel(
      id: '',
      vehicleId: vehicleId,
      date: DateTime.utc(2024, 1, 15),
      unitPrice: 1.85,
      liters: 40,
      totalPrice: 74,
      odometer: odometer,
    );

/// A service mirroring [testRefuel].
VehicleService testService({String vehicleId = 'v1', int? odometer = 10000}) =>
    VehicleService(
      id: '',
      vehicleId: vehicleId,
      vehicleServiceTypeId: 't1',
      date: DateTime.utc(2024, 1, 15),
      amount: 120,
      odometer: odometer,
    );
