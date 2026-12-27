import 'dart:math';

import 'package:uuid/uuid.dart';

import '../../../domain/epoch_day.dart';
import '../../../domain/models/fuel_type.dart';
import '../../../domain/models/fuel_unit.dart';
import '../../../domain/models/vehicle_color_palette.dart';
import 'app_database.dart';

/// One seeded refuel: day of month, odometer (km), litres, €/L, total €.
typedef _Refuel = (
  int day,
  int odometer,
  double liters,
  double unit,
  double total,
);

/// Days 10-12 fall two months before now, days 1-5 one month before.
const List<_Refuel> _puntoRefuels = [
  (10, 50000, 40.0, 1.82, 72.80),
  (11, 51200, 38.5, 1.79, 68.92),
  (12, 52500, 42.0, 1.85, 77.70),
  (1, 53800, 39.0, 1.80, 70.20),
  (2, 55000, 41.5, 1.83, 75.95),
  (3, 56300, 38.0, 1.78, 67.64),
  (4, 57500, 40.0, 1.86, 74.40),
  (5, 58700, 37.5, 1.81, 67.88),
];

const List<_Refuel> _giuliaRefuels = [
  (10, 80000, 45.0, 1.82, 81.90),
  (11, 81500, 43.5, 1.79, 77.87),
  (12, 83200, 46.0, 1.85, 85.10),
  (1, 85000, 44.0, 1.80, 79.20),
  (2, 87000, 47.5, 1.83, 86.93),
  (3, 89000, 45.0, 1.78, 80.10),
  (4, 91000, 46.5, 1.86, 86.49),
  (5, 92500, 44.0, 1.81, 79.64),
];

const List<int> _tankStatuses = [25, 50, 75, 100];

/// Replaces all data in [db] with a demo data set (docs/01-data-layer.md
/// §1.7): one "Tagliando" service type and two vehicles, each with a
/// 10000 km reminder, 8 refuels over the two months before [now] and one
/// service.
///
/// Runs in one transaction. [now] defaults to the current local date and
/// [random] (picking colours and tank levels) to a fresh [Random]; inject
/// both for deterministic results.
Future<void> seedDatabase(AppDatabase db, {DateTime? now, Random? random}) {
  final today = now ?? DateTime.now();
  final rng = random ?? Random();
  const uuid = Uuid();
  // Like Kotlin's minusMonths(n).withDayOfMonth(day); day <= 12 never
  // overflows, and DateTime.utc normalises month 0 or -1 to the year before.
  int monthsAgo(int months, int day) =>
      toEpochDay(DateTime.utc(today.year, today.month - months, day));
  // Refuels on days 10-12 are two months back, days 1-5 one month back.
  int refuelDate(int day) => monthsAgo(day >= 10 ? 2 : 1, day);
  String color() =>
      kVehicleColorPalette[rng.nextInt(kVehicleColorPalette.length)];

  final typeId = uuid.v4();
  final type = VehicleServiceTypeRow(
    id: typeId,
    icon: 'mdi-car-wrench',
    label: 'Tagliando',
  );

  final vehicles = <VehicleRow>[];
  final reminders = <VehicleServiceReminderRow>[];
  final refuels = <VehicleRefuelRow>[];
  final services = <VehicleServiceRow>[];

  void addVehicle({
    required String plate,
    required String brand,
    required String model,
    required int year,
    required FuelType fuelType,
    required DateTime purchaseDate,
    required List<_Refuel> refuelSeries,
    required int serviceDay,
    required double serviceAmount,
    required int serviceOdometer,
  }) {
    final vehicleId = uuid.v4();
    vehicles.add(
      VehicleRow(
        id: vehicleId,
        plateNumber: plate,
        brand: brand,
        model: model,
        year: year,
        fuelType: fuelType,
        fuelUnit: FuelUnit.liters,
        purchaseDate: toEpochDay(purchaseDate),
        purchaseOdometer: 0,
        color: color(),
      ),
    );
    reminders.add(
      VehicleServiceReminderRow(
        id: uuid.v4(),
        vehicleId: vehicleId,
        vehicleServiceTypeId: typeId,
        every: 10000,
      ),
    );
    for (final (day, odometer, liters, unit, total) in refuelSeries) {
      refuels.add(
        VehicleRefuelRow(
          id: uuid.v4(),
          vehicleId: vehicleId,
          date: refuelDate(day),
          unitPrice: unit,
          liters: liters,
          totalPrice: total,
          tankStatus: _tankStatuses[rng.nextInt(_tankStatuses.length)],
          odometer: odometer,
        ),
      );
    }
    services.add(
      VehicleServiceRow(
        id: uuid.v4(),
        vehicleId: vehicleId,
        vehicleServiceTypeId: typeId,
        date: monthsAgo(1, serviceDay),
        amount: serviceAmount,
        odometer: serviceOdometer,
      ),
    );
  }

  addVehicle(
    plate: 'AA123BB',
    brand: 'Fiat',
    model: 'Punto',
    year: 2019,
    fuelType: FuelType.diesel,
    purchaseDate: DateTime.utc(2019, 6, 1),
    refuelSeries: _puntoRefuels,
    serviceDay: 10,
    serviceAmount: 150.0,
    serviceOdometer: 50000,
  );
  addVehicle(
    plate: 'CC456DD',
    brand: 'Alfa Romeo',
    model: 'Giulia',
    year: 2021,
    fuelType: FuelType.petrol,
    purchaseDate: DateTime.utc(2021, 3, 15),
    refuelSeries: _giuliaRefuels,
    serviceDay: 8,
    serviceAmount: 250.0,
    serviceOdometer: 80000,
  );

  return db.transaction(() async {
    for (final table in db.allTables) {
      await db.delete(table).go();
    }
    await db.batch((batch) {
      batch
        ..insert(db.vehicleServiceTypes, type)
        ..insertAll(db.vehicles, vehicles)
        ..insertAll(db.vehicleServiceReminders, reminders)
        ..insertAll(db.vehicleRefuels, refuels)
        ..insertAll(db.vehicleServices, services);
    });
  });
}
