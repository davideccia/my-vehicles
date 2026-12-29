import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/domain/models/vehicle_service.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';

/// Test data for the Manutenzione section tests.
const panda = Vehicle(
  id: 'v1',
  plateNumber: 'AA000AA',
  brand: 'Fiat',
  model: 'Panda',
  year: 2020,
  fuelType: FuelType.petrol,
  fuelUnit: FuelUnit.liters,
  color: '#FF0000',
);

const golf = Vehicle(
  id: 'v2',
  plateNumber: 'BB111BB',
  brand: 'Volkswagen',
  model: 'Golf',
  year: 2018,
  fuelType: FuelType.diesel,
  fuelUnit: FuelUnit.liters,
  color: '#0000FF',
);

const oilChange = VehicleServiceType(
  id: 't1',
  icon: 'oil_barrel',
  label: 'Cambio olio',
);

const tyres = VehicleServiceType(id: 't2', icon: 'tire_repair', label: 'Gomme');

VehicleService service({
  required String id,
  required Vehicle vehicle,
  required VehicleServiceType type,
  required DateTime date,
  double amount = 100,
  int? odometer,
}) => VehicleService(
  id: id,
  vehicleId: vehicle.id,
  vehicleServiceTypeId: type.id,
  date: date,
  amount: amount,
  odometer: odometer,
);
