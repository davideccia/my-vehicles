// Backup JSON must stay byte-compatible with what the Kotlin app's Gson
// uploads (docs/01-data-layer.md §2.4): snake_case keys, epoch-day ints, enum
// names, null fields omitted.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/backup_mappers.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';

/// Rows as the Kotlin app's Gson (LOWER_CASE_WITH_UNDERSCORES, no
/// serializeNulls, LocalDate as epoch day) writes them: doubles always carry
/// a fraction (`40.0`), Longs never do, null fields are absent.
const _gsonVehicle =
    '{"id":"v1","plate_number":"AA123BB","brand":"Fiat","model":"Punto",'
    '"year":2019,"fuel_type":"DIESEL","fuel_unit":"LITERS",'
    '"purchase_date":18048,"purchase_odometer":0,"color":"#FF0000"}';
// One literal: the lint on adjacent strings trips over "Alfa Romeo".
const _gsonVehicleNoNulls =
    '{"id":"v2","plate_number":"CC456DD","brand":"Alfa Romeo","model":"Giulia","year":2021,"fuel_type":"PETROL","fuel_unit":"LITERS","color":"#4CAF50"}';
const _gsonRefuel =
    '{"id":"r1","vehicle_id":"v1","date":19737,"unit_price":1.85,'
    '"liters":40.0,"total_price":74.0,"tank_status":100,"place":"Roma",'
    '"odometer":10000}';
const _gsonRefuelNoNulls =
    '{"id":"r2","vehicle_id":"v1","date":19738,"unit_price":1.8,'
    '"liters":40.0,"total_price":72.0}';
const _gsonType = '{"id":"st1","icon":"mdi-car-wrench","label":"Tagliando"}';
const _gsonService =
    '{"id":"s1","vehicle_id":"v1","vehicle_service_type_id":"st1",'
    '"date":19792,"amount":89.5,"place":"Officina","notes":"Filtri",'
    '"odometer":20000}';
const _gsonServiceNoNulls =
    '{"id":"s2","vehicle_id":"v1","vehicle_service_type_id":"st1",'
    '"date":19792,"amount":150.0}';
const _gsonReminder =
    '{"id":"rem1","vehicle_id":"v1","vehicle_service_type_id":"st1",'
    '"every":10000}';

Map<String, Object?> _decode(String json) =>
    jsonDecode(json) as Map<String, Object?>;

void main() {
  group('Gson fixtures', () {
    test('vehicle round trip is byte-identical', () {
      final row = vehicleFromBackupJson(_decode(_gsonVehicle));
      expect(row.plateNumber, 'AA123BB');
      expect(row.fuelType, FuelType.diesel);
      expect(row.fuelUnit, FuelUnit.liters);
      expect(row.purchaseDate, 18048);
      expect(row.purchaseOdometer, 0);
      expect(jsonEncode(toBackupJson(row)), _gsonVehicle);
    });

    test('vehicle with null fields: absent keys read as null, written '
        'absent', () {
      final row = vehicleFromBackupJson(_decode(_gsonVehicleNoNulls));
      expect(row.purchaseDate, isNull);
      expect(row.purchaseOdometer, isNull);
      expect(jsonEncode(toBackupJson(row)), _gsonVehicleNoNulls);
    });

    test('refuel round trip is byte-identical, doubles keep .0', () {
      final row = refuelFromBackupJson(_decode(_gsonRefuel));
      expect(row.liters, 40.0);
      expect(row.totalPrice, 74.0);
      expect(row.tankStatus, 100);
      expect(jsonEncode(toBackupJson(row)), _gsonRefuel);
    });

    test('refuel with null fields', () {
      final row = refuelFromBackupJson(_decode(_gsonRefuelNoNulls));
      expect(row.tankStatus, isNull);
      expect(row.place, isNull);
      expect(row.odometer, isNull);
      expect(jsonEncode(toBackupJson(row)), _gsonRefuelNoNulls);
    });

    test('service type round trip', () {
      final row = serviceTypeFromBackupJson(_decode(_gsonType));
      expect(row.label, 'Tagliando');
      expect(jsonEncode(toBackupJson(row)), _gsonType);
    });

    test('service round trip, with and without null fields', () {
      final full = serviceFromBackupJson(_decode(_gsonService));
      expect(full.amount, 89.5);
      expect(full.notes, 'Filtri');
      expect(jsonEncode(toBackupJson(full)), _gsonService);

      final bare = serviceFromBackupJson(_decode(_gsonServiceNoNulls));
      expect(bare.place, isNull);
      expect(bare.notes, isNull);
      expect(bare.odometer, isNull);
      expect(jsonEncode(toBackupJson(bare)), _gsonServiceNoNulls);
    });

    test('reminder round trip', () {
      final row = reminderFromBackupJson(_decode(_gsonReminder));
      expect(row.every, 10000);
      expect(jsonEncode(toBackupJson(row)), _gsonReminder);
    });
  });

  group('lenient numbers (as Gson reads them)', () {
    test('an integer-valued JSON number is accepted for a double', () {
      final row = refuelFromBackupJson({
        ..._decode(_gsonRefuel),
        'liters': 40,
        'total_price': 74,
      });
      expect(row.liters, isA<double>());
      expect(row.liters, 40.0);
      expect(row.totalPrice, 74.0);
      // Written back the way Gson writes a Double.
      expect(jsonEncode(toBackupJson(row)), _gsonRefuel);
    });

    test('an integral double is accepted for an int', () {
      final row = refuelFromBackupJson({
        ..._decode(_gsonRefuel),
        'date': 19737.0,
        'odometer': 10000.0,
      });
      expect(row.date, 19737);
      expect(row.odometer, 10000);
    });

    test('a fractional number for an int is rejected', () {
      expect(
        () => refuelFromBackupJson({..._decode(_gsonRefuel), 'date': 1.5}),
        throwsFormatException,
      );
    });
  });

  group('invalid rows throw FormatException', () {
    test('missing required key', () {
      final json = _decode(_gsonVehicle)..remove('plate_number');
      expect(() => vehicleFromBackupJson(json), throwsFormatException);
    });

    test('explicit null for a required key', () {
      expect(
        () =>
            reminderFromBackupJson({..._decode(_gsonReminder), 'every': null}),
        throwsFormatException,
      );
    });

    test('wrong type', () {
      expect(
        () => serviceTypeFromBackupJson({..._decode(_gsonType), 'label': 3}),
        throwsFormatException,
      );
    });

    test('unknown enum name', () {
      expect(
        () => vehicleFromBackupJson({
          ..._decode(_gsonVehicle),
          'fuel_type': 'ELECTRIC',
        }),
        throwsFormatException,
      );
    });
  });

  test('explicit nulls for optional keys read as null', () {
    final row = vehicleFromBackupJson({
      ..._decode(_gsonVehicleNoNulls),
      'purchase_date': null,
      'purchase_odometer': null,
    });
    expect(row.purchaseDate, isNull);
    expect(toBackupJson(row).containsKey('purchase_date'), isFalse);
  });

  test('VehicleRow written from code has no null keys', () {
    const row = VehicleRow(
      id: 'v9',
      plateNumber: 'ZZ999ZZ',
      brand: 'Fiat',
      model: 'Panda',
      year: 2020,
      fuelType: FuelType.petrol,
      fuelUnit: FuelUnit.liters,
      color: '#FFFFFF',
    );
    expect(toBackupJson(row).values, everyElement(isNotNull));
  });
}
