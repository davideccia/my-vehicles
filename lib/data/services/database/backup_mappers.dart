/// Rows <-> backup JSON, in the wire format of the Kotlin app's Gson
/// (docs/01-data-layer.md §2.4).
///
/// The keys are the SQL column names (drift's `use_sql_column_name_as_json_key`
/// in build.yaml), dates are epoch-day ints and enums their wire names (the
/// columns' `JsonTypeConverter`s). On top of drift's generated
/// `toJson`/`fromJson` these mappers:
/// - omit null fields on write, as Gson does without `serializeNulls`;
/// - read a missing key as null;
/// - read numbers as leniently as Gson: an integral number for a double
///   (`74` -> `74.0`), an integral double for an int (`10000.0` -> `10000`);
/// - throw a [FormatException] naming the table and row for any invalid row
///   (missing or null required value, wrong type, unknown enum name).
library;

import 'package:drift/drift.dart';

import 'app_database.dart';

/// The backup JSON of [row]: its non-null columns keyed by SQL column name.
Map<String, Object?> toBackupJson(DataClass row) =>
    row.toJson(serializer: _serializer)
      ..removeWhere((_, value) => value == null);

/// Reads a `vehicles` backup row.
VehicleRow vehicleFromBackupJson(Map<String, Object?> json) =>
    _parse('vehicles', json, VehicleRow.fromJson);

/// Reads a `vehicle_refuels` backup row.
VehicleRefuelRow refuelFromBackupJson(Map<String, Object?> json) =>
    _parse('vehicle_refuels', json, VehicleRefuelRow.fromJson);

/// Reads a `vehicle_service_types` backup row.
VehicleServiceTypeRow serviceTypeFromBackupJson(Map<String, Object?> json) =>
    _parse('vehicle_service_types', json, VehicleServiceTypeRow.fromJson);

/// Reads a `vehicle_services` backup row.
VehicleServiceRow serviceFromBackupJson(Map<String, Object?> json) =>
    _parse('vehicle_services', json, VehicleServiceRow.fromJson);

/// Reads a `vehicle_service_reminders` backup row.
VehicleServiceReminderRow reminderFromBackupJson(Map<String, Object?> json) =>
    _parse(
      'vehicle_service_reminders',
      json,
      VehicleServiceReminderRow.fromJson,
    );

const _serializer = _BackupValueSerializer();

T _parse<T>(
  String table,
  Map<String, Object?> json,
  T Function(Map<String, dynamic> json, {ValueSerializer? serializer}) fromJson,
) {
  try {
    return fromJson(json, serializer: _serializer);
  } on FormatException catch (e) {
    throw FormatException('Invalid $table row ${json['id']}: ${e.message}');
  } on ArgumentError catch (e) {
    // Unknown enum wire name, from the column's JsonTypeConverter.
    throw FormatException('Invalid $table row ${json['id']}: ${e.message}');
  }
}

/// Type-checks every JSON value instead of drift's default unchecked casts,
/// with Gson's numeric leniency.
class _BackupValueSerializer extends ValueSerializer {
  const _BackupValueSerializer();

  @override
  T fromJson<T>(dynamic json) {
    if (json == null) {
      if (null is T) return null as T;
      throw FormatException('missing required $T value');
    }
    // Type tests on T itself would not see through nullability.
    final probe = <T>[];
    if (probe is List<double?>) {
      if (json is num) return json.toDouble() as T;
    } else if (probe is List<int?>) {
      if (json is int) return json as T;
      if (json is double && json.isFinite && json == json.truncateToDouble()) {
        return json.toInt() as T;
      }
    } else if (json is T) {
      return json;
    }
    throw FormatException('expected $T, got ${json.runtimeType} $json');
  }

  @override
  dynamic toJson<T>(T value) => value;
}
