// Backup JSON must stay byte-compatible with the backup wire format:
// snake_case keys, epoch-day ints, enum wire names, null fields omitted.
// Reminder rows follow the v7 contract instead: every field is written, nulls
// included.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/backup_mappers.dart';
import 'package:my_vehicles/domain/models/fuel_type.dart';
import 'package:my_vehicles/domain/models/fuel_unit.dart';
import 'package:my_vehicles/domain/models/interval_unit.dart';

/// Rows in the backup wire format (snake_case keys, dates as epoch days):
/// doubles always carry a fraction (`40.0`), integers never do, null fields
/// are absent.
const _wireVehicle =
    '{"id":"v1","plate_number":"AA123BB","brand":"Fiat","model":"Punto",'
    '"year":2019,"fuel_type":"DIESEL","fuel_unit":"LITERS",'
    '"purchase_date":18048,"purchase_odometer":0,"color":"#FF0000"}';
// One literal: the lint on adjacent strings trips over "Alfa Romeo".
const _wireVehicleNoNulls =
    '{"id":"v2","plate_number":"CC456DD","brand":"Alfa Romeo","model":"Giulia","year":2021,"fuel_type":"PETROL","fuel_unit":"LITERS","color":"#4CAF50"}';
const _wireRefuel =
    '{"id":"r1","vehicle_id":"v1","date":19737,"unit_price":1.85,'
    '"liters":40.0,"total_price":74.0,"tank_status":100,"place":"Roma",'
    '"odometer":10000}';
const _wireRefuelNoNulls =
    '{"id":"r2","vehicle_id":"v1","date":19738,"unit_price":1.8,'
    '"liters":40.0,"total_price":72.0}';
const _wireType = '{"id":"st1","icon":"mdi-car-wrench","label":"Tagliando"}';
const _wireService =
    '{"id":"s1","vehicle_id":"v1","vehicle_service_type_id":"st1",'
    '"date":19792,"amount":89.5,"place":"Officina","notes":"Filtri",'
    '"odometer":20000}';
const _wireServiceNoNulls =
    '{"id":"s2","vehicle_id":"v1","vehicle_service_type_id":"st1",'
    '"date":19792,"amount":150.0}';
const _wireReminder =
    '{"id":"rem1","vehicle_id":"v1","vehicle_service_type_id":"st1",'
    '"every":10000}';

/// v7 reminder rows: km only, time only, both.
const _v7KmReminder =
    '{"id":"rem1","vehicle_id":"v1","vehicle_service_type_id":"st1",'
    '"every":10000,"interval_value":null,"interval_unit":null,'
    '"created_at":20000}';
const _v7TimeReminder =
    '{"id":"rem2","vehicle_id":"v1","vehicle_service_type_id":"st2",'
    '"every":null,"interval_value":2,"interval_unit":"YEARS",'
    '"created_at":20001}';
const _v7MixedReminder =
    '{"id":"rem3","vehicle_id":"v1","vehicle_service_type_id":"st1",'
    '"every":15000,"interval_value":1,"interval_unit":"YEARS",'
    '"created_at":20002}';

const _today = 20816;

VehicleServiceReminderRow _readReminder(Map<String, Object?> json) =>
    reminderFromBackupJson(json, today: _today);

Map<String, Object?> _decode(String json) =>
    jsonDecode(json) as Map<String, Object?>;

void main() {
  group('wire format fixtures', () {
    test('vehicle round trip is byte-identical', () {
      final row = vehicleFromBackupJson(_decode(_wireVehicle));
      expect(row.plateNumber, 'AA123BB');
      expect(row.fuelType, FuelType.diesel);
      expect(row.fuelUnit, FuelUnit.liters);
      expect(row.purchaseDate, 18048);
      expect(row.purchaseOdometer, 0);
      expect(jsonEncode(toBackupJson(row)), _wireVehicle);
    });

    test('vehicle with null fields: absent keys read as null, written '
        'absent', () {
      final row = vehicleFromBackupJson(_decode(_wireVehicleNoNulls));
      expect(row.purchaseDate, isNull);
      expect(row.purchaseOdometer, isNull);
      expect(jsonEncode(toBackupJson(row)), _wireVehicleNoNulls);
    });

    test('refuel round trip is byte-identical, doubles keep .0', () {
      final row = refuelFromBackupJson(_decode(_wireRefuel));
      expect(row.liters, 40.0);
      expect(row.totalPrice, 74.0);
      expect(row.tankStatus, 100);
      expect(jsonEncode(toBackupJson(row)), _wireRefuel);
    });

    test('refuel with null fields', () {
      final row = refuelFromBackupJson(_decode(_wireRefuelNoNulls));
      expect(row.tankStatus, isNull);
      expect(row.place, isNull);
      expect(row.odometer, isNull);
      expect(jsonEncode(toBackupJson(row)), _wireRefuelNoNulls);
    });

    test('service type round trip', () {
      final row = serviceTypeFromBackupJson(_decode(_wireType));
      expect(row.label, 'Tagliando');
      expect(jsonEncode(toBackupJson(row)), _wireType);
    });

    test('service round trip, with and without null fields', () {
      final full = serviceFromBackupJson(_decode(_wireService));
      expect(full.amount, 89.5);
      expect(full.notes, 'Filtri');
      expect(jsonEncode(toBackupJson(full)), _wireService);

      final bare = serviceFromBackupJson(_decode(_wireServiceNoNulls));
      expect(bare.place, isNull);
      expect(bare.notes, isNull);
      expect(bare.odometer, isNull);
      expect(jsonEncode(toBackupJson(bare)), _wireServiceNoNulls);
    });
  });

  group('v7 reminders', () {
    for (final json in [_v7KmReminder, _v7TimeReminder, _v7MixedReminder]) {
      test('round trip is byte-identical, nulls written: $json', () {
        final row = _readReminder(_decode(json));
        expect(jsonEncode(toBackupJson(row)), json);
      });
    }

    test('a time-only row reads its interval', () {
      final row = _readReminder(_decode(_v7TimeReminder));
      expect(row.every, isNull);
      expect(row.intervalValue, 2);
      expect(row.intervalUnit, IntervalUnit.years);
      expect(row.createdAt, 20001);
    });

    test('a v6 row (no interval, no created_at) gets today as created_at', () {
      final row = _readReminder(_decode(_wireReminder));
      expect(row.every, 10000);
      expect(row.intervalValue, isNull);
      expect(row.intervalUnit, isNull);
      expect(row.createdAt, _today);
    });

    test('a null created_at reads as today', () {
      final row = _readReminder({
        ..._decode(_v7KmReminder),
        'created_at': null,
      });
      expect(row.createdAt, _today);
    });

    test('neither every nor an interval is rejected', () {
      expect(
        () => _readReminder({..._decode(_v7KmReminder), 'every': null}),
        throwsFormatException,
      );
    });

    test('half an interval is rejected', () {
      expect(
        () => _readReminder({
          ..._decode(_v7MixedReminder),
          'interval_unit': null,
        }),
        throwsFormatException,
      );
      expect(
        () => _readReminder({
          ..._decode(_v7MixedReminder),
          'interval_value': null,
        }),
        throwsFormatException,
      );
    });

    test('an unknown interval unit is rejected', () {
      expect(
        () => _readReminder({
          ..._decode(_v7TimeReminder),
          'interval_unit': 'WEEKS',
        }),
        throwsFormatException,
      );
    });
  });

  group('lenient numbers', () {
    test('an integer-valued JSON number is accepted for a double', () {
      final row = refuelFromBackupJson({
        ..._decode(_wireRefuel),
        'liters': 40,
        'total_price': 74,
      });
      expect(row.liters, isA<double>());
      expect(row.liters, 40.0);
      expect(row.totalPrice, 74.0);
      // Written back as a double, with a fraction.
      expect(jsonEncode(toBackupJson(row)), _wireRefuel);
    });

    test('an integral double is accepted for an int', () {
      final row = refuelFromBackupJson({
        ..._decode(_wireRefuel),
        'date': 19737.0,
        'odometer': 10000.0,
      });
      expect(row.date, 19737);
      expect(row.odometer, 10000);
    });

    test('a fractional number for an int is rejected', () {
      expect(
        () => refuelFromBackupJson({..._decode(_wireRefuel), 'date': 1.5}),
        throwsFormatException,
      );
    });
  });

  group('invalid rows throw FormatException', () {
    test('missing required key', () {
      final json = _decode(_wireVehicle)..remove('plate_number');
      expect(() => vehicleFromBackupJson(json), throwsFormatException);
    });

    test('explicit null for a required key', () {
      expect(
        () => _readReminder({..._decode(_wireReminder), 'vehicle_id': null}),
        throwsFormatException,
      );
    });

    test('wrong type', () {
      expect(
        () => serviceTypeFromBackupJson({..._decode(_wireType), 'label': 3}),
        throwsFormatException,
      );
    });

    test('unknown enum name', () {
      expect(
        () => vehicleFromBackupJson({
          ..._decode(_wireVehicle),
          'fuel_type': 'ELECTRIC',
        }),
        throwsFormatException,
      );
    });
  });

  test('explicit nulls for optional keys read as null', () {
    final row = vehicleFromBackupJson({
      ..._decode(_wireVehicleNoNulls),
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
